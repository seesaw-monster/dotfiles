---
description: Triage open issues — evaluate staleness, relevance, and actionability, then recommend KEEP / CLOSE / NEEDS_INFO with reasons
argument-hint: <issue-number>
---

Triage GitHub Issues in the current repository and determine whether each should be kept, closed, or moved to needs-info status.

Evaluation philosophy: **content quality comes first**. Age (staleness) alone is never sufficient reason to close an issue. Use staleness as a supporting signal only when combined with a content-quality problem (unclear body, no reproduction steps, etc.).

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

Apply the criteria table in order. Ask yourself:
1. **Is the content actionable?** — Does the body contain enough information to reproduce or fix the problem?
2. **Is it still relevant?** — Has it been resolved in a merged PR or commit?
3. **Is someone engaged?** — Assignee, recent comments, linked milestone?

Only after answering these questions, consider age as a tiebreaker. Do NOT close an issue solely because it is old.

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

For each issue, evaluate in this order:
1. **Content quality first** — is the body actionable? Does it have reproduction steps (if a bug)? Is there a clear problem statement?
2. **Resolution status** — search PRs and commits for references; if resolved, CLOSE regardless of age.
3. **Engagement signals** — assignee, milestone, recent comments indicate KEEP.
4. **Staleness as amplifier only** — if content is already weak, staleness strengthens the case for CLOSE or NEEDS_INFO; if content is solid, staleness alone does not change the verdict.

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

Evaluate in the order listed. The first matching rule wins.

### Primary — content-based (evaluated before time signals)

| Criterion | Signal | Verdict |
|-----------|--------|---------|
| `duplicate` label | Exact duplicate of another open issue | CLOSE |
| `wontfix` / `invalid` label | Intentionally declined by maintainer | CLOSE |
| Already fixed in a merged PR or commit | Problem is gone; verify in code/git log | CLOSE |
| Body empty or title-only, no follow-up | No actionable information; requester never elaborated | CLOSE |
| Problem statement is vague AND no one engaged | Cannot be acted on as written | NEEDS_INFO |
| No reproduction steps for a bug report | Cannot verify or fix without them | NEEDS_INFO |
| `waiting-for-info` label AND requester never replied | Reporter went silent after info was requested | NEEDS_INFO (→ CLOSE after second ping) |
| `pinned` label | Deliberately pinned by maintainer | KEEP (always) |
| Has milestone | Planned work | KEEP (at most NEEDS_INFO if body is unclear) |
| Assigned to someone | Someone owns it | KEEP |
| Clear problem statement + reproduction steps | Actionable even if quiet | KEEP |
| Active discussion or recent commit reference | Still being worked on | KEEP |

### Secondary — time as a supporting signal only

Staleness **alone does not justify CLOSE**. Apply it only to amplify a content-quality problem already identified above:

| Content problem | + Stale? | Final verdict |
|-----------------|----------|---------------|
| Vague body, no engagement | Yes | Upgrade NEEDS_INFO → CLOSE |
| Clear bug, no assignee, no activity | Yes | KEEP (still actionable) |
| `waiting-for-info`, no reply | Yes (> threshold) | CLOSE |
| Body is solid, milestone set | Yes | KEEP |

---

## Notes

- Always run `gh auth status` first to confirm authentication
- Issues with a milestone set must not be CLOSE — escalate to NEEDS_INFO at most
- `pinned` label → always KEEP, no exceptions
- Do NOT close or comment without explicit user confirmation
- **Staleness is a supporting signal only** — never the primary reason for CLOSE. A well-written, unresolved issue should be KEEP even if it has been quiet for years.
