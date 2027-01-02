---
name: dev-verify
description: Verify a finished branch with a fresh reader and a run of the app, recorded on its PR. Use when a built branch is about to land.
argument-hint: "[PR or branch, defaults to the current one]"
---

# /dev-verify

Work in the checkout that holds the branch, at its head. Suite, Run, Standards and Models are lines of the project's `docs/dev-flow.md`, or come from its agent instructions, manifest and CI. With no PR yet, call the Skill tool with `open-pr` for a draft.

## 1. Check

Fresh subagents, a reader and at least one runner, check the change side by side and change nothing. Without a Models line, they run on the strongest model you can start.

- **The reader** gets the diff against the base, the spec, the project's Standards, the PR's picks and this list as written. It reports, worst first, with `file:line`, who is hurt, and whether the change brought it or it is older:
  - what the spec asks for that is missing, or that nobody asked for;
  - inputs, states and callers that now break, each changed value followed through what the user can do next (retry, save, reload, go back);
  - failures nobody would see;
  - standards broken;
  - tests removed, weakened or passing with their subject broken;
  - checks silenced, limits lowered, stubs left behind;
  - where the diff touches them, how auth or outside input can be abused, what a migration or API change breaks while old and new run together, and what happens at full size.
- **The runner** uses the change the way its users do, as the project's Run line says and never against production: each screen it reaches, with real-looking data, at phone and desktop width, its menus open, by keyboard, in its empty, error and long states; each endpoint or command with good, empty and invalid input. It returns pictures or output. Skip it when nothing runs differently.

When only docs changed, the reader checks only the changed lines: each against the code, and against the text it replaces for a rule that was lost.

Until the last report, the app under the runner and the commit stay as they are. Settle the reader's findings as soon as they are in. Where the app runs a finished build, write their fixes meanwhile, uncommitted. Where it serves the source, an edit would reach the runner, so the fixes wait.

## 2. Settle

Take each finding to the code, and settle it by the first that fits. An older fault is settled here too: it gets an issue instead only when it is so big that its fix needs a spec of its own, and an Open line, never a blocker, names the issue and says why.

- **Ask** when the fix is a one-way door, needs a design, or changes who may do what, data already stored or how the product is meant to work, and a search of the spec's Decisions, Edge cases and Done when finds no answer ("as today" is one). Put the question to the user right away, in a message with your recommendation, and go on. The finding's Open line ends `(ask)` until they answer, then says what they decided.
- **Fix** it, and its siblings (the same fault in places like it), when you can say what right looks like and prove it. An older fault goes in a commit of its own.
- **Drop** what the code or the spec refutes, or what few would meet and hardly hurts, with a line in the record saying why. Losing data, leaking it or costing money is never that.

## 3. Prove HEAD

The second round waits for the user's answers, so that one round proves it all. While an `(ask)` line, a blocker or a one-way door the spec doesn't approve has none, push the fixes, write each Open, Dropped and One-way door line in the PR body with the commit this round checked, so that a fresh session goes on from there, ask again in one message, and end the turn. Write each answer on its line, and build it with the other fixes. Only when you were told that the user is away, go on without them.

When the fixes change what runs, first repeat the steps of every finding you fixed, the reader's too, in the app with the fixes in it. Once each holds, run one second round: a fresh reader on the fixes, and a runner on what they reach. What you fix after that goes under Not checked, as seen only by you.

Then push, and wait until Suite passes on HEAD.

## 4. Record

Write it in the PR body, in place of an older record, keeping the user's answers, and each Open or Dropped line that still holds, the build's too:

```markdown
## Verified
At `<sha>`: <what was run and seen, and the test result; or "docs only">
- **Fixed / Pick / Open / Dropped:** <one line each; "blocker" first for what would lose data, leak it or break what people use>
- **One-way door:** <what a revert wouldn't bring back once live>
- **Not checked:** <what, and why>
```

Done when the record names HEAD, and every surface the diff reaches was checked or stands under Not checked.
