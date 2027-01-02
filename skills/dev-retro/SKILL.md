---
name: dev-retro
description: Find what went wrong or took too long in finished runs, and fix each cause where it belongs.
argument-hint: "[PRs, issues or a session; defaults to what no retro has read]"
disable-model-invocation: true
---

# /dev-retro

1. **Read** the runs the user named, else this conversation's, else the newest merged PRs without a `## Retro` comment, ten at most. Read each from start to end: its issue, its PR with the commits and comments, what came back after it landed, and its session log where you can reach it. Read the project's `docs/dev-flow.md` and the docs it names.
2. **Find**. Each of these is a finding:
   - **What cost something**: a wrong or missing piece, a fault found late or live, a question the project could have answered, work thrown away, time spent finding out how something works, a doc line that was wrong. Give each its proof, its cause and how often older runs met it, by their PRs, `## Retro` comments and closed issues. What today's code and docs already prevent gets one line and no place.
   - **What took long.** Time build, verify and ship in each run whose log you have, leaving out the time spent waiting for the user, and name the longest waits with what they waited for. A wait counts when it is over five minutes or came back in another run, and it can end sooner, run beside other work or happen once, with every check kept. Its cause is probably local: look at the project's commands, CI, docs and machine before a skill's step.
   - **What didn't hold**: a fix the last ten `## Retro` comments put in place that is gone or didn't help.
   - **A tip that fits**: one in [tips.md](../dev-setup/tips.md) whose Applies when holds here, and whose Do no doc or check here covers. Its place is the line or doc it belongs to.
3. **Place** each by the first that fits:

   | The finding | Its place |
   | --- | --- |
   | the app is still wrong | an issue, and its cause by the rows below |
   | happened once, cost little, reached no user and broke no rule a cheap check could hold | dropped |
   | a machine can catch it, and none does yet | a test, a lint rule, a hook, CI or a script |
   | a command, CI or setup is slower than it has to be | that script, workflow or setting |
   | the project's own doc was right, and nobody opened or followed it | the pointer to it, or the line's wording |
   | a skill's own step was wrong, missing or not followed | the skill, when it passes the tests in [skill-change.md](skill-change.md); else the rows that follow |
   | true beyond this project, and there is a Findings line | where it says |
   | how to check, merge, deploy or look at the live app | `docs/dev-flow.md`, or the doc its line names |
   | how to run and test the app | the doc its Run line names |
   | true for one part of the code | that part's own doc |
   | how code is written, or a screen looks | the docs its Standards line names |
   | one word taken two ways | the project's glossary |
   | a choice someone would undo, not knowing why | an ADR, where it meets the project's bar for one |

   A doc or check gets the smallest edit that would have prevented it, in place of the line it corrects. [project-docs.md](../dev-setup/project-docs.md) says how a line is written, and what a doc the project lacks is called.
4. **Show** each run's times on one line, then the list, harm to users first, then cost to the run: what happened, the proof, the place and the exact change, then what you dropped and why. Ask in one round. Make what the user picked on a branch from the fresh base of each repo it touches, through `open-pr`, and file a skill change as its issue.
5. **Record.** Comment on each PR you read, so the next retro skips it and can count what came back:

   ```markdown
   ## Retro
   Build <n>, verify <n>, ship <n> min.
   - <what happened>: <the PR, issue, check or doc line that prevents it, or "dropped" and why>
   ```

   Leave out a time you have no log for. A PR without findings gets "Nothing to prevent." A tip the user turned down goes in the newest PR's comment.

Done when each finding is in a PR or an issue, or dropped with the user's word, and each PR you read has its comment. End with `/dev-ship` for each PR you opened.
