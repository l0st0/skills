---
name: dev-setup
description: Fit the dev flow to this project by writing the Dev flow section of its agent instructions.
disable-model-invocation: true
---

# /dev-setup

1. **Look** at the agent instructions, manifest scripts, hooks, CI and deploy workflows, and the last merged PRs. Run each command you will name, unless it would deploy, publish or write to something shared.
2. **Ask** in one round what you couldn't settle, your recommendation first: who merges, and what may never be touched.
3. **Write** the section into `AGENTS.md`, or the `CLAUDE.md` that is there, one line each, leaving out what doesn't apply:

   ```markdown
   ## Dev flow
   - **Base branch**: <branch>
   - **Check**: <command before each commit: format, lint, types, the tests the edits reach>
   - **Suite**: <CI, or the command>
   - **Run**: <how to start, seed and sign in, or the doc that says it; what a local run may write to>
   - **Standards**: <the docs code is reviewed against>
   - **Worktree**: <where, and how to ready and remove one>
   - **Merge**: <who, and how>
   - **Deploy**: <what starts it, how to watch it, the live URL, what can be read there>
   - **Models**: <what `dev-verify`'s two subagents run on, when not the strongest>
   - **Sessions**: <how `/dev-run` starts a fresh session and reads its end>
   ```

4. **Read [tips.md](tips.md)**, and add each tip whose Applies when holds here to the line or doc it belongs to.
5. **Offer** each check the project lacks (lint, types, CI on PRs), since a check beats a rule in prose. Add it on a yes.
6. **Land** the section on the base branch, on the user's yes: `/dev-build` cuts its branches from there.

Done when it is there, and a fresh subagent, given only the section, can say how to check, run and land a change here.
