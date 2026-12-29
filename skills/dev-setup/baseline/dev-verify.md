---
name: dev-verify
description: Prove a finished branch does what its spec says, with the checks its diff calls for and one fresh review, and record the result on its PR.
argument-hint: "[spec or issue, defaults to the ones the commits name]"
disable-model-invocation: true
---

# /dev-verify

Prove the change does what its spec says. Fix what is clear-cut as you go. Leave open what needs the user: a fix that changes how something is meant to work, touches auth, permissions or secrets, or can't be undone by a revert. A side problem, one few people would meet, gets one try at a fix, then goes under Open.

1. **Start** from a clean tree. The diff is `git diff origin/{{base}}...HEAD`. Read the spec the commits name, with its comments. When the PR's Verified section names an earlier commit of this branch, check only what changed since, a merge of the base by the conflicts it resolved.
2. **Run it**, never against production: {{run: the commands that start the app, seed it and sign in, the address, and the tool that drives a browser}}.
   - **A screen**: reach it as its user does, with real-looking data. Look at pictures of it at 320 px, phone and desktop width, open each menu, dialog and picker, and go through it once with the keyboard and the Back button. The change does its job, nothing overflows or reads wrong, its empty, error and long states hold, and the console is quiet.
   - **An endpoint, command or job**: the spec's real case, then empty, invalid and failing input.
   - **Logic**: the spec's examples, beside its tests.

   An empty result is a pass only once you know the check looked at the right thing: a page that loaded, the right project, a case that ran.
3. **Review.** Unless only copy or styling changed, give one fresh subagent the diff, the spec and {{standards}}, and ask it to change nothing and report, worst first, with `file:line`:
   - what the spec asks for that isn't there, and what is there that it didn't ask for;
   - inputs, states or existing callers that now break;
   - for auth, personal data or outside input, how it could be abused; for a migration, an API or stored data, what breaks while old and new run side by side; for queries and lists, what happens at full size;
   - tests removed, weakened or passing with their subject broken, checks silenced, and failures nobody would see.

   Where you can't start one, read the diff afresh yourself, and say so under Not checked. Check each finding against the code before you act on it. When a fix changes behaviour, recheck what it reaches and have a fresh subagent review the fixes, two such rounds at most: what no fresh reviewer read goes under Not checked.
4. **Test.** `{{check}}` passes and everything is pushed. Then {{whole suite: "CI runs it: wait with `gh pr checks --watch`, again while it finds none yet", or "run `<command>` here"}}. Fix what is red. A failure the base has too is noted, not hidden.
5. **Record**, in the PR body's `## Verified` section, opening a draft with [open-pr](../open-pr/SKILL.md) when there is none:

   ```markdown
   ## Verified
   At `<sha>`: <what was run and seen, and the test result>
   - **Fixed:** <what was wrong>
   - **Decision:** <the question, the pick, the other option>
   - **Open:** <what goes wrong and for whom; "blocker" first when it blocks>
   - **Can't be undone:** <what a revert wouldn't bring back once deployed, such as a data migration or a sent message>
   - **Not checked:** <what, and why>
   ```

Done when that section names HEAD and every surface the diff reaches was checked or stands under Not checked. Report it. As a subagent, return your questions instead of asking them.
