Create a new branch and work on Issue #$ARGUMENTS

## How to Get Issue Information
Use gh CLI to get the issue information:
```bash
# Get issue details
gh issue view $ARGUMENTS

# Get with comments
gh issue view $ARGUMENTS --comments
```

## Downloading Images
If there are image links on GitHub, download them using gh-asset before planning:
- Check if directory `.claude/local/assets` exists
- `gh-asset download <asset_id> .claude/local/assets`
- Reference: https://github.com/YuitoSato/gh-asset

If there are ambiguous points in the implementation, ask the user for clarification

No need to execute git add, commit
