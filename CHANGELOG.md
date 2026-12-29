# l0st0-skills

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
