---
name: retro-dev-flow
description: Improve the dev flow skills a project already has from what went wrong in recent work, a shared baseline and tips, a few picked edits at a time.
argument-hint: "[what to improve, or how far back; defaults to since the last retro]"
disable-model-invocation: true
---

# /retro-dev-flow

The skills belong to the people who use them, and so does the flow: its steps, names, tools and order stay. Propose the few edits that flow would gain from, and make the picked ones. For skills that are already good, "nothing to improve" is the right answer.

1. **Read** the skills that take a change from idea to live here, whatever they are called: planning, building, verifying, committing, PRs, merging, landing. Look in the project's skills folders and in `~/.claude/skills/`, follow links to the real files, and read what the skills point to. Map each to the steps it does. Three more things hold for this run:
   - the project's own rules on when a skill may change, such as how often a mistake must come back first;
   - what another retro here already covers, which stays with that one;
   - the notes of the last run, `dev-flow-retro.md` next to the folder the skills really live in. Copies from version 3.0.0 name theirs as `baseline` in their frontmatter instead.

   With no such skills, stop and name `/dev-setup`.
2. **Look back** since the last run, or two weeks, or as `$ARGUMENTS` says:
   - what the user corrected, repeated or undid in this project's sessions, its worktrees' included (`~/.claude/projects/<the project's path with dashes>*/*.jsonl`; search for the user's messages rather than reading whole files);
   - merged PRs: review comments, what verifying found, fixes pushed after a review, and later PRs that fixed or reverted them;
   - failed CI runs and deploys.

   Group them by the mistake underneath, and keep one that came up twice, or once at real cost, such as a bug that reached users. Note too each rule that never helped or that the user keeps overriding.
3. **Compare** the skills with the [baseline](../dev-setup/baseline/) and the [tips](../dev-setup/tips.md), by meaning and not by text. When the notes name the version in [VERSION](../dev-setup/baseline/VERSION), only what they left for later is open. When they name another, read what changed since: `gh api repos/l0st0/skills/compare/v<theirs>...v<this one>`. Without those files, go on with step 2's findings alone, and say that `npx skills add l0st0/skills -g -s dev-setup` brings them.

   For each rule there (a `{{blank}}` stands for the project's own value), find what the skills here do in that situation:

   | They | Then |
   | --- | --- |
   | already do it, in whatever words | nothing |
   | do it better, or more specifically | nothing |
   | do it another way on purpose | nothing, or one question when you can't tell |
   | lack it, and this flow would gain from it | a candidate |

   A tip is a candidate only when its Applies when holds, checked in the project.
4. **Test** each candidate against all the skills read in step 1. Drop one that repeats, weakens or contradicts a rule they have, or that needs a tool or step this flow doesn't use. Where a check, a test or a safer default would do the job, propose that in place of a sentence.
5. **Propose** at most five, and fewer when fewer are worth it, in this order: what happened here and the baseline or a tip answers, what only happened here, then what only the baseline or a tip suggests, marked "hasn't happened here yet": two of those at most, the ones whose absence would cost this project most. Removals count. Give each its evidence ("corrected in 3 sessions", "CI failed on this twice"), the file, and the exact text before and after, in that skill's own words. The evidence and the text hold the lesson, never a quote from a session. Ask which to make. With none, say what you compared and end here, with no file changed.
6. **Edit** what was picked, and leave every other sentence as it is, since a rule shortened in passing is a rule lost. Then write the notes:

   ```markdown
   # Dev flow retro
   - **Last run:** <date>
   - **Compared with:** l0st0/skills <version>
   - **Turned down:** <each, in a few words>
   - **Left for later:** <candidates beyond the five>
   ```

   Where the skills live in a repo, commit both the way this project commits.

Done when the diff holds the picked edits and the notes, and nothing else.
