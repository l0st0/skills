---
name: dev-setup
description: Give a project its own copy of the dev flow's skills, fitted to its commands and team, or bring improvements from the baseline into a copy it already has.
argument-hint: "[update]"
disable-model-invocation: true
---

# /dev-setup

[baseline/](baseline/) holds eight short skills: `dev-spec`, `dev-build`, `dev-verify`, `dev-ship`, `commit`, `open-pr`, `merge` and `dev-improve` take a change from an idea to live and get better with use. This skill copies them out and fits them. From then on the copies belong to the user, who changes them as they like. When the project or `~/.claude/skills/` has copies already, which carry a `baseline` version in their frontmatter, go to Update.

## Set up

1. **Look.** Read the agent instructions, `CONTRIBUTING`, the README, the manifest's scripts, the git hooks, the CI and deploy workflows, the PR template and the last merged PRs, for how this team works. A `## Dev flow` section in the agent instructions, from an earlier version of these skills, answers much of it. Look for skills with the same names in `.claude/skills/` and `~/.claude/skills/`. Then read each baseline file: every `{{name: what goes there}}` is a blank to fill, and `{{name}}` repeats it.
2. **Prove.** Run each of the project's own commands you will write in, and see what it covers: a check that covers less than its blank asks for goes in the report. First read where the env files point: a command that would deploy, publish or write to anything shared isn't run, and is named in the report. One that fails on a clean checkout goes to the user. Check that `gh auth status` passes.
3. **Ask** in one round, your recommendation first:
   - **Where the copies live**: the repo's `.claude/skills/`, for everyone who works on it (recommended), or `~/.claude/skills/`, for this user in every project.
   - **Who merges**: a person (recommended), or `/dev-ship`.
   - **Skills with the same names**, if step 1 found any: replace them, or leave that one out. One in `~/.claude/skills/` wins over the repo's copy, so there it is removed (`npx skills remove -g <name>` for an installed one), which every other project of this user feels.
   - Which skills to leave out, and whatever steps 1 and 2 left open, such as where worktrees go.
4. **Copy** each `baseline/<name>.md` to `<skills folder>/<name>/SKILL.md`, and fit it:
   - Fill every blank with the project's real command, path or rule. In `~/.claude/skills/`, a value that differs between projects becomes where to look it up, and in a repo, so does one that differs between people's machines.
   - Cut the options not chosen, and what this project will never need. What it only lacks today stays. Fix the links to a skill that was left out.
   - Add the version in [baseline/VERSION](baseline/VERSION) to the frontmatter, as `metadata:` with `baseline: "<version>"` under it.
5. **Check** that `grep -rn '{{' <skills folder>` finds no blank in them, that every link resolves, and that each reads as if written for this project.

Done when step 5 passes. Report what you filled in, what you couldn't run and what you cut. In a repo, offer to commit the copies, without the old `## Dev flow` section. They load in a new session, where the first step is `/dev-spec`, or `/dev-build` for a small change. `/dev-improve` is for later, once there is work to learn from.

## Update

The copies have grown their own way, so the baseline offers and never overwrites.

1. Compare each copy's `baseline` version with [baseline/VERSION](baseline/VERSION). When they match, say so and stop.
2. Read what changed between the two: `gh api repos/l0st0/skills/compare/v<old>...v<new>`, the files under `skills/dev-setup/baseline/`. For each change, see whether the copy already does it, dropped that part on purpose, or would gain from it. When you can't tell, offer it.
3. Propose the ones it would gain from, each as the exact edit in the copy's own words, and ask which to take. A new skill is offered as in Set up.
4. Make the picked edits, and set `baseline` to the new version in every copy, so what was turned down isn't offered again.

Done when every change was taken, turned down or already there.
