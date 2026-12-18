# l0st0-skills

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
