#!/usr/bin/env python3
"""Highlight the part of a compound Bash command that is waiting for permission.

Subcommands:
  hook  Claude Code PermissionRequest hook. Reads the hook JSON from stdin,
        finds the sub-commands that are not covered by an allow rule and shows
        the popup when that actually helps (some, but not all, of the
        sub-commands are blocked). When the Claude pane is not the one being
        looked at, a detached `watch` process waits until it gets focus.
        Never prints anything and always exits 0, so Claude Code falls back
        to its normal permission prompt.
  watch Detached helper started by `hook`. Opens the popup once the Claude
        pane is focused, and gives up when the dialog goes away.
  view  Popup pane entrypoint. Renders the analysed command with the blocked
        parts coloured. y / n / a answer Claude's permission dialog (by
        sending the matching number key to the Claude pane); x closes the
        popup and every other key is ignored.

Works inside herdr (popup pane) and Rex (floating layer). The multiplexer is
detected from the environment of the Claude pane: HERDR_ENV=1 selects herdr,
otherwise REX_BLOCK selects Rex.

The permission check is a deliberately simple approximation of Claude Code's own
logic (prefix / glob matching of Bash(...) rules plus a short read-only list).
"""

import json
import os
import re
import select
import shutil
import subprocess
import sys
import tempfile
import time
import unicodedata
from pathlib import Path

PLUGIN_ID = "local.permission-highlight"
ENTRYPOINT = "viewer"


def _read_timeout():
    """Auto-close timeout in seconds from PERMISSION_HIGHLIGHT_TIMEOUT.

    Unset, empty, invalid or <= 0 means no timeout (wait for a key press).
    """
    raw = os.environ.get("PERMISSION_HIGHLIGHT_TIMEOUT", "").strip()
    try:
        value = float(raw)
    except ValueError:
        return None
    return value if value > 0 else None


VIEW_TIMEOUT_SECONDS = _read_timeout()

POLL_INTERVAL = 0.5
WATCH_TIMEOUT_SECONDS = 600
DIALOG_GONE_GRACE = 3.0  # dialog must be missing this long before giving up
OPTION_LINE = re.compile(r"^\s*([❯>])?\s*(\d+)\.\s+(.+?)\s*$")

# Commands Claude Code runs without asking (approximation, read-only).
READ_ONLY_COMMANDS = {
    "ls", "cat", "head", "tail", "grep", "rg", "wc", "pwd", "echo", "which",
    "date", "cd", "true", "false", "sort", "uniq", "diff", "stat", "file",
    "du", "df", "tree", "basename", "dirname", "realpath", "whoami", "uname",
}
READ_ONLY_GIT = {"status", "diff", "log", "show"}

ENV_ASSIGNMENT = re.compile(r"^(?:[A-Za-z_][A-Za-z0-9_]*=\S*\s+)+")
BASH_RULE = re.compile(r"^Bash(?:\((.*)\))?$", re.DOTALL)


def read_heredoc_start(command, i):
    """Parse a heredoc opener (`<<`, `<<-`) at index i.

    Returns (end_index, delimiter, strip_tabs), or None when this is not a
    heredoc (here-string `<<<`, or no delimiter word follows).
    """
    n = len(command)
    if command[i:i + 2] != "<<" or command[i + 2:i + 3] == "<":
        return None
    j = i + 2
    strip_tabs = command[j:j + 1] == "-"
    if strip_tabs:
        j += 1
    while j < n and command[j] in " \t":
        j += 1
    if j >= n:
        return None
    # Read the whole word like bash does: quotes and backslashes only affect
    # expansion, so they are dropped from the delimiter (E"O"F -> EOF).
    word = []
    quote = None
    while j < n:
        c = command[j]
        if quote:
            if c == quote:
                quote = None
            else:
                word.append(c)
        elif c in ("'", '"'):
            quote = c
        elif c == "\\" and j + 1 < n:
            j += 1
            word.append(command[j])
        elif c.isspace() or c in ";&|<>()":
            break
        else:
            word.append(c)
        j += 1
    if quote or not word:
        return None
    return j, "".join(word), strip_tabs


