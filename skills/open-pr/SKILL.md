---
name: open-pr
description: Commit, push, and open or update the branch's PR. Use when asked to open or update a PR.
---

# /open-pr

1. Take the base branch and the check before a commit from the project's `docs/dev-flow.md`; without one, the base is the default branch. A release PR takes its base and head from the Release line. Commit what belongs to the change in Conventional Commits, each sound on its own, and push. On a protected branch, cut a new one first, except for a release. Leave out, and name, a change this branch's work didn't make and a file that may hold a secret.
2. Write the body in the words of the project's glossary, brief, and keep a Verified section that is there:

   ```markdown
   Closes #<n>

   ## Summary
   <what changes and why; a small tree, diff or diagram where it shows it faster than words>

   ## Evidence
   **Before:** <screenshot, output or red test>
   **After:** <the same, now>

   ## Blast radius
   <who is hurt if this is wrong>
   ```

   `Closes` is for work that is finished, `Refs` for the rest. The report a finished spec sits under gets a `Closes` line too, since GitHub leaves it open.
3. The title is one Conventional Commits line for the whole branch, since a squash makes it the commit.

Done when the branch is level with its upstream and an open PR to its base covers it.
