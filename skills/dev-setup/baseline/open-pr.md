---
name: open-pr
description: Open or update the current branch's GitHub PR. Use when asked to open or update a PR, or to put a branch up for review.
argument-hint: "[--draft]"
---

# Open a PR

1. **Commit** what is uncommitted with the [commit](../commit/SKILL.md) skill, then `git push -u origin HEAD`. When a hook or the remote refuses the push, show its output and stop: pulling or rebasing is the user's choice.
2. **Write** the title and body for everything in `origin/{{base}}..HEAD`, the title in the commits' style, the body in a file outside the repo. {{PR template: "The body fills `<path>`, with Verified below it", or this shape}}:

   ```markdown
   <Closes #n for each issue the branch finishes, Refs #n for one it doesn't>

   ## Summary
   <what changes, for whom and why, in a few lines>

   ## Verified
   <dev-verify's record; without one, what you checked and what you didn't>
   ```

   Claim only what was run. On an open PR, keep the Verified section it has unless you were given a newer one. Read its body with `gh pr view --json body --jq .body 2>/dev/null`, since `gh` prints hints that would end up in the text.
3. **Open** it with `gh pr create --base {{base}} --title … --body-file …`, adding `--draft` when asked, or update the open one with `gh pr edit`, its title too when that no longer covers the whole branch.

Done when the open PR's head is the local HEAD. Give its link.
