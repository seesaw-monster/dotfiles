# CLAUDE.md

Guidance for Claude Code when working with this macOS dotfiles repository.

## Project Structure

```
dotfiles/
├── bin/                    # Executable scripts (setup_mac, i-report)
├── .config/
│   ├── ai-common/         # Shared AI tool configs
│   ├── git/               # Git configuration
│   ├── zsh/               # Zsh configuration
│   ├── nvim/              # Neovim configuration
│   ├── wezterm/           # WezTerm terminal
│   ├── herdr/             # herdr terminal multiplexer (config.toml + scripts)
│   ├── yabai/             # Window manager
│   ├── skhd/              # Keyboard shortcuts
│   ├── mise/              # Task runner configuration
│   ├── opencode/          # OpenCode settings
│   └── claude/            # Claude Code settings & commands
├── etc/mac/               # macOS system settings
├── Brewfile               # Homebrew packages
└── README.md              # Setup documentation
```

## Key Principles

### Symlink Management
- Config files are symlinked to home directory (edit in repo, not in ~/)
- Setup script backs up existing files to `~/.dotfiles_backup_YYYYMMDD_HHMMSS/`

### Personal Information
Files excluded via `.gitignore` (use templates to create):
- `.gitconfig.local` - Git user info (name, email)
- `config.local.toml` - Personal/company-specific tasks
- `docs/template/i-report.md` - Work report template

## Coding Conventions

### Comments
- Do NOT include Issue numbers in code comments
- Issue numbers belong in commit messages and PR descriptions

### npm/npx Policy
**Always ask user confirmation before installing packages via npm/npx.**

This is a security measure against supply chain attacks. When asking, provide:
1. Package name and version
2. Purpose
3. Official repository/documentation URL
4. Known security concerns (if any)

**Exceptions**: Packages explicitly mentioned in CLAUDE.md/README.md, or specified by user.

### Auto-Update Files
Update when relevant changes are made:
- `README.md`
- `CLAUDE.md`

## Output Language

Output in **Japanese**:
- Runtime messages

Output in **English**:
- Code and comments
- Where English is natural

## References

For setup instructions, package details, and architecture documentation, see [README.md](./README.md).
