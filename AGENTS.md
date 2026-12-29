The same tree ships two ways: the [skills CLI](https://skills.sh), which reads `skills/*/SKILL.md` directly, and as a Claude Code plugin via `.claude-plugin/`.

`skills/dev-setup/baseline/` holds the dev flow's skills as templates. `/dev-setup` copies them into a project, where they belong to that team and grow with it, so the baseline stays general and short:

- It holds what helps any project on GitHub. What differs per project is a blank, `{{name: what goes there}}`, which later uses in any file repeat as `{{name}}`. This repo is public: no command, path or service of a real project goes in.
- It gives the steps and why they matter, with plain `git` and `gh` commands and no scripts. A new sentence replaces one where it can, since a team adds its own rules with `/dev-improve`.
- Each file is `<name>.md`, not `SKILL.md`, so an install adds only `dev-setup`. Links between them are written as they resolve in the copies: `../commit/SKILL.md`.
- `/dev-setup update` reads each release's diff of this folder, so one change does one thing, and its changeset says what a copy gains.

Releases run through [Changesets](https://changesets.dev). A PR that changes what users get (a skill, the baseline, the plugin manifest, install steps) adds a changeset under `.changeset/`; see `.changeset/README.md`. Never bump `version` by hand: the release workflow's "chore: version skills" PR bumps `package.json`, `.claude-plugin/plugin.json` and `baseline/VERSION` together, and plugin installs update only when that version changes.