def heredoc_body_end(command, newline_index, pending):
    """Return the index just after the last pending heredoc's terminator line.

    `newline_index` is the newline that ends the line holding the openers. The
    returned index points at the newline after the final terminator (or the end
    of the string), so the caller resumes normal parsing from there.

    Returns None when a terminator is missing. Bash would take the rest of the
    input as the body, but the popup fails closed instead: the caller keeps
    splitting normally so nothing is hidden inside an assumed heredoc body.
    """
    n = len(command)
    pos = newline_index + 1
    end = newline_index
    for delimiter, strip_tabs in pending:
        found = False
        while pos <= n:
            line_end = command.find("\n", pos)
            if line_end == -1:
                line_end = n
            line = command[pos:line_end]
            if (line.lstrip("\t") if strip_tabs else line) == delimiter:
                found = True
                end = line_end
                pos = line_end + 1
                break
            if line_end == n:
                break
            pos = line_end + 1
        if not found:
            return None
    return end


def split_command(command):
    """Split on top-level shell operators.

    Returns a list of (kind, text) where kind is "cmd" or "op". Joining all
    texts reproduces the input. Quotes, $(...), (...), backticks and heredoc
    bodies are kept inside a single "cmd" segment.
    """
    segments = []
    buf = []
    quote = None
    depth = 0
    backtick = False
    pending_heredocs = []
    arith = []  # one flag per open paren: True inside $((...)) / ((...))
    last_open = -2
    i = 0
    n = len(command)

    def flush():
        if buf:
            segments.append(("cmd", "".join(buf)))
            buf.clear()

    while i < n:
        ch = command[i]
        if ch == "\\" and quote != "'" and i + 1 < n:
            buf.append(command[i:i + 2])
            i += 2
            continue
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            i += 1
            continue
        if ch in ("'", '"'):
            quote = ch
            buf.append(ch)
            i += 1
            continue
        if ch == "`":
            backtick = not backtick
            buf.append(ch)
            i += 1
            continue
        # `<<` is a shift operator inside $((...)) and ((...)), not a heredoc.
        if ch == "<" and not any(arith):
            opener = read_heredoc_start(command, i)
            if opener:
                end, delimiter, strip_tabs = opener
                buf.append(command[i:end])
                pending_heredocs.append((delimiter, strip_tabs))
                i = end
                continue
        if ch == "\n" and pending_heredocs:
            # The body starts on the next line and may contain quotes,
            # operators and parentheses that must not be interpreted.
            end = heredoc_body_end(command, i, pending_heredocs)
            pending_heredocs = []
            if end is not None:
                buf.append(command[i:end])
                i = end
                continue
        if ch == "(":
            # The second "(" of "((" marks both parens as arithmetic.
            if i > 0 and last_open == i - 1 and arith:
                arith[-1] = True
                arith.append(True)
            else:
                arith.append(False)
            last_open = i
            depth += 1
        elif ch == ")" and depth > 0:
            depth -= 1
            arith.pop()
        if depth > 0 or backtick:
            buf.append(ch)
            i += 1
            continue

        two = command[i:i + 2]
        op = None
        if two in ("&&", "||"):
            op = two
        elif ch == ";" or ch == "\n":
            op = ch
        elif ch == "|":
            op = "|"
        elif ch == "&":
            prev = command[i - 1] if i > 0 else ""
            nxt = command[i + 1] if i + 1 < n else ""
            # `2>&1`, `>&2` and `&>file` are redirections, not operators.
            if prev not in (">", "<") and nxt != ">":
                op = "&"
        if op:
            flush()
            segments.append(("op", op))
            i += len(op)
            continue
        buf.append(ch)
        i += 1
    flush()
    return segments


