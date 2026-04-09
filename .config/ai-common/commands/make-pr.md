Create a PR targeting the branch $ARGUMENTS

## How to Create PR
Use gh CLI to create a PR with a heredoc body:
```bash
# Create as draft PR (default)
gh pr create --base $ARGUMENTS --draft --title "PR title" --body "$(cat <<'EOF'
## Summary
- Describe the changes

## Before / After

### Before
- Describe the state/behavior before this change

### After
- Describe the state/behavior after this change

| Before | After |
|--------|-------|
| (screenshot or GIF) | (screenshot or GIF) |
EOF
)"

# Create as ready PR (only when user explicitly requests non-draft)
gh pr create --base $ARGUMENTS --title "PR title" --body "$(cat <<'EOF'
## Summary
- Describe the changes

## Before / After

### Before
- Describe the state/behavior before this change

### After
- Describe the state/behavior after this change

| Before | After |
|--------|-------|
| (screenshot or GIF) | (screenshot or GIF) |
EOF
)"
```

## Notes
- Always create PRs as draft by default
- Review changes before creating PR
- Make sure commits are pushed
- Fill in Before/After sections with concrete descriptions of behavior changes
- Always include the Before/After image table for visual changes. Leave the cells empty for the user to fill in later. Only omit the table for non-visual changes (e.g. refactoring, config updates)
