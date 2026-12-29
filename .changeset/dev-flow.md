---
"l0st0-skills": major
---

The dev flow replaces the verify skills. `/dev-spec` settles a change as one GitHub issue, `/dev-build` builds and verifies it in one run, and `/dev-ship` takes it to a PR that is ready to merge, then checks the deploy after you merged. `commit`, `open-pr` and `merge` are the steps they share. Type `/dev-setup` once per project: it writes the commands and rules the others read, and who merges, which is you unless you say otherwise.

Removed: `verify-change`, `check-side-effects` and `try-every-surface`. `/dev-verify` does their work.