def load_permissions(cwd):
    """Collect Bash allow / ask rules from every settings file."""
    home = Path.home()
    paths = [
        home / ".claude" / "settings.json",
        home / ".claude" / "settings.local.json",
    ]
    if cwd:
        paths += [
            Path(cwd) / ".claude" / "settings.json",
            Path(cwd) / ".claude" / "settings.local.json",
        ]
    allow, ask = [], []
    for path in paths:
        try:
            perms = json.loads(path.read_text(encoding="utf-8")).get("permissions", {})
        except Exception:
            continue
        for key, bucket in (("allow", allow), ("ask", ask)):
            for rule in perms.get(key, []) or []:
                match = BASH_RULE.match(rule) if isinstance(rule, str) else None
                if match:
                    bucket.append(match.group(1))
    return allow, ask


def rule_matches(rule, command):
    if rule is None or rule == "*":
        return True
    if rule.endswith(":*"):
        prefix = rule[:-2]
        return command == prefix or command.startswith(prefix + " ")
    if "*" in rule:
        pattern = ".*".join(re.escape(part) for part in rule.split("*"))
        return re.fullmatch(pattern, command, re.DOTALL) is not None
    return command == rule


def normalize(command):
    return ENV_ASSIGNMENT.sub("", command.strip(), count=1).strip()


def is_read_only(command):
    words = command.split()
    if not words:
        return True
    if words[0] in READ_ONLY_COMMANDS:
        return True
    return words[0] == "git" and len(words) > 1 and words[1] in READ_ONLY_GIT


def is_blocked(command, allow, ask):
    normalized = normalize(command)
    if not normalized:
        return False
    if any(rule_matches(rule, normalized) for rule in ask):
        return True
    if any(rule_matches(rule, normalized) for rule in allow):
        return False
    return not is_read_only(normalized)


def analyse(command, allow, ask):
    """Return segments as dicts with a `blocked` flag on command segments."""
    result = []
    for kind, text in split_command(command):
        blocked = kind == "cmd" and is_blocked(text, allow, ask)
        result.append({"kind": kind, "text": text, "blocked": blocked})
    return result


def worth_showing(segments):
    commands = [s for s in segments if s["kind"] == "cmd" and s["text"].strip()]
    blocked = [s for s in commands if s["blocked"]]
    return len(commands) >= 2 and 0 < len(blocked) < len(commands)


def run_hook():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    if data.get("tool_name") != "Bash":
        return
    backend, pane_id = detect_backend()
    if backend is None:
        return
    set_backend(backend)
    command = (data.get("tool_input") or {}).get("command")
    if not isinstance(command, str) or not command.strip():
        return

    allow, ask = load_permissions(data.get("cwd"))
    segments = analyse(command, allow, ask)
    if not worth_showing(segments):
        return

    fd, path = tempfile.mkstemp(prefix="permission-highlight-", suffix=".json")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump(
                {"segments": segments, "pane_id": pane_id, "backend": backend},
                handle,
                ensure_ascii=False,
            )
        # Only an explicit "not focused" defers the popup; when the focus
        # state is unknown, showing it right away is the safer default.
        if pane_focused(pane_id) is False:
            subprocess.Popen(
                [sys.executable, os.path.abspath(__file__), "watch", path],
                stdin=subprocess.DEVNULL,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )
        elif not open_popup(pane_id, path):
            raise RuntimeError("popup failed")
    except Exception:
        # The viewer removes the file itself once it has opened.
        try:
            os.unlink(path)
        except OSError:
            pass


# --- Multiplexer backends -------------------------------------------------
#
# Everything that talks to the terminal multiplexer goes through the
# functions below (pane_focused, read_dialog, send_keys, open_popup) so the
# rest of the file stays multiplexer-agnostic. BACKEND is set once per
# process: from the environment in `hook`, from the payload in `watch` / `view`
# (the popup's own environment points at the popup, not at the Claude pane).

BACKEND = None
# Popup height in rows; Rex needs a fraction of the window, so it is derived.
REX_POPUP_ROWS = 16


