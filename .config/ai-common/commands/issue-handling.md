Work on Issue #$ARGUMENTS

## Workflow
1. Get issue information first
2. Check the current location (main working copy vs. an existing worktree)
3. Ask the user where to do the work: new branch, new worktree, or the current location
4. Set up the chosen location (create a branch and/or worktree if needed)
5. Start working on the issue

## How to Get Issue Information
Use gh CLI to get the issue information:
```bash
# Get issue details
gh issue view $ARGUMENTS

# Get with comments
gh issue view $ARGUMENTS --comments
```

## How to Check the Current Location
Before asking, determine whether the current working directory is the main working copy or an existing worktree:
```bash
git rev-parse --git-dir --git-common-dir
git worktree list
git branch --show-current
```
- If the two paths from `--git-dir --git-common-dir` differ, the current directory is inside a worktree (not the main working copy).
- Cross-reference `git worktree list` to see the branch checked out there and whether other worktrees already exist for this repo.

Use this only as context for the question below - never pick an option automatically on the user's behalf.

## How to Choose the Work Location
After getting the issue information, ask the user how they want to proceed before touching git state. Present three options:
- **New branch** - create a branch off the current branch and switch to it
- **New worktree** - create a separate worktree so the current working directory is untouched
- **Current location** - keep working on the current branch/worktree as-is (e.g. continuing existing work)

Inform the question with what was found in "How to Check the Current Location":
- If already inside a worktree, mention which branch it's on so the user knows what "current location" means concretely.
- If in the main working copy and other worktrees already exist for this repo, mention them in case one is already set up for this issue.

If there are uncommitted changes (`git status --short`), mention that in the question since it affects which option is safe.

## How to Create a Branch
If the user chose "new branch", create it based on the issue content:
```bash
# Create and switch to a new branch
# Branch name should follow: <type>/brief-description
# Types: fix, feat, refactor, docs, chore, etc.
# Example: fix/resolve-login-error, feat/add-dark-mode
git checkout -b <type>/<brief-description>
```

## How to Create a Worktree
If the user chose "new worktree", follow the conventions in `generate-worktree.md`:
- Worktrees are managed by `gwq` and placed under `~/worktrees/<host>/<owner>/<repo>/<branch>`
- Propose the branch name and worktree path, confirm with the user, then run:
```bash
git worktree add <worktree-path> -b <branch-name>
```
- Report the absolute path of the new worktree so the user can `cd` into it. Do not switch the current working directory.

If the user chose "current location", skip branch/worktree creation entirely and proceed directly to working on the issue.

## Downloading Images
If there are image links on GitHub, download them using gh-asset before planning:
- Check if directory `.claude/local/assets` exists
- `gh-asset download <asset_id> .claude/local/assets`
- Reference: https://github.com/YuitoSato/gh-asset

If there are ambiguous points in the implementation, ask the user for clarification

No need to execute git add, commit
