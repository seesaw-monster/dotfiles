#!/usr/bin/env python3
"""Sync herdr's theme with the current macOS light/dark appearance.

herdr's own theme.auto_switch only re-detects appearance when a client
attaches, not while the server keeps running (confirmed empirically: reload
alone does not pick up an appearance change, but detach+reattach does).
This script drives the switch directly instead: rewrite theme.name in
config.toml based on `defaults read -g AppleInterfaceStyle`, then reload.

Triggered by a LaunchAgent (see bin/setup_mac) that watches
~/Library/Preferences/.GlobalPreferences.plist, which macOS touches whenever
the appearance changes (manually or via "Auto" light/dark scheduling).
"""
import os
import re
import subprocess

CONFIG_PATH = os.path.expanduser("~/.config/herdr/config.toml")
DARK_THEME = "tokyo-night"
LIGHT_THEME = "tokyo-night-day"

# launchd runs this with a minimal PATH (no /opt/homebrew/bin), so herdr
# would otherwise fail with FileNotFoundError.
ENV = {**os.environ, "PATH": f"/opt/homebrew/bin:/usr/local/bin:{os.environ.get('PATH', '')}"}


def is_dark_mode():
    result = subprocess.run(
        ["defaults", "read", "-g", "AppleInterfaceStyle"],
        capture_output=True, text=True, env=ENV,
    )
    return result.returncode == 0 and "dark" in result.stdout.lower()


def herdr_running():
    result = subprocess.run(["herdr", "status"], capture_output=True, text=True, env=ENV)
    return result.returncode == 0 and "status: running" in result.stdout


def main():
    if not herdr_running():
        return

    theme = DARK_THEME if is_dark_mode() else LIGHT_THEME

    with open(CONFIG_PATH) as f:
        content = f.read()

    new_content, count = re.subn(
        r'(\[theme\][^\[]*?\bname = )"[^"]*"',
        rf'\1"{theme}"',
        content,
        count=1,
    )
    if count == 0 or new_content == content:
        return

    with open(CONFIG_PATH, "w") as f:
        f.write(new_content)

    subprocess.run(["herdr", "server", "reload-config"], env=ENV)


if __name__ == "__main__":
    main()
