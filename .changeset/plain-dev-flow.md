---
"l0st0-skills": minor
---

The dev flow's skills are now the same for every project, and you install them directly: `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `dev-queue`, `dev-retro` and `open-pr`. `/dev-setup` no longer copies them. It writes `docs/dev-flow.md` into your project, which they read, and points to it from your `AGENTS.md` or `CLAUDE.md`.

`dev-verify` uses two fresh agents side by side, one that reads the change and one that uses the app.

`/dev-retro` replaces `retro-dev-flow`: it puts each mistake it finds in finished runs where it belongs, and changes a skill's text last.

Removed: `retro-dev-flow`, and the `commit` and `merge` templates. Skills an earlier `/dev-setup` copied into your project keep working. To move over, delete those copies, install the skills, and run `/dev-setup` again.
