---
name: dev-retro
description: Find what went wrong in finished runs, and prevent each mistake where it belongs.
argument-hint: "[PRs, issues or a session; defaults to this conversation's run, else the last five merged PRs]"
disable-model-invocation: true
---

# /dev-retro

1. **Read** each run from start to end: its issue, its PR with the commits and comments, what came back after it landed, and its session log where you can reach it. Read the project's `docs/dev-flow.md` and the docs it names.
2. **Find** what cost something: a wrong or missing piece, a fault found late or live, a question the project could have answered, work thrown away, time spent finding out how something works, a doc line that was wrong. Give each its proof, its cause and how often older runs met it. Leave out what today's code and docs already prevent, and name it in one line.
3. **Place** each by the first that fits:

   | The finding | Its place |
   | --- | --- |
   | the app is still wrong | an issue, and its cause by the rows below |
   | happened once and cost little | nowhere |
   | a machine can catch it | a test, a lint rule, a hook, CI or a script |
   | true beyond this project | where the Findings line says, else an issue here |
   | a skill's text was wrong or silent | where the Findings line says, else an issue on `l0st0/dev-skills` |
   | the right doc was there and nobody opened or followed it | the pointer to it, or the line's wording |
   | how to check, merge, deploy or look at the live app | `docs/dev-flow.md` |
   | how to run and test the app | the doc its Run line names |
   | how code is written, or a screen looks | the docs its Standards line names |
   | one word taken two ways | the project's glossary |
   | a choice someone would undo, not knowing why | an ADR |

   A doc or check gets the smallest edit that would have prevented it, in place of the line it corrects.
   **A skill** serves every project, so its text changes last. Keep one issue per mistake, with each PR it happened in. Propose the new wording once it lists three, or when the user asks. `l0st0/dev-skills` is public: there, describe the project only in general terms, without names (project, apps, people), code, output or URLs, give the number of PRs in place of links, and post on the user's yes to the exact text.
4. **Show** the list, harm to users first, then cost to the run: what happened, the proof, the place and the exact change. Ask in one round, then make what the user picked, through `open-pr`.

Done when each finding is in a PR or an issue, or dropped with the user's word.
