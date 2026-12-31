The same tree ships two ways: the [skills CLI](https://skills.sh), which reads `skills/*/SKILL.md` directly, and as a Claude Code plugin via `.claude-plugin/`.

`skills/dev-*` and `skills/open-pr` are copies. The maintainer's private setup holds the source, and its publish script replaces them whole, so a change made only here is lost: bring it to the source first. They hold only steps, the same for any project on GitHub. This repo is public: no command, path or service of a real project goes in. What differs per project is a line of the `docs/dev-flow.md` that `/dev-setup` writes there.

`skills/dev-setup/tips.md` holds what only some projects need. A tip gets in when an agent really got it wrong, or the damage would be silent and hard to undo; when an agent can tell from the project whether it applies; and when no script, check or safer default prevents it.

Releases run through [Changesets](https://changesets.dev). A PR that changes what users get (a skill, the plugin manifest, install steps) adds a changeset under `.changeset/`; see `.changeset/README.md`. Never bump `version` by hand: the release workflow's "chore: version skills" PR bumps `package.json` and `.claude-plugin/plugin.json` together, and plugin installs update only when that version changes.
