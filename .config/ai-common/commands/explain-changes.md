---
description: Explain the changes applied to the following file in Japanese
argument-hint: [file-path]
allowed-tools: [Read, Bash(git diff:*)]
---

Summarize the changes in the specified file in Japanese:

**Target file:** ${1:-.config/claude/cache/changelog.md}

**Git diff output:**
`git diff HEAD -- ${1:-.config/claude/cache/changelog.md}`

## Instructions

Based on the diff output above, provide:

1. **変更の概要** - What was changed at a high level
2. **追加された機能** - New features added (bulleted list)
3. **変更・修正点** - Modifications and fixes
4. **削除された項目** - Removed items (if any)

Format the output in clear, readable Japanese.
If the diff is empty, check staged changes with `git diff --cached -- ${1:-.config/claude/cache/changelog.md}`.
