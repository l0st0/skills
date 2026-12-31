---
"l0st0-skills": patch
---

The flow now looks at its own speed, without dropping a check.

- `/dev-retro` times each run (build, verify, ship) and looks into the longest waits. It also checks that what earlier retros put in place still stands and works.
- `dev-verify` can use more than one agent to try the app, and waits for all of them.
- A new tip for projects where scripts drive the app: wait for what the page shows, not for a time, and run a loop once before you run it for every case.
