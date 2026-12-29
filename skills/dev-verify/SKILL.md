---
name: dev-verify
description: "Verify a finished branch before /dev-ship with the checks its diff calls for: screens in the running app, logic by its tests, risky code by a checklist, one fresh review unless only copy or styling changed, and the record /dev-ship needs."
argument-hint: "[spec or issue, defaults to the ones the commits name]"
disable-model-invocation: true
model: sonnet
effort: high
---

# /dev-verify

**Verification**: prove the change does what its spec says. The steps name what must be proven and recorded; how you check it is yours to decide. The project's own commands, standards and rules are its **setup**, the `## Dev flow` section of its agent instructions: in your context, or in the `AGENTS.md` or `CLAUDE.md` at its root. One headed for another `<owner>/<repo>` is not this project's. With none, follow [dev-setup](../dev-setup/SKILL.md) first, or, where you can't ask the user, record an open blocker that names `/dev-setup`. Step 4's reviewer and the walk's critic are always fresh subagents, whose worth is that they haven't seen the work.

From step 2 to the record, decide as you go, without stopping to ask. Fix what is clear-cut, a **small fault** the change didn't bring included, in a commit of its own: one whose fix is a few lines a revert undoes, and changes neither how something is meant to look or work nor auth, permissions or data. On a **judgement call** (two sound fixes, a wording to choose), take the pick you would recommend and note it as a decision, in the record at once (step 6), so a run that breaks off loses none. Leave **open** any fix a revert can't undo: real data, an outside service, secrets, auth or permissions. The change's own one-way doors are Door lines (step 6).

Keep it **quick**: a check is done once it shows its part of the spec holds. A **side problem**, one few people would meet or notice, gets one try: when that doesn't settle it, note it as Open and go on. Rebuild the app once per round of fixes, the walk's and the review's together, and read the old code rather than rebuild it to compare.

1. **Start.**
   - **A clean tree**, which `/dev-ship` needs: commit the uncommitted edits the spec or the diff explains, and ask the user now about any other file: commit it, or move it to a folder outside the repo.
   - **The base** is the merge-base with `origin/<branch>`, the branch [base-branch.sh](../commit/scripts/base-branch.sh) prints. When [docs-only.sh](../dev-ship/scripts/docs-only.sh) exits 0, say so and stop: `/dev-ship` needs no record for it.
   - **The spec** is the one in `$ARGUMENTS`, else the issues the commits name. Read it with `gh issue view <n> --json title,body,state,labels,comments,parent,subIssues`: the comments hold the picks made while building. An older spec (one with tickets as sub-issues or a `## Parts` checklist, only where the setup has Older specs on) is verified whole, against its own criteria and each ticket's, leaving out those labelled `ready-for-human` and those waiting for one.
   - **An earlier record** that names an ancestor of HEAD still stands: verify only what the commits since it changed, a merge of the base by the conflicts it resolved and the code both sides touch, give the reviewer that range, and carry over the lines that still hold, a Door line's answer only while the code it names is unchanged. One that names any other commit is another change's: start the file afresh.
2. **Pick the checks** from the diff:

   | The diff changes | Check |
   | --- | --- |
   | A screen, an endpoint, a command or a job | [walk.md](walk.md) |
   | Logic | Run the spec's real case once through the code or the app, beside its tests |
   | Auth, sessions, permissions, secrets, personal data, input from outside, uploads, outbound or LLM calls, dependencies | [security](checklists/security.md) |
   | A migration, a schema, an API, a queue or webhook payload, stored client state, a binding or env var | [compatibility](checklists/compatibility.md) |
   | Queries, lists that grow, caching, heavy client code | [performance](checklists/performance.md) |
   | An outside call, a background job, a new error path | [observability](checklists/observability.md) |

   The four checklists are the **risky list**. They go to the reviewer.
