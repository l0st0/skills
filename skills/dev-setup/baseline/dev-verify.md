---
name: dev-verify
description: Prove a finished branch does what its spec says, with the checks its diff calls for and one fresh review, and record the result on its PR.
argument-hint: "[spec or issue, defaults to the ones the commits name]"
disable-model-invocation: true
---

# /dev-verify

Prove the change does what its spec says. What you find on the way, you:

- **fix** when it is clear-cut, a **small fault** the change didn't bring included: one whose fix is a few lines a revert undoes, and changes neither how something is meant to look or work, nor auth, permissions, secrets or stored data;
- **decide** when there are two sound fixes: take the one you would recommend, and note it;
- **leave open** when it needs the user: the fix changes how something is meant to work, touches auth, permissions, secrets or stored data, can't be undone by a revert, or is more than a small one for a fault the change didn't bring.

A **side problem**, one few people would ever meet and that neither loses data nor lets anyone see or do what they shouldn't, gets one try at a fix, then goes under Open. A **blocker** is what landing this change would do: lose or leak data, let someone do what they shouldn't, or break what people use today.

1. **Start** from a clean tree. The diff is `git diff origin/{{base}}...HEAD`. Read the spec the commits name, with its comments. When the PR's Verified section names an earlier commit of this branch, check only what changed since, a merge of the base by the conflicts it resolved.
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
4. **Settle the findings.** Once the report and your own checks are in, check each finding against the code, then fix it, decide it or leave it open. When a fix changes behaviour, recheck what it reaches and have a fresh subagent review the fixes, two such rounds at most: what no fresh reviewer read goes under Not checked.
5. **Test.** `{{check}}` passes and everything is pushed. Then {{whole suite: "CI runs it: wait as [merge](../merge/SKILL.md)'s Wait step says", or "run `<command>` here"}}. Fix what is red. A failure the base has too is noted, not hidden.
6. **Record**, in the PR body's `## Verified` section, opening a draft with [open-pr](../open-pr/SKILL.md) when there is none:

   ```markdown
   ## Verified
   At `<sha>`: <what was run and seen, and the test result>
   - **Fixed:** <what was wrong>
   - **Decision:** <the question, the pick, the other option>
   - **Open:** <what goes wrong and for whom; "blocker" first for one>
   - **Can't be undone:** <what a revert wouldn't bring back once deployed, such as a data migration or a sent message>
   - **Not checked:** <what, and why>
   ```

Done when that section names HEAD and every surface the diff reaches was checked or stands under Not checked. Report it. As a subagent, return your questions instead of asking them.
