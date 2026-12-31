---
"l0st0-skills": patch
---

The dev flow now fits projects where a merge doesn't go straight to production, or where someone else merges. A `docs/dev-flow.md` you already have keeps working.

- `/dev-setup` works in a fresh worktree, reads what GitHub really enforces, and corrects docs that contradict the flow. It writes two new lines: Ask first, and Release for projects that release separately. A new agent then walks one change through the skills to find what is still missing.
- `/dev-ship` stops when someone else merges and goes on once they have. It never deletes a protected or long-lived branch, and outside production it may do what the Live line allows.
- `/dev-build` also stops for what your project says to ask first.
- `open-pr` can open a release PR, and `/dev-queue` knows issues that wait for a release.
- `/dev-setup` and `/dev-retro` offer to send feedback about a skill here. You see the exact text first, and it leaves out your project's details.
- The `ready` label is gone: `/dev-spec` no longer sets it and `/dev-queue` no longer needs it.
