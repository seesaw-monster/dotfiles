Generate a branch name based on the current conversation context and the following instructions:

$ARGUMENTS

## Naming Rules

| Rule | Detail |
|------|--------|
| Format (with issue) | `<prefix>/<issue-number>-<brief-description>` |
| Format (without issue) | `<prefix>/<brief-description>` |
| Prefixes | `feature/`, `fix/`, `hotfix/`, `docs/`, `refactor/`, `test/`, `chore/` |
| Case | Lowercase only |
| Word separator | Hyphens (`-`) |
| Description | Must start with a verb: add, fix, update, remove, refactor, implement, etc. |
| Language | English |
| Max length | Keep the total branch name under 60 characters |

### Prefix Selection Guide

| Prefix | Use when |
|--------|----------|
| `feature/` | Adding new functionality |
| `fix/` | Fixing a bug |
| `hotfix/` | Urgent fix for production |
| `docs/` | Documentation changes only |
| `refactor/` | Code restructuring without behavior change |
| `test/` | Adding or updating tests |
| `chore/` | Config, CI/CD, build scripts, dependency updates |

### Examples

- `feature/123-add-dark-mode-toggle`
- `fix/456-fix-login-redirect-loop`
- `refactor/improve-auth-middleware`
- `docs/789-update-api-reference`
- `chore/104-update-dependencies`
- `feature/multi-bulk-import` (when spanning multiple issues)

## Workflow

1. **Analyze context** - Review the current conversation to identify:
   - The type of work (feature, fix, hotfix, docs, refactor, test, chore)
   - Any referenced issue number (from GitHub issue URLs, `#123` mentions, or `$ARGUMENTS`)
   - The core change being described
2. **Check current branch** - Run `git branch --show-current` to understand the starting point
3. **Propose the branch name** - Display the suggested name with a brief explanation:
   - Which prefix was chosen and why
   - The issue number source (if any)
   - Why that verb was chosen for the description
4. **Ask for confirmation** - Ask the user: "Shall I create this branch with `git checkout -b <name>`? Or suggest an alternative name."
5. **Create the branch** - Only after user confirms:
   ```bash
   git checkout -b <branch-name>
   ```

## Notes

- If no issue number is found in the context or arguments, omit it from the branch name
- If the arguments contain a GitHub issue URL (e.g. `.../issues/123`), extract the issue number from it
- If the arguments contain `#<number>`, use that as the issue number
- Do not execute git add, commit, or push
