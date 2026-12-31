# l0st0-skills

## 0.0.2

### Patch Changes

- [#84](https://github.com/l0st0/skills/pull/84) [`867eb4e`](https://github.com/l0st0/skills/commit/867eb4edb5c1139d86922aa92a0f7413afdecd8c) Thanks [@l0st0](https://github.com/l0st0)! - dev-verify: it settles findings only once the reader and the runner have both reported. The PR's Verified section now names each finding it dropped and why, and lists fixes made after the last check under Not checked.

## 0.0.1

The first release: a short dev flow for Claude Code and GitHub.

- `/dev-setup` looks at a project and writes how to check, run, merge and deploy it in `docs/dev-flow.md`. The other skills read that file.
- `/dev-spec` settles a change with you and writes it as a GitHub issue.
- `/dev-build` builds it with its tests in a draft PR. `dev-verify` then has one new agent read the code and another use the app.
- `/dev-ship` merges the PR, watches the deploy and checks the live app.
- `/dev-queue` sorts the open issues by what to do next.
- `/dev-retro` finds what went wrong in finished work and proposes how to prevent it.
- `open-pr` commits, pushes and writes the PR.
- `/prune-tests` removes the tests that catch nothing.
