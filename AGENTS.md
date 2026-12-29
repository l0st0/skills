The same tree ships two ways: the [skills CLI](https://skills.sh), which reads `skills/*/SKILL.md` directly, and as a Claude Code plugin via `.claude-plugin/`.

`skills/dev-setup/baseline/` holds the dev flow's skills as templates. `/dev-setup` copies them into a project, where they belong to that team and grow with it, so the baseline stays general and short:

- It holds what helps any project on GitHub. What differs per project is a blank, `{{name: what goes there}}`, which later uses in any file repeat as `{{name}}`. This repo is public: no command, path or service of a real project goes in.
- It gives the steps and why they matter, with plain `git` and `gh` commands and no scripts. A new sentence replaces one where it can, since a team adds its own rules with `/retro-dev-flow`.
- Each file is `<name>.md`, not `SKILL.md`, so an install doesn't add them. Links between them are written as they resolve in the copies: `../commit/SKILL.md`.
- `/retro-dev-flow` reads each release's diff of this folder and the tips, so one change does one thing, and its changeset says what a project gains.
- The baseline is made from the maintainer's own private skills, which stay as they are. To refresh it, read what changed there and in their retros since the last release, and bring over what an agent got wrong and would get wrong elsewhere, rewritten without anything private. The maintainer picks.

`skills/dev-setup/tips.md` holds what only some projects need. A tip gets in when an agent really got it wrong, or the damage would be silent and hard to undo; when an agent can tell from the project whether it applies; and when no script, check or safer default prevents it.

`skills/retro-dev-flow/` improves the skills a project already has. It reads the baseline and tips from `../dev-setup/`, so the two are installed together. It serves the flow it finds, and never steers it towards the baseline's.

Releases run through [Changesets](https://changesets.dev). A PR that changes what users get (a skill, the baseline, the plugin manifest, install steps) adds a changeset under `.changeset/`; see `.changeset/README.md`. Never bump `version` by hand: the release workflow's "chore: version skills" PR bumps `package.json`, `.claude-plugin/plugin.json` and `baseline/VERSION` together, and plugin installs update only when that version changes.
