---
name: dev-ship
description: Land a verified branch, watch its deploy and check it live.
argument-hint: "[PR or issue, defaults to the current branch]"
disable-model-invocation: true
---

# /dev-ship

The project's `docs/dev-flow.md` says how to merge, deploy and look at the live app here; without one, the agent instructions, the manifest and CI do. Typing this is the user's yes to every step, so go on alone. **Live** is what a merge to the base deploys to. A release beyond that happens only when the user asks, by the Release line in place of these steps. **Stop and ask** only for:

- a **one-way door** the user hasn't approved, in the spec's Decisions or since;
- an open blocker, or an Open line ending `(ask)`;
- what `docs/dev-flow.md` says to ask first;
- a step only a person can do (a secret, a payment, a console), for which the `wizard` skill, where installed, writes a script.

1. **Gate.** A PR that is already merged goes on at step 5. For any other:
   - Move the session to the checkout that holds the PR's branch, or to a worktree made for it (`EnterWorktree` with its `path`, after `ExitWorktree` with `keep` when it sits in another).
   - Commit a dirty tree through `open-pr`.
   - Call the Skill tool with `dev-verify`, unless the PR's Verified section names HEAD, or a commit that only clean merges of the base came after.
   - On a PR someone else opened, ask whether that section is from the user's own run.
2. **Level** with the base. After a conflict you resolved, call `dev-verify` again.
3. **Prepare.** See that each step under Before landing is done, and that the live app has each secret and setting the change needs, by name and never by value.
4. **Merge** the project's way, once Suite passed on HEAD. Rerun a failure the change can't explain once. When the Merge line names someone other than the user, mark the PR ready, report what they should know and stop: `/dev-ship` goes on at step 5 once it is merged.
5. **Watch the deploy** to its end.
6. **Check live**, only reading in production, and elsewhere as the Live line allows: the app answers, no new kind of error came with the deploy, and what only the live app can show holds. The old version can answer for a minute, so look twice before calling it a failure. A real one reopens the issue with the evidence. When it keeps people from using the app, revert it through a PR first, keeping each migration that ran with its snapshot and schema. Where a migration already changed data, tell the user at once instead.
7. **Tidy.** Close what the PR finished, unless the Release line says later. Delete its worktree and its branch, keeping a branch that is protected or long-lived, and return to an up-to-date base. File what the landing itself showed.

Done when the live app runs the change, and each Done when line only it can show has held, failed or is named as not seen. Report that first, then what the user has to do. A run that stopped says why and names the next command.
