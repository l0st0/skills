# l0st0-skills

## 0.2.0

### Minor Changes

- [#81](https://github.com/l0st0/skills/pull/81) [`d196f27`](https://github.com/l0st0/skills/commit/d196f2736787d2b85ede9c21399a327c96ac0932) Thanks [@l0st0](https://github.com/l0st0)! - The dev flow's skills are now the same for every project, and you install them directly: `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `dev-queue`, `dev-retro` and `open-pr`. `/dev-setup` no longer copies them. It writes `docs/dev-flow.md` into your project, which they read, and points to it from your `AGENTS.md` or `CLAUDE.md`.
  
  `dev-verify` uses two fresh agents side by side, one that reads the change and one that uses the app.
  
  `/dev-retro` replaces `retro-dev-flow`: it puts each mistake it finds in finished runs where it belongs, and changes a skill's text last.
  
  Removed: `retro-dev-flow`, and the `commit` and `merge` templates. Skills an earlier `/dev-setup` copied into your project keep working. To move over, delete those copies, install the skills, and run `/dev-setup` again.

## 0.1.0

### Minor Changes

- [#78](https://github.com/l0st0/skills/pull/78) [`70c3b6b`](https://github.com/l0st0/skills/commit/70c3b6b6ff615828ce5d3284b1ab0a9d0bb1a945) Thanks [@l0st0](https://github.com/l0st0)! - dev-queue is new in the baseline: it reads every open issue and lists what to build, what to decide, what only you can do, and what to close. Small faults are combined, and dev-build takes several issues at once.

- [#78](https://github.com/l0st0/skills/pull/78) [`70c3b6b`](https://github.com/l0st0/skills/commit/70c3b6b6ff615828ce5d3284b1ab0a9d0bb1a945) Thanks [@l0st0](https://github.com/l0st0)! - dev-verify: it decides by one rule whether each fault it finds is fixed, filed as an issue or dropped, and dev-build and dev-ship follow it. You are asked only about what blocks the change, can't be undone, or touches permissions, secrets or stored data.

- [#78](https://github.com/l0st0/skills/pull/78) [`70c3b6b`](https://github.com/l0st0/skills/commit/70c3b6b6ff615828ce5d3284b1ab0a9d0bb1a945) Thanks [@l0st0](https://github.com/l0st0)! - retro-dev-flow: it also looks at what you picked each time a skill asked you something. A question whose recommendation you mostly overrule, or always take, is one the skill can decide by itself.

- [#78](https://github.com/l0st0/skills/pull/78) [`70c3b6b`](https://github.com/l0st0/skills/commit/70c3b6b6ff615828ce5d3284b1ab0a9d0bb1a945) Thanks [@l0st0](https://github.com/l0st0)! - tips: a new one for skills with their own scripts, whose `allowed-tools` rule lets other shell commands run when a wildcard stands before the script's name.

## 0.0.2

### Patch Changes

- [#75](https://github.com/l0st0/skills/pull/75) [`f4e7c19`](https://github.com/l0st0/skills/commit/f4e7c19f3c5810c13f9845dd695d39a8a3e5cde4) Thanks [@l0st0](https://github.com/l0st0)! - retro-dev-flow: it now also proofreads your skills against the project: files and commands that are gone, words that can be read two ways, rules that clash.
  
  dev-verify: the reviewer starts first and reads while the checks run. A small fault, a side problem and a blocker are defined, so a rare fault that loses or exposes data is no longer set aside.
  
  dev-spec: it asks first, on its own, what the change covers, and its Decide step is short bullets.
  
  dev-ship: the Gate is split into tree, review comments and record.
  
  merge: waiting for the checks is a step of its own, which dev-verify and dev-ship both follow.

## 0.0.1

A fresh start: a baseline to begin from, and a retro that improves the dev flow you have. Versions 1.0.0 to 3.0.0 came before it, and their notes are on the [releases page](https://github.com/l0st0/skills/releases).

- **`/retro-dev-flow`** is new. It reads the dev flow skills your project already has, from here or your own, looks back over recent sessions, PRs and CI runs, and proposes at most five edits. Your steps, names and rules stay, and nothing changes without your yes.
- **Tips** are new: what goes wrong only in some projects. `/dev-setup` and `/retro-dev-flow` use the ones that match yours.
- **The baseline** learned from more real work, such as waiting for the new version after a deploy, telling a lost connection from a red check, opening every popup, and checking production's settings before a merge.
- **Removed:** `/dev-setup update` and `/dev-improve`. `/retro-dev-flow` does both.

Coming from 3.0.0, install `retro-dev-flow` and run it: your copies stay as they are, and it offers what they would gain. Delete your copy of `dev-improve`.
