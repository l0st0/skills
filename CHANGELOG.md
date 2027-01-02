# l0st0-skills

## 0.0.7

### Patch Changes

- [#96](https://github.com/l0st0/dev-skills/pull/96) [`7e099ac`](https://github.com/l0st0/dev-skills/commit/7e099ac75bc2a17b720bc0a5de9574811bd47bbe) Thanks [@l0st0](https://github.com/l0st0)! - New: `/dev-docs` polishes the docs your agents work from. The other skills now ask you sooner and leave less for later.
  
  - **`/dev-docs`** holds your project's docs, and the skills it wrote itself, line by line against the code, and follows a few merged PRs on paper to see what an agent had to guess. It corrects what is wrong in a PR, and asks only what is yours to decide. With `report` it changes nothing. On long docs it uses many tokens, so start with one folder.
  - **`project-docs.md`**, in `/dev-setup`, takes the place of `doc-names.md`. It also says when a line earns its place and how to write it, and `/dev-build`, `/dev-retro` and `/dev-setup` follow it.
  - **`/dev-build`** asks you as soon as it meets something only you can decide, and builds the rest meanwhile.
  - **`dev-verify`** waits for your answers before its second round. It fixes or asks about an older fault it meets, and files an issue only when the fix needs a spec of its own. A change to docs alone now gets a reader too.
  - **`/dev-setup`** writes down where the live secrets and settings are listed, and makes the agent instructions where a project has none.
  - **Three new tips**: tests that stay green with their subject broken, apps that save while the person goes on, and patterns that are slow on crafted text.

## 0.0.6

### Patch Changes

- [#94](https://github.com/l0st0/dev-skills/pull/94) [`c42b87a`](https://github.com/l0st0/dev-skills/commit/c42b87a66359a71a4c85d25a5417dcb9a3f98dbd) Thanks [@l0st0](https://github.com/l0st0)! - The skills are easier to follow, and a check finds more before it asks you.
  
  - `/dev-build` looks at each screen it changed at the narrowest and the widest size, with filters on, panels open and long texts. It settles a fault it meets by the same rules as `dev-verify`, and builds and checks what your answers change.
  - `dev-verify` searches the spec before it asks you. It fixes the same fault in similar places, and repeats the steps of each finding it fixed in the app before its second round. A fault your change brought that needs a design is now a question to you.
  - `/dev-retro` looks for the cause of a slow run in your project first: its commands, CI, docs and machine. It proposes a change to these skills only when that prevents harm, or hours lost in more than one run.
  - Long steps in `/dev-spec`, `/dev-ship`, `/dev-setup` and `/dev-retro` are now short lists.

## 0.0.5

### Patch Changes

- [#92](https://github.com/l0st0/dev-skills/pull/92) [`f2b008b`](https://github.com/l0st0/dev-skills/commit/f2b008b0806496d91126f8f017435ecc0a83dae6) Thanks [@l0st0](https://github.com/l0st0)! - The flow now looks at its own speed, without dropping a check.
  
  - `/dev-retro` times each run (build, verify, ship) and looks into the longest waits. It also checks that what earlier retros put in place still stands and works.
  - `dev-verify` can use more than one agent to try the app, and waits for all of them.
  - A new tip for projects where scripts drive the app: wait for what the page shows, not for a time, and run a loop once before you run it for every case.

## 0.0.4

### Patch Changes

- [#90](https://github.com/l0st0/dev-skills/pull/90) [`dca6781`](https://github.com/l0st0/dev-skills/commit/dca6781dc693d4e4c957198c2d3e85bb20048f82) Thanks [@l0st0](https://github.com/l0st0)! - Lessons from finished work now have one clear place, and docs stay short and true.
  
  - `/dev-retro` leaves a `## Retro` comment on each PR it read, so the next one starts with the PRs nobody has looked at and can count what came back.
  - `/dev-retro` puts what holds in one part of the code in a doc of its own, and checks whether a tip now applies to your project. It proposes a change to these skills only when it is general, minimal and valuable.
  - `/dev-setup` and `/dev-retro` suggest a name for each kind of doc your project lacks. Files you already have keep theirs.
  - `/dev-setup` comes with a guide to writing `docs/local-testing.md`.
  - `/dev-build` corrects the doc lines its change made untrue.
  - `dev-verify` leaves the branch alone until both of its checks have reported.

## 0.0.3

### Patch Changes

- [#89](https://github.com/l0st0/dev-skills/pull/89) [`f584d4e`](https://github.com/l0st0/dev-skills/commit/f584d4ed3b87aea81e760492ead7ffc52a3ccdef) Thanks [@l0st0](https://github.com/l0st0)! - The dev flow now fits projects where a merge doesn't go straight to production, or where someone else merges. A `docs/dev-flow.md` you already have keeps working.
  
  - `/dev-setup` works in a fresh worktree, reads what GitHub really enforces, and corrects docs that contradict the flow. It writes two new lines: Ask first, and Release for projects that release separately. A new agent then walks one change through the skills to find what is still missing.
  - `/dev-ship` stops when someone else merges and goes on once they have. It never deletes a protected or long-lived branch, and outside production it may do what the Live line allows.
  - `/dev-build` also stops for what your project says to ask first.
  - `open-pr` can open a release PR, and `/dev-queue` knows issues that wait for a release.
  - `/dev-setup` and `/dev-retro` offer to send feedback about a skill here. You see the exact text first, and it leaves out your project's details.
  - The `ready` label is gone: `/dev-spec` no longer sets it and `/dev-queue` no longer needs it.

- [#87](https://github.com/l0st0/dev-skills/pull/87) [`62a7118`](https://github.com/l0st0/dev-skills/commit/62a7118e0207e4f0e7a63d30916c9dca57bd4b65) Thanks [@l0st0](https://github.com/l0st0)! - The repo is now `l0st0/dev-skills`. Existing installs go on updating from the old address, and the plugin keeps its name, `l0st0-skills`.

- [#87](https://github.com/l0st0/dev-skills/pull/87) [`62a7118`](https://github.com/l0st0/dev-skills/commit/62a7118e0207e4f0e7a63d30916c9dca57bd4b65) Thanks [@l0st0](https://github.com/l0st0)! - dev-spec: a spec that points to a prototype names its pushed branch and says what to match in it.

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
