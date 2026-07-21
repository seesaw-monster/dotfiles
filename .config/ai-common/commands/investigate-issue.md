---
description: Investigate the implementation for a given Issue number without making any code changes
allowed-tools: Bash(gh issue view:*), Read, Grep, Glob, Agent
argument-hint: <issue-number>
---

# /investigate-issue — Issue implementation investigation

Investigate the codebase relevant to the given Issue number and produce a report on how it could be implemented.

**This command performs investigation only. It must not create, edit, or delete any files, create branches, or make commits.**

<instructions>

## Step 0: Validate argument

Confirm `$ARGUMENTS` is a positive integer (an issue number).

If empty or not a number:
Tell the user in Japanese: 「Issue番号を指定してください。例: `/investigate-issue 123`」and **stop** (do not proceed further).

## Step 1: Fetch issue data

```bash
gh issue view $ARGUMENTS --json number,title,body,state,labels,assignees,milestone,comments,url,createdAt,updatedAt
```

If the issue can't be fetched (not found, no permission, etc.), report the error to the user in Japanese and **stop**.

Review and summarize:
- What change is being requested, based on the title and body
- What labels imply about the nature of the issue (`bug`, `feature`, `enhancement`, etc.)
- Any additional spec, constraints, or discussion in the comments
- If the body is ambiguous or lacks detail, note this for the report — do not ask clarifying questions yet; investigate first

## Step 2: Locate relevant code

Extract likely keywords from the issue's title/body/comments (feature names, command names, file names, error messages, config keys, etc.).

Use `Grep` / `Glob` to search the codebase broadly for related code. If the scope is wide or unclear, delegate to `Agent` (subagent_type: Explore) for parallel exploration.

Things to identify:
- Relevant files, functions, or components
- Existing similar implementations that could serve as a reference pattern
- Impact scope (callers, dependencies, config files, existing tests)
- How this maps onto this dotfiles repo's structure documented in `CLAUDE.md` (`bin/`, `.config/`, `etc/mac/`, etc.)

**This step only reads code via `Read` / `Grep` / `Glob` — do not modify any files.** Its findings feed into Step 3 below; do not present them as a standalone report section.

## Step 3: Sketch an implementation approach (design only, no code)

Based on the investigation, sketch what an implementation would likely involve. Do not write any actual code.

Cover:
- Files that would likely need to change (paths)
- A rough approach (e.g. new command/script, edit to an existing script, config file addition, etc.)
- Potential implementation concerns (consistency with existing conventions, impact on symlink management, interaction with gitignored personal-info files, etc.)
- Open questions the issue body doesn't answer

## Step 4: Present the investigation report

Present the following report to the user in Japanese:

```
## Issue調査レポート: #<number> <title>

### 概要
<Summary of what the issue is requesting>

### 想定される実装方針（未実装）
- <Outline of the approach>
- 変更が想定されるファイル:
  - <path>
  - ...

### 懸念点・未確定事項
- <List them, or "特になし">

---
※本調査ではコードの変更は行っていません。実装を進める場合は改めて指示してください。
```

## Notes

- Never create, edit, or delete files; never run `git add` / `git commit` / branch creation
- Never run destructive or state-changing commands (e.g. `git checkout -b`)
- If ambiguity is found, don't stop to ask — include it in the report and let the user decide at the end

</instructions>
