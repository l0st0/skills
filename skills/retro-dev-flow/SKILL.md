---
name: retro-dev-flow
description: Improve the dev flow skills a project already has, from what is wrong in them, what went wrong lately and a shared baseline, a few picked edits at a time.
argument-hint: "[what to improve, or how far back; defaults to since the last retro]"
disable-model-invocation: true
---

# /retro-dev-flow

The skills belong to the people who use them, and so does the flow: its steps, names, tools and order stay. Find the few edits that flow would gain from, and make the ones the user picks. For skills that are already good, "nothing to improve" is the right answer. When `$ARGUMENTS` names something to improve, every step looks for that alone.

1. **Read** the skills that take a change from idea to live here, whatever they are called: planning, building, verifying, committing, PRs, merging, landing, sorting issues. Look in the project's skills folders and in `~/.claude/skills/`, follow links to the real files, and read what the skills point to. Find too:
   - the project's own rules on when a skill may change, such as how often a mistake must come back first: they hold here;
   - any other retro it has, whose subject stays with that one;
   - the **notes** of the last run, `dev-flow-retro.md` next to the folder the skills really live in. Copies from version 3.0.0 have `baseline` in their frontmatter instead.

   Done when each step from idea to live is mapped to the skill that does it, or to none. With no such skills at all, stop and name `/dev-setup`.
2. **Proofread** them against the project as it is today. A **fault** is a line that would send an agent wrong:
   - it names a file, command, script, skill or setting that isn't there, or that the agent can't use, such as a skill only the user can start;
   - a word in it can be read two ways, such as "you" for the agent here and the user there, or the run hangs on a term nothing defines;
   - it clashes with another rule, or comes in an order that can't work.

   Look each name up, and read what a command does rather than run it. A line you would only have put differently is no fault. Done when each name the skills use was looked up.
3. **Look back** since the last run, or two weeks, or as far as `$ARGUMENTS` says.
   - Sessions of this project and its worktrees, for what the user corrected, repeated or undid, and what they picked each time a skill asked: `~/.claude/projects/<the project's path with dashes>*/*.jsonl`. Search for the user's messages, since whole files are too long to read.
   - Merged PRs: review comments, what verifying found, fixes pushed after a review, and later PRs that fixed or reverted them.
   - Failed CI runs and deploys.

   Group what you find by the mistake underneath. A **finding** is a mistake that came up twice, or once at real cost, such as a bug that reached users, or a rule that never helped or that the user keeps overriding. So is a question whose recommended answer they mostly overrule, or always take: the skill can decide it their way and say so in its report. One that asks leave for something hard to undo, public or paid stays a question, however often the answer is yes. Done when each source was searched, or is named as out of reach.
4. **Compare** the skills with the [baseline](../dev-setup/baseline/) and the [tips](../dev-setup/tips.md). How much of them depends on the version in the notes:
   - none: all of it;
   - the one in [VERSION](../dev-setup/baseline/VERSION): only what the notes left for later;
   - another: that, and what changed since, from `gh api repos/l0st0/skills/compare/v<theirs>...v<this one>`.

   Ask of each rule there what the skills here do in that situation. A `{{blank}}` stands for the project's own value, and a tip counts only when its Applies when holds, checked in the project.

   | They | Then |
   | --- | --- |
   | do it, in whatever words, or do it better | nothing |
   | do it another way on purpose | nothing, or one question when you can't tell |
   | lack it, and this flow would gain from it | a candidate |

   Done when each rule and tip has its row. When the files are missing, go on with the faults and findings alone, and say that `npx skills add l0st0/skills -g -s dev-setup` brings them.
5. **Test** each fault, finding and candidate against all the skills from step 1. Keep one whose edit adds or corrects something, fits the tools and steps they use, and agrees with their other rules. One the notes list as turned down is kept only when it went wrong again since. Where a check, a test or a safer default would do the job, that is the edit.
6. **Propose** what is left, at most five and fewer when fewer are worth it, in this order:
   1. what happened here, and the baseline or a tip answers;
   2. what only happened here;
   3. each fault, the ones a run is likeliest to meet first; those with one cause are one edit;
   4. what only the baseline or a tip suggests, marked "hasn't happened here yet": two at most, the ones this project would pay most for lacking.

   Each has its evidence ("corrected in 3 sessions", "CI failed on this twice", "this script was renamed"), its file, and the exact text before and after, in that skill's own words. Sessions are private and skills are shared, so give the lesson in your words. Ask which to make. With nothing left, say what you compared and stop there.
7. **Edit** what was picked, and leave every other sentence word for word: a rule shortened in passing is a rule lost. Then write the notes, also when nothing was picked:

   ```markdown
   # Dev flow retro
   - **Last run:** <date>
   - **Compared with:** l0st0/skills <version>
   - **Turned down:** <each so far, in a few words>
   - **Left for later:** <each one the limits in step 6 kept out>
   ```

   Where the skills live in a repo, commit both the way this project commits.

Done when the diff holds the picked edits and the notes, and nothing else.
