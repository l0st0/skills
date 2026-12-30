---
name: dev-setup
description: Give a project without a dev flow its own copy of short skills from spec to live, fitted to its commands and team.
disable-model-invocation: true
---

# /dev-setup

[baseline/](baseline/) holds eight short skills: `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `commit`, `open-pr` and `merge` take a change from an idea to live, and `dev-queue` sorts the open issues into what to do next. This skill copies them out and fits them. From then on the copies belong to the user.

A project that already has skills for this, from here or its own, keeps them: name `/retro-dev-flow`, which improves them, and go on only for the steps it has no skill for, or when the user wants to start over.

1. **Look.** Read the agent instructions, `CONTRIBUTING`, the README, the manifest's scripts, the git hooks, the CI and deploy workflows, the PR template and the last merged PRs, for how this team works. A `## Dev flow` section in the agent instructions, from an earlier version of these skills, answers much of it. Look in `.claude/skills/` and `~/.claude/skills/` for skills that do any of this work, or have one of these names. Then read [tips.md](tips.md) and each baseline file: every `{{name: what goes there}}` is a blank to fill, and `{{name}}` repeats it.
2. **Prove.** Run each of the project's own commands you will write in, and see what it covers: a check that covers less than its blank asks for goes in the report. First read where the env files point: a command that would deploy, publish or write to anything shared isn't run, and is named in the report. One that fails on a clean checkout goes to the user. Check that `gh auth status` passes.
3. **Ask** in one round, your recommendation first:
   - **Where the copies live**: the repo's `.claude/skills/`, for everyone who works on it (recommended), or `~/.claude/skills/`, for this user in every project.
   - **Who merges**: a person (recommended), or `/dev-ship`.
   - **Skills with the same names**, if step 1 found any: keep theirs and leave the baseline's out (recommended: `/retro-dev-flow` improves theirs), or replace it. One in `~/.claude/skills/` wins over the repo's copy, so replacing it means removing it (`npx skills remove -g <name>` for an installed one), which every other project of this user feels.
   - Which skills to leave out, and whatever steps 1 and 2 left open, such as where worktrees go.
4. **Copy** each `baseline/<name>.md` to `<skills folder>/<name>/SKILL.md`, and fit it:
   - Fill every blank with the project's real command, path or rule. In `~/.claude/skills/`, a value that differs between projects becomes where to look it up, and in a repo, so does one that differs between people's machines.
   - Cut the options not chosen, and what this project will never need. What it only lacks today stays. Fix the links to a skill that was left out.
   - Work in each tip whose Applies when holds here, at the step it names.
   - Write `dev-flow-retro.md` next to the skills folder, which `/retro-dev-flow` starts from. It has two lines: `# Dev flow retro`, and `- **Compared with:** l0st0/skills <version>` with the one in [baseline/VERSION](baseline/VERSION).
5. **Check** that `grep -rn '{{' <skills folder>` finds no blank in them, that every link resolves, and that each reads as if written for this project.

Done when step 5 passes. Report what you filled in, which tips you used, what you couldn't run and what you cut. In a repo, offer to commit the copies, without the old `## Dev flow` section. They load in a new session, where the first step is `/dev-spec`, or `/dev-build` for a small change. `/retro-dev-flow` is for later, once there is work to learn from.
