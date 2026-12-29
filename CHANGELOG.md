# l0st0-skills

## 3.0.0

### Major Changes

- [#72](https://github.com/l0st0/skills/pull/72) [`340d83c`](https://github.com/l0st0/skills/commit/340d83ced3c5d5f4c26c4a11cea7e8186ca406ba) Thanks [@l0st0](https://github.com/l0st0)! - The dev flow is now a starter you copy and own. `/dev-setup` writes short versions of `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `commit`, `open-pr` and `merge` into your project's `.claude/skills/`, with your own commands in them, and they are yours to change. `/dev-setup update` later offers what the baseline improved, without overwriting your edits. The new `/dev-improve` looks back over your recent work and proposes edits to your copies.
  
  Removed: the seven flow skills as installed skills, and their scripts. Coming from 2.0.0, remove them with `npx skills remove -g commit dev-build dev-ship dev-spec dev-verify merge open-pr`, since an installed copy wins over the project's. Then run `/dev-setup`, which takes its answers from your `## Dev flow` section and offers to drop it.

## 2.0.0

### Major Changes

- [#66](https://github.com/l0st0/skills/pull/66) [`cfa3960`](https://github.com/l0st0/skills/commit/cfa3960af34f3f860169918b4cc2aae42b5ac042) Thanks [@l0st0](https://github.com/l0st0)! - The dev flow replaces the verify skills. `/dev-spec` settles a change as one GitHub issue, `/dev-build` builds and verifies it in one run, and `/dev-ship` takes it to a PR that is ready to merge, then checks the deploy after you merged. `commit`, `open-pr` and `merge` are the steps they share. Type `/dev-setup` once per project: it writes the commands and rules the others read, and who merges, which is you unless you say otherwise.
  
  Removed: `verify-change`, `check-side-effects` and `try-every-surface`. `/dev-verify` does their work.

### Patch Changes

- [#68](https://github.com/l0st0/skills/pull/68) [`1d9b67f`](https://github.com/l0st0/skills/commit/1d9b67f47f17cb45459356a14d9c818062cf484f) Thanks [@l0st0](https://github.com/l0st0)! - dev-build, dev-verify, dev-setup: checks may use the test or staging services the project's local testing guide allows, never production. A commit that reaches no tested code may run no tests, and the walk checks the hosts its pages called with the guide's own check, where it has one.

- [#69](https://github.com/l0st0/skills/pull/69) [`f8b25d7`](https://github.com/l0st0/skills/commit/f8b25d733ddc9a9b08c65f37ff6395f723c46da3) Thanks [@l0st0](https://github.com/l0st0)! - dev-ship: `whole-suite.sh` takes its lock with `flock` where there is no `lockf`, so it runs on Linux too.

## 1.2.0

### Minor Changes

- [#63](https://github.com/l0st0/skills/pull/63) [`4a227bb`](https://github.com/l0st0/skills/commit/4a227bbf2d54330f6e60b28769275ff58881857e) Thanks [@l0st0](https://github.com/l0st0)! - verify-change: it now ends by running the tests the change reaches and writes the result to its record as a `Tests:` line. It also lists every test the change removed or skipped, and each one needs a test that replaces it or a reason.

## 1.1.0

### Minor Changes

- [#61](https://github.com/l0st0/skills/pull/61) [`8abac03`](https://github.com/l0st0/skills/commit/8abac036bad408595cd43ba4a35a87b5f575045f) Thanks [@l0st0](https://github.com/l0st0)! - check-side-effects and verify-change: the repo's rules are read once per change into a rules digest cut to the diff, and every lens and the review's Standards axis read the digest instead of each rule document whole.

## 1.0.0

### Major Changes

- [#59](https://github.com/l0st0/skills/pull/59) [`e943b83`](https://github.com/l0st0/skills/commit/e943b83593617a6670b168d450dc716d41ff89db) Thanks [@l0st0](https://github.com/l0st0)! - First release of the reset line. Four skills:
  
  - verify-change: type it between implementing a change and landing it. It runs check-side-effects and try-every-surface, corrects the docs the change made stale, reviews the fixes those made, and records the outcome for a landing step.
  - try-every-surface: runs the app and checks what the change implemented where people meet it (broken screens, text that makes no sense, missing states, console errors), then fixes what is safe to fix and decides judgement calls itself.
  - check-side-effects: sweeps a change for what it makes possible that nobody intended, now with an Observability lens for failures nobody would see in production.
  - prune-tests: cuts the tests that cost CI time and catch nothing.
