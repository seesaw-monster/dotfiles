Review the comments and suggestions on PR #$ARGUMENTS, and address them if necessary

## How to Get Review Information
Use gh CLI to get PR review information:

```bash
# Get PR overview
gh pr view $ARGUMENTS

# Get PR comments
gh pr view $ARGUMENTS --comments

# Check PR diff
gh pr diff $ARGUMENTS
```

**Note**: Code review comments (inline comments) cannot be retrieved with the above commands.
Please check directly on the GitHub Web UI.

## Response Steps
1. Check review content using the above commands
2. Consider appropriate response for each comment/suggestion
3. Apply necessary fixes to files
4. If there are changes, execute git push

If you make changes to files, please execute git push as well
