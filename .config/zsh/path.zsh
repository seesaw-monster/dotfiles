# PATH configuration
# This file is sourced by .zshrc for both login and non-login shells

# Add dotfiles scripts to PATH
export PATH="$HOME/dotfiles/.bin:$PATH"

# Go
export PATH="$HOME/go/bin:$PATH"

# Java
export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"

# npm global packages
export PATH="$HOME/.npm-global/bin:$PATH"

# User local binaries (mise, claude, pipx packages, etc.)
export PATH="$HOME/.local/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# Android
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/emulator
