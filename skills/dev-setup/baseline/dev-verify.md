---
name: dev-verify
description: Prove a finished branch does what its spec says, with the checks its diff calls for and one fresh review, and record the result on its PR.
argument-hint: "[spec or issue, defaults to the ones the commits name]"
disable-model-invocation: true
---

# /dev-verify

Prove the change does what its spec says. Each fault you find on the way, whoever brought it in, gets one place, and you pick it without asking:

- **Fix** it: the default, where you can say what right looks like and prove it in this run. Between two sound fixes, take the one you would recommend and note it as a decision. A fault the change didn't bring gets a commit of its own, in the first round of fixes only, since each fix starts another round.
- **File** an issue for an older one this run can't finish well: a screen or feature nobody has designed, a fix that changes who may do what, secrets, stored data or a setting outside the repo, or work that wants a spec of its own. An older one found after the first round is filed too.
- **Drop** a **side problem** that a few lines don't fix: few of its users would ever meet it, or it hardly hurts them. One that can lose what someone typed or saved, let anyone see or do what they shouldn't, or cost money is never a side problem.
- **Leave open** a fix to the change itself that a revert can't undo, that changes who may do what, secrets or stored data, or where only the user can say what right looks like. The user answers it in step 7.

A **blocker** is what landing this change would do: lose or leak data, let someone do what they shouldn't, or break what people use today.

1. **Start** from a clean tree. The diff is `git diff origin/{{base}}...HEAD`. Read the spec the commits name, with its comments. When the PR's Verified section names an earlier commit of this branch, check only what changed since, a merge of the base by the conflicts it resolved. When it names HEAD, go straight to step 7.
2. **Start the reviewer.** Unless only copy or styling changed, give one fresh subagent the diff, the spec and {{standards}}, and go on with step 3 while it reads. Ask it to change nothing and report, worst first, with `file:line` and each blocker marked:
   - what the spec asks for that isn't there, and what is there that it didn't ask for;
   - inputs, states or existing callers that now break;
   - for auth, personal data or outside input, how it could be abused; for a migration, an API or stored data, what breaks while old and new run side by side; for queries and lists, what happens at full size;
   - tests removed, weakened or passing with their subject broken, checks silenced, and failures nobody would see.

   Where you can't start one, read the diff afresh yourself after step 3, and say so under Not checked.
3. **Run it**, never against production: {{run: the commands that start the app, seed it and sign in, the address, and the tool that drives a browser}}.
   - **A screen**: reach it as its user does, with real-looking data. Look at pictures of it at 320 px, phone and desktop width, open each menu, dialog and picker, and go through it once with the keyboard and the Back button. The change does its job, nothing overflows or reads wrong, its empty, error and long states hold, and the console is quiet.
   - **An endpoint, command or job**: the spec's real case, then empty, invalid and failing input.
   - **Logic**: the spec's examples, beside its tests.

   An empty result is a pass only once you know the check looked at the right thing: a page that loaded, the right project, a case that ran.
4. **Settle the findings.** Once the report and your own checks are in, check each finding against the code, then give it its place. When a fix changes behaviour, recheck what it reaches and have a fresh subagent review the fixes, two such rounds at most: what no fresh reviewer read goes under Not checked.
5. **Test.** `{{check}}` passes and everything is pushed. Then {{whole suite: "CI runs it: wait as [merge](../merge/SKILL.md)'s Wait step says", or "run `<command>` here"}}. Fix what is red. A failure the base has too is noted, not hidden.
6. **Record**, in the PR body's `## Verified` section, opening a draft with [open-pr](../open-pr/SKILL.md) when there is none:

   ```markdown
   ## Verified
   At `<sha>`: <what was run and seen, and the test result>
   - **Fixed:** <what was wrong>
   - **Decision:** <the question, the pick, the other option>
   - **Open:** <what goes wrong and for whom; "blocker" first for one; ending `(file)`, `(dropped)` or `(ask)` for one left open>
   - **Can't be undone:** <what a revert wouldn't bring back once deployed, such as a data migration or a sent message>
   - **Not checked:** <what, and why>
   ```

7. **File and ask.** As a subagent, stop here and return the record: whoever started you does this step.
   - Look whether an open issue or PR covers each `(file)` line already. File the small ones together in one issue, and a big one in its own, with what goes wrong and for whom, where, the fix you would make and what will show it is fixed, so `/dev-build #<n>` can start from it.
   - Ask in one round only about a blocker the user hasn't accepted and each `(ask)` or `(hold)` line, your recommendation first: fix it now, ship it as it is, or hold. A fix the user wants is verified the same way.
   - End each Open line with where it went: `(#<n>)`, `(dropped)`, `(accepted)` or `(hold)`.

Done when that section names HEAD, every surface the diff reaches was checked or stands under Not checked, and each Open line has its place. Report it, with what you filed and dropped numbered, so the user can say "change 2".
