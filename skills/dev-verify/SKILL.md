---
name: dev-verify
description: Verify a finished branch with a fresh reader and a run of the app, recorded on its PR. Use when a built branch is about to land.
argument-hint: "[PR or branch, defaults to the current one]"
---

# /dev-verify

Two fresh subagents check the change, side by side, and change nothing. Suite, Run, Standards and Models are lines of the **Dev flow** section in the project's agent instructions; without a Models line, both run on the strongest model you can start. With no PR yet, call the Skill tool with `open-pr` for a draft.

- **The reader** gets the diff against the base, the spec, the project's Standards and the PR's picks. It reports, worst first, with `file:line` and who is hurt: what the spec asks for that is missing, or that nobody asked for; inputs, states and callers that now break, each changed value followed through what the user can do next (retry, save, reload, go back); standards broken; tests removed, weakened or passing with their subject broken; and, where the diff touches them, how auth or outside input can be abused, what a migration or API change breaks while old and new run together, and what happens at full size.
- **The runner** uses the change the way its users do, as the project's Run line says and never against production: each screen it reaches, with real-looking data, at phone and desktop width, its menus open, by keyboard, in its empty, error and long states; each endpoint or command with good, empty and invalid input. It returns pictures or output. Skip it when nothing runs differently, and both when only docs changed.

**Settle each finding** against the code:

- **Fix** it when you can say what right looks like and prove it. That includes an older fault, in a commit of its own.
- **Ask** when the fix is a one-way door, or touches auth, permissions, secrets or stored data. Its Open line ends `(ask)` until the user answers.
- **File** an issue for an older fault that needs a design or a spec.
- **Drop** what few would meet and hardly hurts. Losing data, leaking it or costing money is never that.

When the fixes change behaviour, a fresh reader checks them once and the runner what they reach. Then push and wait until Suite passes on HEAD.

**Record** it in the PR body, in place of an older record:

```markdown
## Verified
At `<sha>`: <what was run and seen, and the test result; or "docs only">
- **Fixed / Pick / Open:** <one line each; "blocker" first for what would lose data, leak it or break what people use>
- **One-way door:** <what a revert wouldn't bring back once live>
- **Not checked:** <what, and why>
```

Done when the record names HEAD, and every surface the diff reaches was checked or stands under Not checked.
