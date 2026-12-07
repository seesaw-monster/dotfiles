---
description: Polish a GitHub Issue until it is detailed enough to implement from the issue body alone — investigates the codebase, fills in missing details, and rewrites the issue.
allowed-tools: Bash(gh issue view:*), Bash(gh issue list:*), Bash(git branch --show-current:*), Bash(git log:*), Bash(gh issue edit:*), Bash(gh label list:*), Bash(git status:*), Bash(git diff:*), Bash(git stash:*), Bash(git checkout:*), Read, Grep, Glob, Agent, AskUserQuestion
argument-hint: [issue-number]
---

# /polish-issue — Polish a GitHub Issue into a self-sufficient implementation guide

Rewrite the given Issue so that someone (human or AI) can implement the fix from the Issue body alone, without needing to ask follow-up questions.

**This command investigates and edits the Issue itself. It does not implement the feature or fix.** Use `/issue-handling` afterwards to start actual implementation.

<instructions>

## Step 0: Resolve the issue number

Let `ISSUE` be the issue number used in every later step.

1. If `$ARGUMENTS` is a positive integer (a leading `#` is allowed — strip it), set `ISSUE` to it and go to Step 1.
2. Otherwise (empty or not a number), **do not stop**. Infer candidate issue numbers from context, in this priority order:
   1. **Conversation context** — issue numbers (`#123`, issue URLs) mentioned earlier in this conversation, especially the most recent ones or ones just created (e.g. by `/create-issue`).
   2. **Current branch name** — `git branch --show-current` (e.g. `feature/123-foo`, `fix-123`, `issue-123`).
   3. **Recent commit messages** — `git log -10 --format=%s` (e.g. `(#123)`, `refs #123`, `closes #123`).
   4. **Open issues** — if nothing above yields a candidate, `gh issue list --state open --limit 5 --json number,title` and offer the most recently updated ones.
3. Confirm with the user via `AskUserQuestion` (in Japanese):
   - Question: 「Issue番号が指定されていないため、コンテキストから推測しました。どのIssueを磨き上げますか？」
   - Options: up to 3 best candidates, most likely first (mark the top one `(推奨)`), each labeled `#<number> <title>` with the source of the guess in the description (e.g. 「ブランチ名から推測」). Obtain titles with `gh issue view <n> --json title -q .title`.
   - The automatic "Other" choice lets the user type a different number.
4. If no candidate can be inferred at all, ask the user in Japanese for the number (「Issue番号を教えてください。例: `123`」) via `AskUserQuestion` with free-text "Other" input. Only stop if the user declines to provide one.

Set `ISSUE` to the confirmed number. Never proceed with an unconfirmed guess.

## Step 1: Fetch issue data

```bash
gh issue view $ISSUE --json number,title,body,state,labels,assignees,milestone,comments,url,createdAt,updatedAt
```

If the issue can't be fetched, report the error to the user in Japanese and **stop**.

Determine the language of the **existing issue body** (not the README) — the polished body must stay in that same language. Preserve any links, prior discussion, or context already present; polishing should refine and extend the issue, not discard what's useful.

## Step 2: Investigate the codebase

Same approach as `investigate-issue`:

- Extract keywords from the issue's title/body/comments (feature names, commands, file names, error messages, config keys).
- Use `Grep` / `Glob` to search the codebase. If the scope is wide or unclear, delegate to `Agent` (subagent_type: Explore) for parallel exploration.
- Identify:
  - Relevant files, functions, or components
  - Existing similar implementations to use as a reference pattern
  - Impact scope (callers, dependencies, config files, existing tests)
  - How this maps onto this dotfiles repo's structure (`CLAUDE.md`: `bin/`, `.config/`, `etc/mac/`, etc.)

This step only reads code via `Read` / `Grep` / `Glob` — do not modify any files yet.

## Step 3: Check readiness against a "ready to implement" checklist

Evaluate the issue against:

- [ ] Problem statement is unambiguous (what & why)
- [ ] Reproduction steps (bug) or acceptance criteria (feature) are present
- [ ] Affected files/components are identified
- [ ] Implementation approach is concrete enough to start coding from (not just "what", but "how")
- [ ] Edge cases and out-of-scope items are noted where relevant
- [ ] No open design decision remains that only the user can make

Anything unchecked is a gap to close in the following steps.

## Step 4: Optional feasibility check (trial implementation)

Only if the investigation leaves genuine uncertainty about whether an approach actually works (e.g. an unfamiliar CLI flag, a library's behavior, whether a config key exists), and it can be checked quickly and safely:

- Make the smallest possible throwaway change or run the smallest possible probing command to confirm the behavior.
- **Never commit, push, or install packages during this check.**
- **Always revert before continuing** — `git checkout -- <file>` for tracked-file edits, `rm` for new files, `git stash drop` if stashed. Confirm with `git status --short` that the working tree is clean again before moving on.
- Skip this step entirely if there's no real uncertainty — don't manufacture work.

Fold whatever was learned into the polished issue body in Step 6.

## Step 5: Ask the user only about genuine judgment calls

Use `AskUserQuestion` for decisions investigation cannot resolve on its own (e.g. "replace the old behavior or add this alongside it?"). Do not ask about anything resolvable by reading the code — resolve those yourself and fold the answer into the draft.

Keep questions minimal — only what's blocking a concrete implementation plan.

## Step 6: Draft the polished issue

Adapt section headings to the issue's original language (Japanese shown here):

```
## 概要
<refined problem statement — what & why, preserving the original intent>

## 実装方針
<concrete enough to start coding from>
- 変更が想定されるファイル:
  - <path> — <what changes and why>
  - ...

## 受け入れ基準
- [ ] <criterion>
- [ ] <criterion>

## 除外事項
<optional — only if scope needed narrowing>

## 参考
<preserve original links/references from the issue>
```

If the original title is unclear or no longer matches the refined scope, propose an updated title too.

## Step 7: Preview and confirm

Show the user, in Japanese:

```
---
現在のタイトル: <old title>
新しいタイトル : <new title, or "変更なし">

--- 現在の本文 ---
<old body>

--- 磨き上げ後の本文 ---
<new body>
---
```

Ask: 「このIssueを更新しますか？ (yes / edit / cancel)」

- **yes** → Step 8
- **edit** → ask what to change, revise, show the preview again
- **cancel** → stop without changing anything

## Step 8: Apply the update

```bash
gh issue edit $ISSUE \
  --title "<title>" \
  --body "$(cat <<'EOF'
<body>
EOF
)"
```

Omit `--title` if unchanged. Report the issue URL after updating.

## Notes

- Never create branches, commits, or leave code changes behind — this command only investigates and edits the Issue.
- Never install packages.
- If ambiguity can be resolved by reading the code, resolve it yourself; only ask the user for real judgment calls.

</instructions>
