---
name: dev-docs
description: Polish a project's docs and own skills so that agents, and the dev flow's skills, find what they need and can trust it.
argument-hint: "[files or folders, defaults to all that agents read; `report` to stop before any edit]"
disable-model-invocation: true
---

# /dev-docs

[project-docs.md](../dev-setup/project-docs.md) says where each fact lives, how a line is written and what the skills look for.

1. **Look.** Work from the freshly fetched base. Read `docs/dev-flow.md`; without one, stop and name `/dev-setup`. List what agents read here: the agent instructions, each doc they lead to, each doc nothing leads to, and each skill the project wrote itself. Leave out installed skills. In a doc for people, such as a README, only an untrue line is a finding.
2. **Check** in two ways, side by side, with fresh subagents that change nothing. Each reports at most ten findings, those that cost an agent most.
   - **Line by line.** One reader for about every 5,000 words holds them against the code, the config and project-docs.md, and a skill against the project's own rules for skills too. A finding is a line that is untrue, contradicts or repeats another, tells what the code shows, sits in the wrong file, or has to be read twice.
   - **At work.** One reader follows [dev-build](../dev-build/SKILL.md), [dev-verify](../dev-verify/SKILL.md) and [dev-ship](../dev-ship/SKILL.md) on paper for three merged PRs of different kinds, or open issues where there are too few. It starts from the issue as it was before the build, or the PR's description without one, with today's docs and the code before the PR. It reads the diff last, and a gap the docs have closed since is no finding. Another reader follows each skill of the project's own the same way, for one real job. A finding is what they had to guess, a doc they missed or read for nothing, and what the diff shows the docs should have said.
3. **Settle** the findings, each taken to the code first. Whatever you show has its `file:line`, its proof, and the new text, the new place or the cut. With `report`, show them all and stop: what misleads, then what a skill can't find, then what only takes room, the kinds below named apart. Else ask in one round, with your recommendation, only about:
   - a true line whose cut loses a fact written nowhere else;
   - a permission only the user can give;
   - a rule nobody has decided yet, two that contradict, or one the code breaks, unless a commit, PR or decision record says which is right;
   - what belongs in a doc outside this project.
4. **Write** the rest meanwhile, without asking, and each answer as it comes, on a branch in a worktree of its own. A question still unanswered at step 5 goes in the PR as an Open line ending `(ask)`, which `dev-verify` waits for. With nothing to write, say why and stop. Keep the names of rules that code or docs cite, and correct each link to what you moved. A fault in the code becomes an issue. An edit is done when it is true in every case it covers, no other line in the project still says the old thing, and each kind of work the old text served still reaches every rule it needs.
5. **Prove** it. Open a draft through `open-pr`, with the words before and after as its Evidence, and each finding you dropped or the user turned down. Call the Skill tool with `dev-verify`, and give its reader step 4's last sentence too. Beside that reader, repeat the check at work with fresh subagents, one PR swapped for a new one. Before the record is written, settle what both find as `dev-verify` does, but ask about what step 3 lists too and keep a fault in the code an issue. Then have one fresh reader check the fixes. What you fix after that goes under Not checked.

Done when each question of step 3 and each finding of step 5 is settled, or stands in the record as Open or Dropped with its reason, and the PR's Verified section names HEAD. End with `/dev-ship`.