3. **Run the checks.** Nothing here runs against production, or a shared database or service the project's local testing guide doesn't allow: read where the env files point first, and note what that keeps you from checking. Start step 4's reviewer first, unless step 4 skips it, and run the checks that are yours while it reads, fixing as you go. Then correct each line in the repo's docs, ADRs and glossary that the change made wrong, and run [removed-tests.sh](scripts/removed-tests.sh) `<base>`: for each test it lists, or finds in a file it says to compare by hand, that the build's comment doesn't already account for, note as a decision which test covers its case now or which behaviour was meant to go, and restore the rest. When an issue it closes, or the report above it, is about a bug that reached users, the bug got past this flow: find the PR that brought it in with `git log -S` or `git blame`, and record which step should have caught it.
4. **Review.** A diff that changes only copy or styling, with no logic and nothing on the risky list, skips the reviewer: its walk is the check, and the record says so under Not checked. Copy sent to an LLM is logic. Give any other change's whole diff to one fresh subagent as [review.md](review.md) says. Once its report and your checks are both in, check each finding against the code, then fix it, decide it or leave it open. Reviewer or not, when a fix reaches a surface, the walk's own included, rebuild and recheck it there. Commit. Fixes that change behaviour or touch the risky list, step 3's included, get a fresh reviewer too, on their whole range, for two such rounds at most: after the second, check the last fixes yourself and record under Not checked that no fresh reviewer read them.
5. **CI.** Until here, run only the test files a fix reaches. First draft the record (step 6) without its HEAD and Tests lines, and run each check it can't name yet, since a fix found after the push costs another wait. Then run the setup's Check, commit what is left, push, and call the Skill tool with `open-pr --draft` when the branch has no PR. Then run [wait-ci.sh](../merge/scripts/wait-ci.sh) with the longest timeout, again on exit 5 or a timeout, twice at most (a job still queued then has no runner, an open blocker): it waits for CI on HEAD, and what CI runs needs no run here. It prints each workflow that passed, was skipped or didn't run: only the ones that passed count, and the Tests line names the one the setup's Whole suite line names. When it is red, read `gh run view <run> --log-failed`, rerun that test file here, fix, push and wait again; a failure the change can't explain gets one `gh run rerun <run> --failed`. One you can't fix is an open blocker. On exit 3, a repo without CI, and wherever that workflow didn't run or the whole suite isn't CI's, run the setup's Changed tests in their whole-branch form too, and check that the output counts tests when the diff reaches tested code. CI that skips drafts goes under Not checked, since `/dev-ship` waits for it. Done when each of those that applies passed on HEAD, or the failure is an open blocker.
6. **Record.** Write `$(git rev-parse --git-dir)/dev-verify.md` through Bash (the Write tool can't reach it from a worktree), which `/dev-ship` gates on and `open-pr` turns into the PR's Review section:

   ```text
   HEAD: <sha, written last, once the rest is complete>
   Tickets: <each ticket this run finished that no commit names, such as a closing walk>
   Base: <sha>
   Tests: <passed|failed>, <CI run's URL, or the command and how many ran>
   Checks: <each check run, and what it covered>
   Fixed: <what the fix closes, file:line>
   Decision: <the question, the pick, the other options>
   Open: <what goes wrong and for whom, file:line; "blocker" first when it blocks>
   Door: <each one-way door ([one-way-door.md](one-way-door.md)) in the diff: file:line, and what a revert can't undo>
   Escaped: <the bug that reached users, the PR that brought it in, the step that should have caught it and how>
   Closes: <each report, duplicate or other repo's issue the user said to close, once they did>
   Not checked: <what, and why>
   ```

   One line per item, and no line for a kind with none. The build's picks from the issue's comments that a user would notice are Decision lines too.

Done when every check the table picked ran or is under Not checked, and the record names the current HEAD.

## End

Place each Open and Door line and each thing you noticed outside the change that has no answer yet, or a `(hold)` from an earlier run:

- **Fix now**, without asking: a small fault, whoever brought it in, and any fault in what this branch built, unless its fix is the user's call. Fix them together and verify that range once, as step 1 says. What that round finds is placed the same way; after a second round, ask about what is left.
- **The user's call** is a blocker, each Door line, each fault the branch didn't bring whose fix isn't small, and any fix that is risky, changes how something is meant to look or work, costs money, or can't be undone by a revert. Ask those in one `AskUserQuestion` round, each with what happens to users if it stays and your recommended answer first: this change, its own issue, or nowhere; for a blocker, fix it now, ship as is, or hold; for a door, where the setup has `/dev-ship` merge, merge or hold, asked here so that it can run unattended. Where a person merges, a door goes in the PR for them, with no question. With none, ask nothing.
- **Others' issues**: closing a report above the spec or a duplicate of it, or opening an issue in another repo for its fault, unless an open one covers it, is asked in that round too, unless the setup's Others' issues line says unasked. Here an issue is opened only when the user picks it.
- **Nowhere** goes what is no fault, such as a matter of taste or what the user approved in a prototype or a spec, and a side problem its one try didn't settle.

Do what the user puts into this change and verify it the same way, open the issues, and end each remaining Open line with its answer: `(#<n>)`, `(left by the user)`, `(left)` for one you placed nowhere, `(ship as is)` or `(hold)`, add a Closes line for each issue they said to close, and end each Door line you asked about with the user's `(merge)` or `(hold)`. Ask again about a door these fixes added or changed.

Report the record's content, its decisions and the places you picked numbered together, so the user can say "change 2". Then name the next step: `/dev-ship`, or what a held blocker or door waits for.
