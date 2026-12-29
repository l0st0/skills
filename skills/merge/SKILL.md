---
name: merge
description: Merge a PR once CI passed on it, then return to an up-to-date base branch. Use when asked to merge a PR.
argument-hint: "[PR number, defaults to the current branch's PR]"
allowed-tools: Bash(cd:*), Bash(*/merge/scripts/*), Bash(gh pr diff:*), Bash(gh pr edit:*), AskUserQuestion, ExitWorktree
---

# /merge

Merge a pull request, the number in `$ARGUMENTS` or else the current branch's PR, and return to its base. When a script stops, its output says what to do.

1. **Merge.** Run [scripts/merge.sh](scripts/merge.sh) `[<pr>]` with the longest timeout the tool allows. It readies a draft, since asking to merge is the yes for that, waits for the checks, and squashes, pinned to the head commit it read, once CI passed on that commit.
   - Exit 0: merged; its last line names the head branch.
   - Exit 1: report its output and stop. A PR without green CI is never merged another way, such as `gh pr merge`. When branch protection wants a review, ask before rerunning with `--admin`, which doesn't skip CI.
   - Exit 3: the title, which the squash makes the commit on the base, isn't Conventional Commits, which the base's history uses. Retitle the PR from what its diff does, with the command it prints, and rerun.
   - Exit 4: squash doesn't fit. Ask with `AskUserQuestion`, squash still offered beside the methods it lists, and rerun with `--method <pick>`.
   - Exit 5 or a timeout: run it again, twice at most. A job still queued then has no runner: stop and report it.
2. **Worktree.** Run [scripts/remove-worktree.sh](scripts/remove-worktree.sh) `<head>`, followed by the remover the setup's Worktree line names, if any (the setup is the `## Dev flow` section of the agent instructions), doing what it prints on exit 1 or 3.
3. **Return to base.** Run [scripts/return-to-base.sh](scripts/return-to-base.sh) `<pr>`.

Done when return-to-base.sh ends on `on <base> at <merge commit>`, or remove-worktree.sh kept the worktree and you reported it.

Report the merge commit, the method and the final state.
