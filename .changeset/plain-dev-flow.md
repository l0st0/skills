---
"l0st0-skills": minor
---

The dev flow's skills are now the same for every project, and you install them directly: `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `dev-queue` and `open-pr`. `/dev-setup` no longer copies them. It writes one `## Dev flow` section into your project's `AGENTS.md` or `CLAUDE.md`, which they read.

`dev-verify` uses two fresh agents side by side, one that reads the change and one that uses the app. `/dev-run` is new, and early: it builds and lands every issue labelled `ready`, one after another, on one yes.

Removed: `retro-dev-flow`, and the `commit` and `merge` templates. Skills an earlier `/dev-setup` copied into your project keep working. To move over, delete those copies, install the skills, and run `/dev-setup` again.
