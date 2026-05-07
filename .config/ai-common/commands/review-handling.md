Review the comments and suggestions on a Pull Request and address them if necessary.

## Determine PR Number

If a PR number was given as an argument (`$ARGUMENTS`), use it directly.

If no argument was given, detect the PR automatically from the current branch or worktree:

```bash
# Auto-detect PR associated with the current branch
gh pr view --json number --jq '.number'
```

Use the resolved PR number for all subsequent steps. Fail early with a clear message if no PR can be found.

## How to Get Review Information
Use gh CLI to get PR review information:

```bash
# Get PR overview
gh pr view <PR_NUMBER>

# Get PR comments
gh pr view <PR_NUMBER> --comments

# Check PR diff
gh pr diff <PR_NUMBER>
```

**Note**: Code review comments (inline comments) cannot be retrieved with the above commands.
Please check directly on the GitHub Web UI.

## Response Steps
1. Resolve the PR number (from argument or current branch)
2. Check review content using the above commands
3. Consider appropriate response for each comment/suggestion
4. Apply necessary fixes to files
5. If there are changes, execute git push

If you make changes to files, please execute git push as well
