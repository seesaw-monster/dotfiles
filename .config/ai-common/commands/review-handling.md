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
6. After pushing, reply to each resolved review comment to confirm it has been addressed

If you make changes to files, please execute git push as well

## How to Reply to Review Comments

After resolving each comment, reply directly to that comment's thread to close the loop with the reviewer. Do not post a separate general summary comment.

### Inline review thread replies (code comments) — preferred method
First, retrieve the comment IDs:
```bash
# List inline review comments with their IDs
gh api repos/{owner}/{repo}/pulls/<PR_NUMBER>/comments \
  --jq '.[] | {id: .id, path: .path, body: .body}'
```

Then reply to each comment by ID:
```bash
gh api repos/{owner}/{repo}/pulls/<PR_NUMBER>/comments/<COMMENT_ID>/replies \
  --method POST \
  --field body="Fixed. <brief explanation>"
```

Replace `{owner}` and `{repo}` using:
```bash
gh repo view --json owner,name --jq '"\(.owner.login)/\(.name)"'
```

### General PR comments — fallback only
Only use `gh pr comment` when a review comment cannot be replied to inline (e.g. it is a top-level PR review comment not attached to a specific line/thread):
```bash
gh pr comment <PR_NUMBER> --body "Fixed. <brief explanation, referencing which comment this addresses>"
```

### Reply content guidelines
- Reply to every addressed comment individually — do not batch multiple comments into one summary reply
- Briefly explain what was changed and why
- If you intentionally did NOT apply the suggestion, explain the reason clearly
- Keep replies concise but informative