def detect_backend():
    """Return (backend, pane_id) for the pane running Claude, or (None, "").

    herdr is checked first: a herdr pane started inside Rex inherits
    REX_BLOCK too, and the innermost multiplexer is the one that owns the pane.
    """
    if os.environ.get("HERDR_ENV") == "1":
        return "herdr", os.environ.get("HERDR_PANE_ID") or ""
    if os.environ.get("REX_BLOCK"):
        return "rex", os.environ["REX_BLOCK"]
    return None, ""


def set_backend(name):
    global BACKEND
    BACKEND = name if name in ("herdr", "rex") else None


def _run_cli(binary, *args):
    """Run a multiplexer CLI and return stdout, or None on any failure."""
    try:
        return subprocess.run(
            [binary, *args],
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            timeout=3,
            check=True,
        ).stdout
    except Exception:
        return None


def herdr_run(*args):
    return _run_cli(os.environ.get("HERDR_BIN_PATH") or "herdr", *args)


def rex_run(*args):
    return _run_cli(os.environ.get("REX_BIN_PATH") or "rex", *args)


def rex_json(*args):
    out = rex_run(*args)
    try:
        return json.loads(out)
    except (TypeError, ValueError):
        return None


def pane_focused(pane_id):
    """True / False, or None when the pane or its state cannot be read."""
    if not pane_id:
        return None
    if BACKEND == "rex":
        # A pane counts as focused when it is the focused block of the
        # session's active window. Which session the user is looking at is not
        # visible from here, so another session being on screen is not detected.
        info = rex_json("session", "inspect", pane_id, "--json")
        try:
            windows = info["windows"]
            active = info["active_window_id"]
        except (TypeError, KeyError):
            return None
        for window in windows:
            if window.get("focused_block_id") == pane_id:
                return window.get("window_id") == active
        return False
    out = herdr_run("pane", "get", pane_id)
    try:
        return bool(json.loads(out)["result"]["pane"]["focused"])
    except Exception:
        return None


def read_dialog(pane_id):
    """Visible text of the Claude pane, or None when it cannot be read."""
    if not pane_id:
        return None
    if BACKEND == "rex":
        # `rex capture` returns the scrollback as well. An old dialog that has
        # scrolled away must not count as the current one, so only the last
        # `rows` lines (the screen) are kept.
        size = rex_json("block", "call", "--block", pane_id, "size")
        text = rex_run("capture", "-b", pane_id)
        try:
            rows = int(size["rows"])
        except (TypeError, KeyError, ValueError):
            return None
        if text is None or rows <= 0:
            return None
        return "\n".join(text.splitlines()[-rows:])
    return herdr_run("pane", "read", pane_id, "--source", "visible", "--format", "text")


def send_keys(pane_id, key):
    """Send one key ("1", "enter", ...) to the pane. True on success."""
    if BACKEND == "rex":
        if len(key) == 1:
            return rex_run("send", "-b", pane_id, key) is not None
        return rex_run("send-key", "-b", pane_id, key) is not None
    return herdr_run("pane", "send-keys", pane_id, key) is not None


def parse_options(text):
    """Find Claude's permission dialog in the pane text.

    Returns {"yes": n, "always": n, "no": n, "selected": n} (keys present only
    when found), or None when the last numbered list on screen does not look
    like a permission dialog. Option numbers are read from the screen rather
    than assumed, because the list changes with the command being approved.
    """
    if not text:
        return None
    groups, last_index = [], -2
    for index, line in enumerate(text.splitlines()):
        match = OPTION_LINE.match(line)
        if not match:
            continue
        marker, number, label = match.group(1), int(match.group(2)), match.group(3)
        if number == 1 or index != last_index + 1 or not groups:
            groups.append([])
        groups[-1].append((number, label, bool(marker)))
        last_index = index
    if not groups:
        return None
    options = {}
    for number, label, selected in groups[-1]:
        lowered = label.lower()
        if lowered.startswith("no"):
            options.setdefault("no", number)
        elif lowered == "yes":
            options.setdefault("yes", number)
        elif lowered.startswith("yes,"):
            options.setdefault("always", number)
        if selected:
            options["selected"] = number
    return options if "yes" in options and "no" in options else None


