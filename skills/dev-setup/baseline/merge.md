---
name: merge
description: Merge a PR once CI passed on it, then return to an up-to-date base branch. Use when asked to merge a PR.
argument-hint: "[PR, defaults to the current branch's]"
---

# Merge

1. **Read** the PR: `gh pr view <pr> --json number,state,isDraft,mergeable,reviewDecision,baseRefName,headRefName,headRefOid`. Ready a draft with `gh pr ready <pr>`, and give any checks that starts a moment to appear. A conflict stops here.
2. **Wait** for `gh pr checks <pr> --watch`. A watch that ends in an error may have lost its connection: look again, and only a check listed as failed is red. Go on only when every check passed or was skipped on purpose, the project's own CI among them, since other apps' checks can be green on a commit it never ran on. {{CI: "This project always has checks, so none means they haven't started", or "This project has no CI: `<command>` passes on HEAD here instead"}}. A red check goes to the user, and so does a missing review{{review rule: such as ", which CONTRIBUTING asks for", or cut this}}.
3. **Merge** exactly what you read: `gh pr merge <pr> {{method: --squash, --merge or --rebase}} --match-head-commit <headRefOid>`. When GitHub refuses, stop and show why: `--admin`, another method or a newer head is the user's call.
4. **Return.** Remove the branch's worktree from the main checkout with `git worktree remove <path>`. When git refuses, keep it and say what it still holds. Then, where the main checkout is clean and on the base or the merged branch, switch to the base and `git pull --ff-only`. One that holds other work stays as it is: `git fetch`, and say so. Delete the local branch if its tip is the `headRefOid` you merged.

Done when the PR reads `MERGED` and the base here holds it, or you reported what stopped it.
