# Homebrew initialization
# Automatically detects Apple Silicon (/opt/homebrew) or Intel (/usr/local)
eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv 2>/dev/null)"

# Add dotfiles scripts to PATH
export PATH="$HOME/dotfiles/.bin:$PATH"

# Go
export PATH="$HOME/go/bin:$PATH"
