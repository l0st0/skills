---
name: dev-setup
description: Fit the dev flow to this project by writing its docs/dev-flow.md.
disable-model-invocation: true
---

# /dev-setup

The `dev-*` skills hold the steps. `docs/dev-flow.md` tells them how things are done here.

1. **Look** at the agent instructions, docs, manifest scripts, hooks, CI and deploy workflows, and the last merged PRs. Run each command you will name, unless it would deploy, publish or write to something shared.
2. **Ask** in one round what you couldn't settle, your recommendation first: who merges, and what may never be touched.
3. **Write** `docs/dev-flow.md`, one line each, leaving out what doesn't apply. A line names the doc that covers its subject where there is one:

   ```markdown
   # Dev flow
   What the `dev-*` skills need to know about this project.
   - **Base branch**: <branch>
   - **Check**: <command before each commit: format, lint, types, the tests the edits reach>
   - **Suite**: <CI, or the command>
   - **Run**: <how to start, seed and sign in; what a local run may write to>
   - **Standards**: <the docs code and screens are reviewed against>
   - **Worktree**: <where, and how to ready and remove one>
   - **Merge**: <who, how, and what to ask first>
   - **Deploy**: <what starts it, how to watch it>
   - **Live**: <the URL, how to sign in to look, what can be read there>
   - **Issues**: <labels no skill takes>
   - **Models**: <what `dev-verify`'s two subagents run on, when not the strongest>
   - **Findings**: <where `/dev-retro` puts what is true beyond this project, or about a skill>
   ```

   Once how to run the app takes more than a few lines, it goes into `docs/local-testing.md`, which Run names.
4. **Point** to it from `AGENTS.md`, or the `CLAUDE.md` that is there: "Before you check, commit, run, merge or deploy a change, read `docs/dev-flow.md`."
5. **Read [tips.md](tips.md)**, and add each tip whose Applies when holds here to the line or doc it belongs to.
6. **Offer** each check the project lacks (lint, types, CI on PRs), since a check beats a rule in prose. Add it on a yes.
7. **Land** it on the base branch, on the user's yes: `/dev-build` cuts its branches from there.

Done when it is there, and a fresh subagent, given only that file and the docs it names, can say how to check, run and land a change here.
