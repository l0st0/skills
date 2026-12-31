---
name: dev-setup
description: Fit the dev flow to this project by writing its docs/dev-flow.md.
disable-model-invocation: true
---

# /dev-setup

The `dev-*` skills hold the steps. `docs/dev-flow.md` tells them how things are done here.

1. **Look.** Find the base, where the last PRs merged, and work in a fresh worktree of it with the session moved there: an outdated checkout fails commands that are right. Read the agent instructions, docs, manifest scripts, hooks, CI and deploy workflows, and the last merged PRs. Older or edited copies of the dev flow's skills, in the user's checkout or home folder too, may hold facts about the project: read them, and name those to remove. Read what GitHub enforces on each long-lived branch from its protection and rulesets, whatever a comment or doc claims. Run each command you will name, unless it would deploy, publish or write to something shared.
2. **Ask** in one round what you couldn't settle, your recommendation first: who merges, and what needs their word first.
3. **Write** `docs/dev-flow.md`, one line each, leaving out what doesn't apply. A line names the doc that covers its subject where there is one:

   ```markdown
   # Dev flow
   What the `dev-*` skills need to know about this project.
   - **Base branch**: <branch>
   - **Check**: <command before each commit: format, lint, types, the tests the edits reach>
   - **Suite**: <CI, or the command>
   - **Run**: <how to start, seed and sign in; what a local run may write to>
   - **Standards**: <the docs code and screens are reviewed against, the glossary, and each doc the agent instructions name for a part the change touches>
   - **Worktree**: <where, and how to ready and remove one>
   - **Ask first**: <what no skill does without the user's word>
   - **Merge**: <who, and how>
   - **Deploy**: <what starts it, how to watch it>
   - **Live**: <the URL a merge to the base reaches, how to sign in, where its errors show, and what may be done there beyond reading when it isn't production>
   - **Release**: <only when a merge to the base doesn't reach production: from which branch to which, who, how, what to check at which URL, and when issues close, since `Closes` fires only on a merge into the default branch>
   - **Issues**: <labels no skill takes>
   - **Models**: <what `dev-verify`'s two subagents run on, when not the strongest>
   - **Findings**: <where `/dev-retro` puts what is true beyond this project; and what is about a skill, when not on `l0st0/dev-skills`>
   ```

   A doc the project lacks takes its name from [doc-names.md](doc-names.md). Once how to run the app takes more than a few lines, it goes into one of its own, which Run names, written as [local-testing-guide.md](local-testing-guide.md) says.
   Then read the agent instructions and each doc a line names, and correct what contradicts the flow or another doc, so that each fact stands in one place.
4. **Point** to it from `AGENTS.md`, or the `CLAUDE.md` that is there: "Before you check, commit, run, merge or deploy a change, read `docs/dev-flow.md`."
5. **Read [tips.md](tips.md)**, and add each tip whose Applies when holds here to the line or doc it belongs to.
6. **Offer** each check the project lacks (lint, types, CI on PRs, checks required to merge), since a check beats a rule in prose. Add it on a yes. Require a check on a branch only when that branch's own workflow has a job of that name and runs on every PR: another name, or a `paths:` filter, leaves PRs blocked.
7. **Walk** it. A fresh subagent gets the file, the docs it names, and the `dev-*` and `open-pr` skills. It follows them on paper, step by step, for one normal change from branch to live, and for a release where there is a Release line, and reports each point where it had to guess or two texts disagree. Fix those in the file and the docs.
8. **Land** it on the base branch, on the user's yes, through `open-pr` and as the Merge line says: `/dev-build` cuts its branches from there. Where someone else merges, go on with the PR open. Remove the worktree once it is merged.
9. **Hand over.** Name `/dev-spec` as the next command, and `/dev-retro` for after the first few landed changes. Where a skill's own text was wrong, silent or had to be worked around, offer to send that as feedback, to where the Findings line says, else as one issue on `l0st0/dev-skills`: what the skill says, what happened, and the wording you suggest. That repo is public, so describe the project only in general terms, without names (project, apps, people), code, output or URLs, and post on the user's yes to the exact text.

Done when the walk leaves nothing to guess, and the file is on the base branch or in a PR that waits for someone else's merge.
