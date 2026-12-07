#!/usr/bin/env python3
"""Highlight the part of a compound Bash command that is waiting for permission.

Subcommands:
  hook  Claude Code PermissionRequest hook. Reads the hook JSON from stdin,
        finds the sub-commands that are not covered by an allow rule and opens
        the herdr popup pane when that actually helps (some, but not all, of
        the sub-commands are blocked). Never prints anything and always exits 0,
        so Claude Code falls back to its normal permission prompt.
  view  Popup pane entrypoint. Renders the analysed command with the blocked
        parts coloured, then closes on any key or after a timeout.

The permission check is a deliberately simple approximation of Claude Code's own
logic (prefix / glob matching of Bash(...) rules plus a short read-only list).
"""

import json
import os
import re
import select
import subprocess
import sys
import tempfile
import time
from pathlib import Path

PLUGIN_ID = "local.permission-highlight"
ENTRYPOINT = "viewer"
VIEW_TIMEOUT_SECONDS = 30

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
    if data.get("tool_name") != "Bash" or os.environ.get("HERDR_ENV") != "1":
        return
    command = (data.get("tool_input") or {}).get("command")
    if not isinstance(command, str) or not command.strip():
        return

    allow, ask = load_permissions(data.get("cwd"))
    segments = analyse(command, allow, ask)
    if not worth_showing(segments):
        return

    herdr = os.environ.get("HERDR_BIN_PATH") or "herdr"
    fd, path = tempfile.mkstemp(prefix="permission-highlight-", suffix=".json")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump({"segments": segments}, handle, ensure_ascii=False)
        subprocess.run(
            [
                herdr, "plugin", "pane", "open",
                "--plugin", PLUGIN_ID,
                "--entrypoint", ENTRYPOINT,
                "--placement", "popup",
                "--env", f"PERMISSION_HIGHLIGHT_FILE={path}",
            ],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=3,
            check=True,
        )
    except Exception:
        # The viewer removes the file itself once it has opened.
        try:
            os.unlink(path)
        except OSError:
            pass


# C0/C1 control characters other than tab and newline. The command text is
# untrusted (it comes from the agent), so it must never reach the terminal as
# live escape sequences: that would let it clear or overwrite what the user is
# about to approve.
CONTROL_CHARS = re.compile(r"[\x00-\x08\x0b-\x1f\x7f-\x9f]")


def make_visible(text):
    return CONTROL_CHARS.sub(lambda m: f"\\x{ord(m.group()):02x}", text)


def render(segments):
    reset = "\x1b[0m"
    lines = ["\x1b[1m許可待ちのコマンド\x1b[0m  (\x1b[1;97;41m 赤 \x1b[0m が確認対象)", ""]
    parts = []
    for seg in segments:
        text = make_visible(seg["text"])
        if seg["blocked"]:
            parts.append(f"\x1b[1;97;41m{text}{reset}")
        else:
            parts.append(f"\x1b[2m{text}{reset}")
    lines.append("".join(parts).replace("\n", "\r\n"))
    return "\r\n".join(lines)


def wait_for_key():
    try:
        import termios
        import tty
    except ImportError:
        time.sleep(VIEW_TIMEOUT_SECONDS)
        return
    fd = sys.stdin.fileno()
    try:
        saved = termios.tcgetattr(fd)
    except termios.error:
        time.sleep(VIEW_TIMEOUT_SECONDS)
        return
    try:
        tty.setcbreak(fd)
        select.select([fd], [], [], VIEW_TIMEOUT_SECONDS)
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, saved)


def run_view():
    path = os.environ.get("PERMISSION_HIGHLIGHT_FILE")
    if not path:
        return
    try:
        with open(path, encoding="utf-8") as handle:
            segments = json.load(handle)["segments"]
    except Exception:
        return
    finally:
        try:
            os.unlink(path)
        except OSError:
            pass
    sys.stdout.write(render(segments))
    sys.stdout.write(
        f"\r\n\r\n\x1b[2m任意のキーで閉じる ({VIEW_TIMEOUT_SECONDS}秒で自動終了)"
        "。閉じた後に Claude 側で承認してください。\x1b[0m\r\n"
    )
    sys.stdout.flush()
    wait_for_key()


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if action == "hook":
        run_hook()
    elif action == "view":
        run_view()
    else:
        sys.stderr.write("usage: highlight.py <hook|view>\n")
        return 2
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        # A hook must never break the permission flow.
        sys.exit(0)