def rex_open_popup(pane_id, path):
    """Open the viewer in a floating layer on the Claude pane's window."""
    info = rex_json("block", "inspect", pane_id, "--json")
    size = rex_json("block", "call", "--block", pane_id, "size")
    try:
        session_id = info["session_id"]
        window_id = info["block"]["window_id"]
    except (TypeError, KeyError):
        return False
    try:
        height = min(max(REX_POPUP_ROWS / int(size["rows"]), 0.25), 0.8)
    except (TypeError, KeyError, ValueError, ZeroDivisionError):
        height = 0.4
    env = {"PERMISSION_HIGHLIGHT_FILE": path}
    timeout_value = os.environ.get("PERMISSION_HIGHLIGHT_TIMEOUT")
    if timeout_value:
        env["PERMISSION_HIGHLIGHT_TIMEOUT"] = timeout_value
    request = {
        "session_id": session_id,
        "window_id": window_id,
        "bounds": [0.1, round((1 - height) / 2, 3), 0.8, round(height, 3)],
        "focus": True,
        "layout": {
            "block": {
                "flavor": "com.superlogical.terminal.shell",
                "label": "Permission",
                # The layer closes by itself when the viewer exits
                # (terminal option exit.on_completion defaults to true).
                "options": {
                    "shell": "none",
                    "command": [sys.executable, os.path.abspath(__file__), "view"],
                    "env": env,
                },
            }
        },
    }
    return rex_run("api", "call", "session.new_layer", json.dumps(request)) is not None


def open_popup(pane_id, path):
    if BACKEND == "rex":
        return rex_open_popup(pane_id, path)
    env_args = ["--env", f"PERMISSION_HIGHLIGHT_FILE={path}"]
    timeout_value = os.environ.get("PERMISSION_HIGHLIGHT_TIMEOUT")
    if timeout_value:
        env_args += ["--env", f"PERMISSION_HIGHLIGHT_TIMEOUT={timeout_value}"]
    return herdr_run(
        "plugin", "pane", "open",
        "--plugin", PLUGIN_ID,
        "--entrypoint", ENTRYPOINT,
        "--placement", "popup",
        *env_args,
    ) is not None


def run_watch():
    """Wait until the Claude pane is focused, then open the popup."""
    if len(sys.argv) < 3:
        return
    path = sys.argv[2]
    opened = False
    pid_file = None
    try:
        with open(path, encoding="utf-8") as handle:
            payload = json.load(handle)
        pane_id = payload.get("pane_id") or ""
        if not pane_id:
            return
        set_backend(payload.get("backend") or "herdr")
        # A newer request for the same pane replaces this watcher.
        safe = re.sub(r"[^A-Za-z0-9_-]", "_", pane_id)
        pid_file = Path(tempfile.gettempdir()) / f"permission-highlight-{safe}.pid"
        mine = str(os.getpid())
        pid_file.write_text(mine)
        deadline = time.monotonic() + WATCH_TIMEOUT_SECONDS
        gone_since = None
        while time.monotonic() < deadline:
            try:
                if pid_file.read_text() != mine:
                    return
            except OSError:
                return
            text = read_dialog(pane_id)
            present = parse_options(text) is not None
            if text is not None:
                if present:
                    gone_since = None
                else:
                    gone_since = gone_since or time.monotonic()
                    if time.monotonic() - gone_since >= DIALOG_GONE_GRACE:
                        return
            if present and pane_focused(pane_id) is True:
                opened = open_popup(pane_id, path)
                return
            time.sleep(POLL_INTERVAL)
    finally:
        if not opened:
            try:
                os.unlink(path)
            except OSError:
                pass
        if pid_file is not None:
            try:
                if pid_file.read_text() == str(os.getpid()):
                    pid_file.unlink()
            except OSError:
                pass


