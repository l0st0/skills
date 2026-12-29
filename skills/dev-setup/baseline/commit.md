---
name: commit
description: Commit the working tree as small, atomic commits in the project's own message style. Use when asked to commit changes.
---

# Commit

1. **Look.** `git status --short`, `git diff HEAD` and `git log --oneline -20`. On `{{base: the branch PRs target}}`, cut `<type>/<short-name>` first, unless the user wants the commit there.
2. **Group** the changes so each commit is one thing that works alone. Leave out what this work doesn't explain and anything that may hold a secret, and name it in your report.
3. **Commit** each group, staged by path, with a message in {{message style: such as "Conventional Commits, lowercase and imperative: `fix(auth): refresh the session`"}}. Name the issue it belongs to as `Refs #<n>`.

Done when `git status --short` lists only what you left out on purpose.
