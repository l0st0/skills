---
name: dev-ship
description: Take a verified branch to merged and deployed, or to a PR ready for a person to merge, then check the live app.
argument-hint: "[PR or issue, defaults to the current branch]"
disable-model-invocation: true
---

# /dev-ship

Land the current branch. The run goes on alone and stops only where a step says so. When its PR is already merged, start at Deploy.

1. **Gate.** Each of these holds, or the run stops and names the next command.
   - **Tree**: clean.
   - **Review comments**: answer each open one on the PR. One that asks for a change stops the run: `/dev-build` makes it and has it verified.
   - **Record**: the PR's Verified section names HEAD, or a commit that only clean merges of the base came after, with no Open line that waits for the user: a blocker, or one ending `(ask)` or `(hold)`, that they haven't accepted. When it falls short, `/dev-verify` comes next. A docs-only change needs no record.
2. **Level.** When `origin/{{base}}` moved on, merge it in and push. A conflict you resolve goes through `/dev-verify` again. Wait for the checks as [merge](../merge/SKILL.md)'s Wait step says. Rerun a failure the change can't explain once; a second red stops the run.
3. **Setup.** See that each step under the spec's Before landing is done, and that production has each secret, setting and service the change needs, looking at names and never at a secret's value. What is missing goes to the user, and the merge waits for it.
4. **Merge.** {{who merges: keep one of these two, and fit the description above to it}}
   - **A person**: mark the PR ready with `gh pr ready`, report what they should know before merging, what can't be undone first, and end here. `/dev-ship` again after the merge goes on from Deploy.
   - **This run**: ask first about anything under Can't be undone. Then use the [merge](../merge/SKILL.md) skill.
5. **Deploy.** {{deploy: what brings a merge to production, how to watch it, and the live URL; or "Nothing deploys", and cut Check live}}. Before you wait in a loop of your own, run its command once, read what it prints, and give the loop a time limit. A failed deploy stops the run: show its log.
6. **Check live**, reading only. Right after a deploy, the old version can still answer: start once the new one is served, and look twice before you call something failed. The site answers, and what only the live app can show holds: the spec's Done when lines and the PR's Not checked that nothing has proven yet. One that fails reopens its issue with the evidence, and the next step is `/dev-build #<n>`.
7. **Tidy.** File or drop, as [dev-verify](../dev-verify/SKILL.md) says, each fault this run noticed and each Open line without a place: nothing is fixed after the merge, and nothing is asked. Close the issues the PR finished that are still open, and do the Return step of [merge](../merge/SKILL.md) if it hasn't been done.

Done when each step passed or you said what stopped it. Report first whether it is live, then what the user has to do, then what is left. Where the user had to correct the run, mention `/retro-dev-flow`.
