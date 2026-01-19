Create a new branch and work on Issue #$ARGUMENTS

## Workflow
1. Get issue information first
2. Create a branch with a name based on the issue content
3. Start working on the issue

## How to Get Issue Information
Use gh CLI to get the issue information:
```bash
# Get issue details
gh issue view $ARGUMENTS

# Get with comments
gh issue view $ARGUMENTS --comments
```

## How to Create Branch
After getting the issue information, create a new branch:
```bash
# Create and switch to a new branch
# Branch name should follow: <type>/brief-description
# Types: fix, feat, refactor, docs, chore, etc.
# Example: fix/resolve-login-error, feat/add-dark-mode
git checkout -b <type>/<brief-description>
```

## Downloading Images
If there are image links on GitHub, download them using gh-asset before planning:
- Check if directory `.claude/local/assets` exists
- `gh-asset download <asset_id> .claude/local/assets`
- Reference: https://github.com/YuitoSato/gh-asset

If there are ambiguous points in the implementation, ask the user for clarification

No need to execute git add, commit
