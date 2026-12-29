---
name: open-pr
description: "Open or update the current branch's GitHub PR: commit, push, and write its body, the Review section from dev-verify's record. Use when asked to open or update a PR, or to put a branch up for review."
argument-hint: "[--draft] [base branch, defaults to the repo's default branch]"
allowed-tools: Bash(git status:*), Bash(git rev-parse:*), Bash(git log:*), Bash(git diff:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(git fetch:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr edit:*), Bash(gh issue view:*), Bash(*/open-pr/scripts/*), Bash(*/commit/scripts/*), Read, Write, Skill
---

# /open-pr

Take the current branch from working tree to an open PR. The scripts' output is all you need, not their source.

1. **Start.** In one call, run [../commit/scripts/base-branch.sh](../commit/scripts/base-branch.sh) `--guard` and `gh pr view --json state,title,body`, and read [PR-BODY.md](PR-BODY.md). The guard prints the base, which one in `$ARGUMENTS` replaces. Exit 4 (a protected branch, clean tree) or no remote stops; exit 3 goes on. `git fetch origin <base>`.
2. **Commit.** If `git status --short` shows changes, run the `commit` skill.
3. **Push.** `git push -u origin HEAD`. When `commit` left files out and the repo's pre-push hook refuses a dirty tree, run [scripts/set-aside.sh](scripts/set-aside.sh) `<paths>` before it and `set-aside.sh --restore` after it, even if it fails. On a hook failure, show it and stop. On a non-fast-forward rejection, show git's output, suggest `git pull --rebase`, and leave the choice to the user.
4. **Title and body.** The title is one line for all of `origin/<base>..HEAD`, in the style and scopes of `git log --oneline -30 origin/<base>`, or Conventional Commits where that shows no clear one, with this work's own ticket key where the style has one. Write the body as PR-BODY.md says, in a scratchpad file. To edit an existing body, fill that file with `gh pr view --json body -q .body ><file>`: gh prints hints on stderr, which a shell tool's captured output mixes in. Evidence is only what dev-verify's record, this session or CI already showed; without a Before, leave it out. A picture goes in as a Markdown image on its local path, with `--attach <path>` on step 6's command, which uploads it.
5. **Check.** Run [scripts/check-body.sh](scripts/check-body.sh) `<body file>`, with `--template <file>` when the repo has a PR template of its own, and fix the body until it prints `check-body: clean`.
6. **Open or update.** On an `OPEN` PR, run `gh pr edit --body-file <file>`, adding `--title "<title>"` when its title isn't in that style or doesn't cover the whole branch. Otherwise run `gh pr create --base <base> --title "<title>" --body-file <file>`, adding `--draft` when `$ARGUMENTS` has it or the commits read as work in progress.

Done when `git status -sb` shows the branch level with its upstream and an open PR covers it.

Report the PR URL, commits pushed, and each file left uncommitted and why.
