---
"l0st0-skills": patch
---

dev-ship: `whole-suite.sh` takes its lock with `flock` where there is no `lockf`, so it runs on Linux too.
