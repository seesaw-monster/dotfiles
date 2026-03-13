Create a PR targeting the branch $ARGUMENTS

## How to Create PR
Use gh CLI to create a PR with a heredoc body:
```bash
# Create PR (specify title and body)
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

## Test Plan
- [ ] Describe how you tested these changes
EOF
)"

# Create as draft PR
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

## Test Plan
- [ ] Describe how you tested these changes
EOF
)"
```

## Notes
- Review changes before creating PR
- Make sure commits are pushed
- Fill in Before/After sections with concrete descriptions of behavior changes
- The image table is for attaching screenshots or GIFs; omit it for non-visual changes (e.g. refactoring, config updates)
