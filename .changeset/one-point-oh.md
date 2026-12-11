---
"l0st0-skills": major
---

First release of the reset line. Four skills:

- verify-change: type it between implementing a change and landing it. It runs check-side-effects and try-every-surface, corrects the docs the change made stale, reviews the fixes those made, and records the outcome for a landing step.
- try-every-surface: runs the app and checks what the change implemented where people meet it (broken screens, text that makes no sense, missing states, console errors), then fixes what is safe to fix and decides judgement calls itself.
- check-side-effects: sweeps a change for what it makes possible that nobody intended, now with an Observability lens for failures nobody would see in production.
- prune-tests: cuts the tests that cost CI time and catch nothing.
