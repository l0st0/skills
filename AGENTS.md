The same tree ships two ways: the [skills CLI](https://skills.sh), which reads `skills/*/SKILL.md` directly, and as a Claude Code plugin via `.claude-plugin/`.

The `dev-*`, `commit`, `open-pr` and `merge` skills run in projects this repo knows nothing about, and this repo is public. What differs per project comes from its setup, whose lines and defaults `skills/dev-setup/SKILL.md` defines: a skill names the line ("the setup's Check"), never a project's command, path or service. They link to each other's files, so the eight keep their names and stay side by side.

Releases run through [Changesets](https://changesets.dev). A PR that changes what users get (a skill, its scripts, the plugin manifest, install steps) adds a changeset under `.changeset/`; see `.changeset/README.md`. Never bump `version` by hand: the release workflow's "chore: version skills" PR bumps `package.json` and `.claude-plugin/plugin.json` together, and plugin installs update only when that version changes.

## Dev flow

- **Check**: `scripts/run-tests.sh`, before each commit
- **Changed tests**: `scripts/run-tests.sh`, for the whole branch too
- **Whole suite**: CI's `check.yml`, on each PR
- **Merge**: `/dev-ship`
- **Deploy**: none; the release workflow opens the version PR, which a person merges
