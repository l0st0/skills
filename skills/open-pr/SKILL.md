---
name: open-pr
description: Commit, push, and open or update the branch's PR. Use when asked to open or update a PR.
---

# /open-pr

1. Commit what belongs to the change in Conventional Commits, each sound on its own, and push. On a protected branch, cut a new one first. Leave out, and name, a file the change didn't cause or that may hold a secret.
2. Write the body in the project's `GLOSSARY.md` words, brief, and keep a Verified section that is there:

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

   `Closes` is for work that is finished, `Refs` for the rest. Close the report a finished spec sits under too, since GitHub doesn't.
3. The title is one Conventional Commits line for the whole branch, since a squash makes it the commit.

Done when the branch is level with its upstream and an open PR covers it.
