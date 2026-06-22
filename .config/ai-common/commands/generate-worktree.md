Generate a branch name and create a git worktree based on the current conversation context and the following instructions:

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

## Worktree Path Convention

- Worktrees are managed by `gwq` and placed under `~/worktrees`
- Path format: `~/worktrees/<host>/<owner>/<repo>/<branch>`
  - Determined automatically by `gwq` based on its `naming.template` config
- Example: for repo `dotfiles` and branch `feature/add-dark-mode` on GitHub, the path is `~/worktrees/github.com/seesaw-monster/dotfiles/feature/add-dark-mode`

## Workflow

1. **Analyze context** - Review the current conversation to identify:
   - The type of work (feature, fix, hotfix, docs, refactor, test, chore)
   - Any referenced issue number (from GitHub issue URLs, `#123` mentions, or `$ARGUMENTS`)
   - The core change being described
2. **Check current state** - Run the following to understand the starting point:
   ```bash
   git branch --show-current
   git worktree list
   ```
3. **Check for uncommitted changes** - Run `git status --short` to detect any unstaged or staged (but uncommitted) changes.
   - If changes exist, display a summary and ask the user:
     > "There are uncommitted changes in the main worktree. Do you want to bring them to the new worktree?
     > - **Yes** → stash the changes now (`git stash`), create the worktree, then apply them there (`git stash pop`)
     > - **No** → leave the changes in the main worktree as-is"
   - Wait for the user's answer before proceeding.
   - If no uncommitted changes exist, skip this step silently.

4. **Propose branch name and worktree path** - Display the suggested values with a brief explanation:
   - Which prefix was chosen and why
   - The issue number source (if any)
   - Why that verb was chosen for the description
   - The resolved worktree path
5. **Ask for confirmation** - Ask the user: "Shall I create the worktree with the command below? Or suggest an alternative name."
   ```bash
   git worktree add <worktree-path> -b <branch-name>
   ```
6. **Create the worktree** - Only after user confirms:
   ```bash
   git worktree add <worktree-path> -b <branch-name>
   ```
   If the user chose to bring changes (step 3), after creating the worktree:
   ```bash
   git stash        # stash in main worktree (if not already done before worktree creation)
   cd <worktree-path> && git stash pop
   ```
   Then report the absolute path of the new worktree so the user can `cd` into it.

## Notes

- If no issue number is found in the context or arguments, omit it from the branch name
- If the arguments contain a GitHub issue URL (e.g. `.../issues/123`), extract the issue number from it
- If the arguments contain `#<number>`, use that as the issue number
- Do not execute git add, commit, or push
- Do not switch the current working directory; the main worktree remains unchanged
