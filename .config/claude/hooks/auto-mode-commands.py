#!/usr/bin/env python3
"""Summarise the Bash commands that ran during an auto-mode turn.

Subcommands:
  log     PostToolUse hook (matcher: Bash). Appends the command to a
          per-session log, only while permission_mode is "auto".
  report  Stop hook. Prints a frequency summary as a systemMessage, marks the
          commands that no allow rule covers, then clears the log.

Always exits 0 so a failure here never disturbs Claude Code.

The splitting / rule matching helpers are copied (trimmed) from the herdr
permission-highlight plugin so this hook has no herdr dependency.
"""

import json
import os
import re
import stat
import sys
from collections import Counter
from pathlib import Path

STATE_HOME = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local" / "state")
LOG_DIR = STATE_HOME / "claude-auto-commands"

# Commands that are noise for the purpose of finding rules to tighten.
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


# Tools whose first argument is a subcommand worth keeping in the label.
SUBCOMMAND_TOOLS = {
    "git", "gh", "npm", "pnpm", "yarn", "brew", "docker", "mise", "kubectl",
    "aws", "cargo", "go", "pip", "herdr",
}
MAX_LINES = 20


def is_read_only(command):
    words = command.split()
    if not words:
        return True
    if words[0] in READ_ONLY_COMMANDS:
        return True
    return words[0] == "git" and len(words) > 1 and words[1] in READ_ONLY_GIT


def label_for(command):
    words = command.split()
    if len(words) > 1 and words[0] in SUBCOMMAND_TOOLS and not words[1].startswith("-"):
        return f"{words[0]} {words[1]}"
    return words[0]


def log_path(session_id):
    safe = re.sub(r"[^A-Za-z0-9_-]", "_", session_id or "")
    return LOG_DIR / f"{safe}.jsonl" if safe else None


def ensure_private_dir():
    """Create LOG_DIR owner-only and refuse a symlink or a directory we do not own."""
    LOG_DIR.mkdir(mode=0o700, parents=True, exist_ok=True)
    info = LOG_DIR.lstat()
    if stat.S_ISLNK(info.st_mode) or info.st_uid != os.getuid():
        raise PermissionError("unsafe log directory")
    os.chmod(LOG_DIR, 0o700)


def read_input():
    try:
        data = json.load(sys.stdin)
        return data if isinstance(data, dict) else {}
    except Exception:
        return {}


def run_log(data):
    if data.get("permission_mode") != "auto":
        return
    command = (data.get("tool_input") or {}).get("command")
    path = log_path(data.get("session_id"))
    if not isinstance(command, str) or not command.strip() or path is None:
        return
    ensure_private_dir()
    fd = os.open(path, os.O_WRONLY | os.O_APPEND | os.O_CREAT | os.O_NOFOLLOW, 0o600)
    with os.fdopen(fd, "a", encoding="utf-8") as handle:
        handle.write(json.dumps({"command": command}) + "\n")


def summarise(commands, allow):
    """Return {label: [count, uncovered]} over every split sub-command."""
    stats = {}
    for command in commands:
        for kind, text in split_command(command):
            if kind != "cmd":
                continue
            normalized = normalize(text)
            if not normalized or is_read_only(normalized):
                continue
            entry = stats.setdefault(label_for(normalized), [0, False])
            entry[0] += 1
            if not any(rule_matches(rule, normalized) for rule in allow):
                entry[1] = True
    return stats


def format_report(stats):
    ranked = sorted(stats.items(), key=lambda item: (-item[1][0], item[0]))
    lines = ["Auto mode で実行されたコマンド (⚠ = allow ルール未マッチ):"]
    for label, (count, uncovered) in ranked[:MAX_LINES]:
        lines.append(f"  {'⚠' if uncovered else ' '} {count:>3}x {label}")
    if len(ranked) > MAX_LINES:
        lines.append(f"  ... 他 {len(ranked) - MAX_LINES} 件")
    return "\n".join(lines)


def run_report(data):
    path = log_path(data.get("session_id"))
    if path is None or not path.exists() or path.is_symlink():
        return
    commands = []
    for line in path.read_text(encoding="utf-8").splitlines():
        try:
            commands.append(json.loads(line)["command"])
        except Exception:
            continue
    path.unlink()
    allow, _ask = load_permissions(data.get("cwd"))
    stats = summarise(commands, allow)
    if stats:
        print(json.dumps({"systemMessage": format_report(stats)}, ensure_ascii=False))


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    handler = {"log": run_log, "report": run_report}.get(action)
    if handler:
        try:
            handler(read_input())
        except Exception:
            pass


if __name__ == "__main__":
    main()
