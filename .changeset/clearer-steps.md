---
"l0st0-skills": patch
---

The skills are easier to follow, and a check finds more before it asks you.

- `/dev-build` looks at each screen it changed at the narrowest and the widest size, with filters on, panels open and long texts. It settles a fault it meets by the same rules as `dev-verify`, and builds and checks what your answers change.
- `dev-verify` searches the spec before it asks you. It fixes the same fault in similar places, and repeats the steps of each finding it fixed in the app before its second round. A fault your change brought that needs a design is now a question to you.
- `/dev-retro` looks for the cause of a slow run in your project first: its commands, CI, docs and machine. It proposes a change to these skills only when that prevents harm, or hours lost in more than one run.
- Long steps in `/dev-spec`, `/dev-ship`, `/dev-setup` and `/dev-retro` are now short lists.
