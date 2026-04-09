# Homebrew initialization
# Automatically detects Apple Silicon (/opt/homebrew) or Intel (/usr/local)
eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv 2>/dev/null)"

# Homebrew settings
export HOMEBREW_NO_AUTO_UPDATE=1