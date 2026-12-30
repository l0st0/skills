---
name: dev-ship
description: Land a verified branch, watch its deploy and check it live.
argument-hint: "[PR or issue, defaults to the current branch]"
disable-model-invocation: true
---

# /dev-ship

Typing this is the user's yes to every step, so go on alone. **Stop and ask** only for:

- a **one-way door** the user hasn't approved, in the spec's Decisions or since;
- an open blocker, or an Open line ending `(ask)`;
- a step only a person can do (a secret, a payment, a console), for which the `wizard` skill, where installed, writes a script.

1. **Gate.** Move the session to the checkout that holds the PR's branch, or to a worktree made for it (`EnterWorktree` with its `path`, after `ExitWorktree` with `keep` when it sits in another). Its tree is clean and the PR's Verified section names HEAD, or a commit that only clean merges of the base came after. Else the next command is `/dev-verify`. On a PR someone else opened, ask whether that section is from the user's own run.
2. **Level** with the base. A conflict you resolve is verified again.
3. **Prepare.** Do what stands under Before landing, and see that production has each secret and setting the change needs, by name and never by value.
4. **Merge** as the project's **Dev flow** section says, once Suite passed on HEAD. Rerun a failure the change can't explain once.
5. **Watch the deploy** to its end.
6. **Check live**, reading only: the app answers, and what only the live app can show holds. The old version can answer for a minute, so look twice before calling it a failure. A real one reopens the issue with the evidence.
7. **Tidy.** Close what the PR finished, delete its branches and worktree, and return to an up-to-date base. File what the landing itself showed.

Done when the live app runs the change, and each Done when line only it can show has held, failed or is named as not seen. Report that first, then what the user has to do. A run that stopped says why and names the next command.