# C0/C1 control characters other than tab and newline. The command text is
# untrusted (it comes from the agent), so it must never reach the terminal as
# live escape sequences: that would let it clear or overwrite what the user is
# about to approve.
CONTROL_CHARS = re.compile(r"[\x00-\x08\x0b-\x1f\x7f-\x9f]")


def make_visible(text):
    return CONTROL_CHARS.sub(lambda m: f"\\x{ord(m.group()):02x}", text)


# Cycled per command segment. Every style sets both foreground and background
# (256-colour codes), so legibility never depends on the terminal theme:
# a deep fill with white text marks a blocked command, a pale fill of the
# same hue with black text marks the others.
COMMAND_COLORS = [
    (25, 153),   # blue
    (130, 223),  # orange
    (90, 225),   # purple
    (28, 157),   # green
    (30, 159),   # teal
    (124, 217),  # red
]
DEEP_STYLE = "\x1b[1;38;5;231;48;5;{}m"
PALE_STYLE = "\x1b[38;5;16;48;5;{}m"
MUTED = "\x1b[38;5;244m"  # operators and hints: grey reads on light and dark

RESERVED_ROWS = 7  # title, blank, hint, margins
HEAD_LINES = 3
TAIL_LINES = 2


def visual_width(text):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in text)


def visual_rows(line, columns):
    return max(1, -(-visual_width(line) // columns))


def collapse_lines(lines, allowed, columns):
    """Keep the head and tail of a long segment and elide the middle.

    The first line (the command itself) is always kept, so the user can see
    what is being approved even when a heredoc body is very long.
    """
    if sum(visual_rows(line, columns) for line in lines) <= allowed:
        return lines
    if len(lines) <= HEAD_LINES + TAIL_LINES + 1:
        return lines
    omitted = len(lines) - HEAD_LINES - TAIL_LINES
    return lines[:HEAD_LINES] + [f"... ({omitted} 行省略)"] + lines[-TAIL_LINES:]


def style_lines(lines, style):
    """Colour each line separately.

    The style is closed before every line break. Leaving it open makes the
    terminal fill the rest of each line (and any line created by scrolling)
    with the background colour.
    """
    reset = "\x1b[0m"
    return "\r\n".join(f"{style}{line}{reset}" if line else "" for line in lines)


def render(segments):
    size = shutil.get_terminal_size((80, 24))
    columns, rows = max(size.columns, 20), size.lines
    budget = max(rows - RESERVED_ROWS, 4)
    command_count = max(sum(1 for s in segments if s["kind"] == "cmd"), 1)
    allowed = max(budget // command_count, HEAD_LINES + TAIL_LINES + 1)

    lines = [
        "\x1b[1m許可待ちのコマンド\x1b[0m  ("
        + DEEP_STYLE.format(25) + " 濃い背景 \x1b[0m が確認対象)",
        "",
    ]
    parts = []
    command_index = 0
    for seg in segments:
        text = make_visible(seg["text"])
        if seg["kind"] == "cmd":
            text_lines = collapse_lines(text.split("\n"), allowed, columns)
            # Each command keeps its own colour so neighbours are never
            # mistaken for one another; a filled background marks the blocked
            # ones, so the colour itself carries no permission meaning.
            deep, pale = COMMAND_COLORS[command_index % len(COMMAND_COLORS)]
            command_index += 1
            style = (DEEP_STYLE if seg["blocked"] else PALE_STYLE).format(
                deep if seg["blocked"] else pale
            )
        else:
            text_lines = text.split("\n")
            style = MUTED
        parts.append(style_lines(text_lines, style))
    lines.append("".join(parts))
    return "\r\n".join(lines)


CHOICE_KEYS = {"y": "yes", "n": "no", "a": "always"}
CLOSE_KEY = "x"


def wait_for_key(pane_id, choices):
    """Wait for a key. Returns "yes" / "no" / "always", or None to just close.

    Only a single y / n / a press that maps to a detected dialog option counts
    as an answer, and only x closes. Every other key is ignored so a stray
    press can neither answer the dialog nor dismiss the popup. Also returns
    None when the dialog disappears, e.g. it was answered in the Claude pane
    directly, or when the optional timeout expires.
    """
    try:
        import termios
        import tty
    except ImportError:
        if VIEW_TIMEOUT_SECONDS:
            time.sleep(VIEW_TIMEOUT_SECONDS)
        return None
    fd = sys.stdin.fileno()
    try:
        saved = termios.tcgetattr(fd)
    except termios.error:
        if VIEW_TIMEOUT_SECONDS:
            time.sleep(VIEW_TIMEOUT_SECONDS)
        return None
    deadline = time.monotonic() + VIEW_TIMEOUT_SECONDS if VIEW_TIMEOUT_SECONDS else None
    gone_since = None
    try:
        tty.setcbreak(fd)
        while deadline is None or time.monotonic() < deadline:
            if select.select([fd], [], [], POLL_INTERVAL)[0]:
                data = os.read(fd, 32)
                key = data.decode("utf-8", "ignore").lower() if len(data) == 1 else ""
                if key == CLOSE_KEY:
                    return None
                if CHOICE_KEYS.get(key) in choices:
                    return CHOICE_KEYS[key]
                continue  # every other key (Esc, arrows, ...) is ignored
            text = read_dialog(pane_id)
            if text is None or parse_options(text) is not None:
                gone_since = None
            else:
                gone_since = gone_since or time.monotonic()
                if time.monotonic() - gone_since >= DIALOG_GONE_GRACE:
                    return None
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, saved)
    return None


def answer(pane_id, choice):
    """Send the number key for `choice` to the Claude pane.

    The dialog is read again just before sending, so a stale popup can never
    press a key into whatever the pane shows by now. If a number key only moves
    the cursor in this dialog version, Enter confirms it.
    """
    options = parse_options(read_dialog(pane_id))
    number = options.get(choice) if options else None
    if number is None:
        return False
    if not send_keys(pane_id, str(number)):
        return False
    time.sleep(0.4)
    after = parse_options(read_dialog(pane_id))
    if after and after.get("selected") == number:
        send_keys(pane_id, "enter")
    return True


def run_view():
    path = os.environ.get("PERMISSION_HIGHLIGHT_FILE")
    if not path:
        return
    try:
        with open(path, encoding="utf-8") as handle:
            payload = json.load(handle)
        segments = payload["segments"]
    except Exception:
        return
    finally:
        try:
            os.unlink(path)
        except OSError:
            pass
    pane_id = payload.get("pane_id") or ""
    set_backend(payload.get("backend") or "herdr")
    options = parse_options(read_dialog(pane_id))
    choices = {c for c in ("yes", "no", "always") if options and c in options}

    sys.stdout.write(render(segments))
    labels = [("y", "yes", "許可"), ("n", "no", "拒否"), ("a", "always", "常に許可")]
    keys = "  ".join(f"[{k}] {text}" for k, name, text in labels if name in choices)
    if keys:
        hint = f"{keys}  [x] 閉じる"
    else:
        hint = "[x] 閉じる。閉じた後に Claude 側で承認してください"
    if VIEW_TIMEOUT_SECONDS:
        hint += f" ({VIEW_TIMEOUT_SECONDS:g}秒で自動終了)"
    sys.stdout.write(f"\r\n\r\n{MUTED}{hint}\x1b[0m\r\n")
    sys.stdout.flush()

    choice = wait_for_key(pane_id, choices)
    if choice and not answer(pane_id, choice):
        sys.stdout.write("\r\n\x1b[1;31m選択肢を検出できなかったため送信しませんでした\x1b[0m\r\n")
        sys.stdout.flush()
        time.sleep(2)


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if action == "hook":
        run_hook()
    elif action == "watch":
        run_watch()
    elif action == "view":
        run_view()
    else:
        sys.stderr.write("usage: highlight.py <hook|watch|view>\n")
        return 2
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        # A hook must never break the permission flow.
        sys.exit(0)
