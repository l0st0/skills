---
name: dev-retro
description: Find what went wrong or took too long in finished runs, and fix each cause where it belongs.
argument-hint: "[PRs, issues or a session; defaults to what no retro has read]"
disable-model-invocation: true
---

# /dev-retro

1. **Read** the runs the user named, else this conversation's, else the newest merged PRs without a `## Retro` comment, ten at most. Read each from start to end: its issue, its PR with the commits and comments, what came back after it landed, and its session log where you can reach it. Read the project's `docs/dev-flow.md` and the docs it names.
2. **Find** what cost something: a wrong or missing piece, a fault found late or live, a question the project could have answered, work thrown away, time spent finding out how something works, a doc line that was wrong. Give each its proof, its cause and how often older runs met it, by their PRs, `## Retro` comments and closed issues. What today's code and docs already prevent gets one line and no place.
   **Time** each run whose log you have, leaving out the time spent waiting for the user: build, verify and ship, and the longest waits in each, with what they waited for. A wait over five minutes, or one that came back in another run, is a finding when it can end sooner, run beside other work or happen once, with every check kept.
   **Recheck** what the last ten `## Retro` comments put in place: a fix that is gone or didn't help is a finding again.
   Then read [tips.md](../dev-setup/tips.md). A tip whose Applies when holds here, and whose Do no doc or check here covers, is a finding too: its place is the line or doc it belongs to.
3. **Place** each by the first that fits:

   | The finding | Its place |
   | --- | --- |
   | the app is still wrong | an issue, and its cause by the rows below |
   | happened once, cost little, reached no user and broke no rule a cheap check could hold | dropped |
   | a machine can catch it, and none does yet | a test, a lint rule, a hook, CI or a script |
   | the project's own doc was right, and nobody opened or followed it | the pointer to it, or the line's wording |
   | a skill's own step was wrong, missing or not followed | the skill, when it passes **A skill** below; else the rows that follow |
   | true beyond this project, and there is a Findings line | where it says |
   | how to check, merge, deploy or look at the live app | `docs/dev-flow.md`, or the doc its line names |
   | how to run and test the app | the doc its Run line names |
   | true for one part of the code | that part's own doc |
   | how code is written, or a screen looks | the docs its Standards line names |
   | one word taken two ways | the project's glossary |
   | a choice someone would undo, not knowing why | an ADR, where it meets the project's bar for one |

   A doc or check gets the smallest edit that would have prevented it, in place of the line it corrects. A doc the project lacks takes its name from [doc-names.md](../dev-setup/doc-names.md).
   **A skill**, its tips included, serves every project, so propose a change to one only when all three hold:
   - **general**: it helps another team on another stack, or for a tip, every project where its Applies when holds;
   - **minimal**: it rewrites or adds one sentence, or is one tip;
   - **valuable**: it prevents harm to people or their data, or hours lost, or three runs met it.

   A change that passes becomes an issue with the new wording and the number of PRs behind it, where the Findings line says, else on `l0st0/dev-skills`. That repo is public: there, describe the project only in general terms, without names (project, apps, people), code, output or URLs, and post on the user's yes to the exact text.
4. **Show** each run's times on one line, then the list, harm to users first, then cost to the run: what happened, the proof, the place and the exact change, then what you dropped and why. Ask in one round. Make what the user picked on a branch from the fresh base of each repo it touches, through `open-pr`.
5. **Record.** Comment on each PR you read, so the next retro skips it and can count what came back:

   ```markdown
   ## Retro
   Build <n>, verify <n>, ship <n> min.
   - <what happened>: <the PR, issue, check or doc line that prevents it, or "dropped" and why>
   ```

   Leave out a time you have no log for. A PR without findings gets "Nothing to prevent." A tip the user turned down goes in the newest PR's comment.

Done when each finding is in a PR or an issue, or dropped with the user's word, and each PR you read has its comment. End with `/dev-ship` for each PR you opened.
