---
description: Triage open issues — evaluate staleness, relevance, and actionability, then recommend KEEP / CLOSE / NEEDS_INFO with reasons
argument-hint: <issue-number>
---

Triage GitHub Issues in the current repository and determine whether each should be kept, closed, or moved to needs-info status.

## How to invoke

```
/triage-issues 97     # evaluate a single issue by number
/triage-issues        # scan all open issues (default 180-day staleness threshold)
/triage-issues 90     # scan all open issues with 90-day threshold
```

`$ARGUMENTS` is interpreted as follows:

- If `$ARGUMENTS` is a **positive integer that looks like an issue number** (e.g. `97`): triage that single issue.
- If `$ARGUMENTS` is empty: scan all open issues (staleness threshold: default 180 days).

---

## Mode A — Single Issue Triage

When an issue number is provided, perform a deep evaluation of that one issue.

### Step A-1: Fetch issue data

```bash
gh issue view $ARGUMENTS --json number,title,body,state,createdAt,updatedAt,labels,assignees,milestone,comments
```

Also search for related PRs and commits:

```bash
gh pr list --search "$ARGUMENTS" --state all --json number,title,state,mergedAt | head -5
git log --oneline --all --grep="#$ARGUMENTS" | head -10
```

### Step A-2: Evaluate

Apply the criteria below and decide on a verdict.

### Step A-3: Present verdict

```
## Triage: #<number> <title>

Verdict: KEEP | CLOSE | NEEDS_INFO

Reason:
- <bullet explaining the main reason>
- <additional context if any>

Suggested action:
  gh issue close <number> --comment "<reason>"
  # or
  gh issue comment <number> --body "<needs-info message>"
```

### Step A-4: Confirm and act

Ask the user:

> "この判定でよければ操作を実行します。実行しますか？ (yes / no)"

Execute only after explicit confirmation. Do NOT act without it.

---

## Mode B — Bulk Triage (no issue number given)

### Step B-1: Fetch all open issues

```bash
THRESHOLD="${ARGUMENTS:-180}"
gh issue list --state open --limit 200 \
  --json number,title,body,createdAt,updatedAt,labels,assignees,milestone \
  | jq --argjson days "$THRESHOLD" '
      now as $now |
      map(. + {
        age_days: (($now - (.updatedAt | fromdateiso8601)) / 86400 | floor),
        is_stale: (($now - (.updatedAt | fromdateiso8601)) / 86400 >= $days)
      })
    '
```

### Step B-2: Evaluate each issue

Apply the criteria table to every issue.

### Step B-3: Generate triage report

```
## Triage Report  (threshold: <N> days, total open: <count>)

### 🔴 CLOSE (<count>)
- #<number>  <title>
  Reason: <one-line reason>

### 🟡 NEEDS_INFO (<count>)
- #<number>  <title>
  Reason: <one-line reason>
  Suggested comment: "<short message>"

### 🟢 KEEP (<count>)
- #<number>  <title>
  Reason: <one-line reason>
```

### Step B-4: Confirm and act

Ask the user:

> "上記の判定でよければ CLOSE / NEEDS_INFO の操作を実行します。実行しますか？ (yes / no / edit)"

Execute `gh issue close` and `gh issue comment` only after confirmation.

---

## Evaluation Criteria

| Criterion | Signal | Typical verdict |
|-----------|--------|-----------------|
| `duplicate` label | Exact duplicate of another issue | CLOSE |
| `wontfix` / `invalid` label | Intentionally declined | CLOSE |
| Already fixed in merged PR/commit | Referenced and resolved | CLOSE |
| Stale + no assignee + no discussion | Forgotten with no momentum | CLOSE |
| Body empty or title-only | No reproduction steps or context | NEEDS_INFO |
| `waiting-for-info` label, no reply > threshold | Requester went silent | NEEDS_INFO |
| Has milestone | Planned work, even if quiet | KEEP (escalate to NEEDS_INFO if very stale) |
| `pinned` label | Deliberately pinned | KEEP always |
| Active discussion or recent commit reference | Still being worked on | KEEP |
| Assigned to someone | Someone owns it | KEEP |

---

## Notes

- Always run `gh auth status` first to confirm authentication
- Issues with a milestone set must not be CLOSE — escalate to NEEDS_INFO at most
- `pinned` label → always KEEP, no exceptions
- Do NOT close or comment without explicit user confirmation
