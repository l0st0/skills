---
"l0st0-skills": major
---

The dev flow is now a starter you copy and own. `/dev-setup` writes short versions of `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `commit`, `open-pr` and `merge` into your project's `.claude/skills/`, with your own commands in them, and they are yours to change. `/dev-setup update` later offers what the baseline improved, without overwriting your edits. The new `/dev-improve` looks back over your recent work and proposes edits to your copies.

Removed: the seven flow skills as installed skills, and their scripts. Coming from 2.0.0, remove them with `npx skills remove -g commit dev-build dev-ship dev-spec dev-verify merge open-pr`, since an installed copy wins over the project's. Then run `/dev-setup`, which takes its answers from your `## Dev flow` section and offers to drop it.
