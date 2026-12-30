---
name: dev-run
description: Build and land every ready issue, one after another, on the user's one yes.
argument-hint: "[repos, what to put first or leave out]"
disable-model-invocation: true
---

# /dev-run

Take the `ready` issues to live while the user is away. A `ready` issue has nothing left in it that only the user can answer.

1. **List** the open `ready` issues of the project, or of each repo named, in the order to build them: what others wait for first, small faults in the same code together. Leave out one that is already done, waits for an open issue or stands in an open PR. Print the list and ask once. That yes covers these issues and nothing else.
2. **Work** through it, one piece at a time in a repo and two repos at once. Each piece gets a fresh session for `/dev-build` and another for `/dev-ship`, started as the Sessions line of the project's **Dev flow** section says, or without one, a subagent that follows that skill's `SKILL.md`. The issue and its PR are the only record, so a run that broke off goes on from them.
3. **A question never stops the run.** Answer it from the spec's Decisions when they settle it. Else write it on the issue with what it means for users and your recommendation, take `ready` off, leave the branch, and go on with the next piece that doesn't need it.
4. **When a landing breaks the live app**, revert it through a PR, unless the fix is small and clear and nobody is blocked meanwhile. Where a migration already changed data, stop that repo and tell the user at once instead.

Done when each piece is live, or its issue says what it waits for. Report what works now, then every open question in one numbered list, so that one reply settles them.
