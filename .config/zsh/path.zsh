# PATH configuration
# This file is sourced by .zshrc for both login and non-login shells

# Add dotfiles scripts to PATH
export PATH="$HOME/dotfiles/.bin:$PATH"

# Go
export PATH="$HOME/go/bin:$PATH"

# npm global packages
export PATH="$HOME/.npm-global/bin:$PATH"

# User local binaries (mise, claude, pipx packages, etc.)
export PATH="$HOME/.local/bin:$PATH"

# Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
