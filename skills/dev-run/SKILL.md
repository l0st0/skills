---
name: dev-run
description: Build and land every ready issue, one after another, on the user's one yes.
argument-hint: "[repos, what to put first or leave out]"
disable-model-invocation: true
---

# /dev-run

Take the `ready` issues to live while the user is away.

1. **List** the open `ready` issues of the project, or of each repo named, in the order to build them: what others wait for first, small faults in the same code together. Leave out one that is already done, waits for an open issue or whose PR is someone else's or being worked on in a live session. Any other PR is gone on with, and a merged one whose branch is still here goes first, to `/dev-ship`. Print the list and ask once. That yes covers these issues and nothing else.
2. **Work** through it, one piece at a time in a repo and two repos at once. Each piece gets a fresh session for `/dev-build` and another for `/dev-ship`, started as the Sessions line of the project's **Dev flow** section says, or without one, a subagent that follows that skill's `SKILL.md`. The issue and its PR are the only record, so a run that broke off goes on from them.
3. **A question never stops the run.** Answer it from the spec's Decisions when they settle it. Else write it on the issue with what it means for users and your recommendation, take `ready` off, leave the branch, and go on with the next piece that doesn't need it.
4. **When a landing broke something live**, stop that repo and tell the user at once if a migration changed data. Else build and land a clear fix once, or take `ready` off and go on; stop the repo and tell them too while people can't use the app.

Done when each piece is live, or its issue says what it waits for. Report what works now, then every open question in one numbered list, so that one reply settles them. Write each answer on its issue and put `ready` back.
