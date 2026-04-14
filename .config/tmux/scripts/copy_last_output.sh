#!/usr/bin/env python3
"""Copy the last command and its output to the clipboard.

Works with tmux + zsh. Requires preexec hook in utils.zsh to record last command.
File naming convention: $TMPDIR/.tmux_last_cmd_<pane_number> (% stripped from pane_id).
"""
import subprocess
import sys
import os


def tmux(*args):
    return subprocess.run(["tmux"] + list(args), capture_output=True, text=True).stdout.strip()


def notify(msg):
    subprocess.run(["tmux", "display-message", msg])


# Derive command file path from current pane ID (e.g. "%17" -> "17")
pane_id = tmux("display-message", "-p", "#{pane_id}").lstrip("%")
tmpdir = os.environ.get("TMPDIR", "/tmp")
cmd_file = os.path.join(tmpdir, f".tmux_last_cmd_{pane_id}")

if not os.path.exists(cmd_file):
    notify("No command recorded yet (run a command first)")
    sys.exit(1)

with open(cmd_file) as f:
    last_cmd = f.read().strip()

if not last_cmd:
    notify("Last command is empty")
    sys.exit(1)

# Capture scrollback (last 5000 lines)
capture = subprocess.run(
    ["tmux", "capture-pane", "-p", "-S", "-5000"],
    capture_output=True, text=True
).stdout

lines = capture.splitlines()

# Search backwards for the last line containing the command
cmd_line_idx = -1
for i in range(len(lines) - 1, -1, -1):
    if last_cmd in lines[i]:
        cmd_line_idx = i
        break

if cmd_line_idx == -1:
    notify(f"Command not found in scrollback: {last_cmd[:30]}")
    sys.exit(1)

# Find the next prompt line after the command (line starting with ❯)
# Powerlevel10k uses a 2-line prompt: status line (with ── separator) then ❯ line.
# Exclude the status line by checking if the line before ❯ contains the ── separator.
end_idx = len(lines)
for i in range(cmd_line_idx + 1, len(lines)):
    stripped = lines[i].strip()
    if stripped.startswith("❯"):
        end_idx = i
        if end_idx > cmd_line_idx + 1 and "\u2500\u2500" in lines[end_idx - 1]:
            end_idx -= 1
        break

output = "\n".join(lines[cmd_line_idx:end_idx]).strip()

# Copy to clipboard
proc = subprocess.Popen(["pbcopy"], stdin=subprocess.PIPE)
proc.communicate(output.encode())

# Show feedback
preview = last_cmd[:40] + ("..." if len(last_cmd) > 40 else "")
notify(f"Copied: {preview}")
