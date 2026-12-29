---
name: dev-setup
description: "Fit the dev flow to this project once: find its commands, standards and deploys, ask who merges, and write the Dev flow section the other skills read."
argument-hint: "[what changed, to bring an existing setup up to date]"
disable-model-invocation: true
---

# /dev-setup

The **setup** is one `## Dev flow` section in the project's agent instructions. `/dev-spec`, `/dev-build`, `/dev-verify`, `/dev-ship`, `commit`, `open-pr` and `merge` read it for everything that differs from project to project. With one there already, check each line against the project and correct what moved.

1. **Look.** Read the agent instructions (`AGENTS.md`, `CLAUDE.md`), `CONTRIBUTING`, the README, the manifest's scripts, the git hooks, the CI and deploy workflows, the PR template, and the last merged PRs, for how this team works. Read the workflows themselves: a job named "test" may run only some of the tests.
2. **Prove.** Read where the env files point the database and outside services: a test or a start that would write to production, or to a shared one the project's local testing guide doesn't allow, isn't run, and goes to the user. Run each other command you will write, and note what it covers, how many tests it ran and how long it takes. Prove both forms of Changed tests on a scratch edit to tested code, uncommitted and then committed on a throwaway branch, and undo both: on a clean tree such a command often runs nothing and passes. Leave alone any that deploys, publishes or writes anywhere else outside this machine. One that fails on the base branch goes to the user, since the flow would stop on it each time.
3. **Check the tools.** `gh auth status` passes and reaches this repo, and `jq`, `python3` and `rsync` are there. A project with screens needs a way to drive a browser, such as [agent-browser](https://github.com/vercel-labs/agent-browser). The flow also hands over to `grill-with-docs` (which needs `grilling` and `domain-modeling`), `prototype` and `wizard`, all from `npx skills add mattpocock/skills`. Name what is missing with its install command, and install it only on a yes.
4. **Ask** in one `AskUserQuestion` round, your recommended answer first:
   - **Who merges**: a person (recommended), or `/dev-ship`, which then also deploys and sets up production by itself.
   - **Where the setup lives**: in the repo, for everyone (recommended), or in `~/.claude/CLAUDE.md`, for you alone, when the team doesn't use this flow.
   - Whatever steps 1 and 2 left open, such as which of two test commands counts.
5. **Write** the section in this shape. Leave out a line whose default holds, and keep each to what a skill needs to act.

   ```markdown
   ## Dev flow

   What the `dev-*`, `commit`, `open-pr` and `merge` skills read about this project.

   - **Base branch**: `<branch>` <default: the repo's default branch>
   - **Check**: `<command>`, before each commit <format, lint and types for the whole project>
   - **Changed tests**: `<command>` for uncommitted edits, `<command with <base>>` for the whole branch <the tests they reach; the whole suite where that is quick or nothing narrower exists>
   - **Whole suite**: <"CI's `<workflow file>`, on each PR", adding "once it is no draft" when it skips drafts, or "here, `<command>`", or "none, the project has no tests">
   - **Worktree**: `<where they go>`, readied by `<command>`, removed by `<script that takes its path>` <default: a folder beside the checkout, the main checkout's gitignored env files copied in and its dependencies installed, removed by git>
   - **Standards**: <the docs a change is written and reviewed against> <default: the agent instructions and CONTRIBUTING>
   - **Merge**: <"a person", or "`/dev-ship`"; always written, and a person when it is missing>
   - **Deploy**: <what brings a merge to production (the merge itself, a release from which branch, a person), how to watch it, and the live URL>
   - **Services**: <what the agent may reach from here, such as a hosting CLI or analytics, and what for> <default: `gh` and public pages>
   - **Others' issues**: <"unasked", for closing reports and opening issues in other repos> <default: ask first>
   - **Ticket key**: <`<KEY>-<n>`, the tracker it comes from, and where it goes> <default: none>
   - **Older specs**: <"yes", where GitHub issues hold specs with tickets as sub-issues or a `## Parts` checklist from an earlier flow> <default: no>
   - **Retro notes**: <"yes", and who reads them> <default: no>
   ```

   In the repo, it goes into `AGENTS.md` where there is one, else `CLAUDE.md`. Claude Code reads only `CLAUDE.md`, so where that doesn't import `AGENTS.md`, add the line `@AGENTS.md` to it, or create it with that line. In `~/.claude/CLAUDE.md`, head it `## Dev flow: <owner>/<repo>`, and set a base branch other than the default with `git config dev-flow.base <branch>` too, since the scripts can't read it there.
6. **Offer the local testing guide**, where the project has something to run and no `docs/local-testing.md`: how it starts, signs in and gets its data, as [local-testing-guide.md](../dev-verify/local-testing-guide.md) says. Without it, each check of the running app works that out again.

Done when every line is in the section or its default holds, each command in it ran here or is named as not run, and Check, Changed tests and Whole suite each have an answer: these three have no default, since a check nobody named would read as passed.

Commit what you wrote in the repo with the `commit` skill. When another skill sent you here, commit it on the branch you are on, and it lands with that change. Typed by the user, it goes on a branch of its own: offer `open-pr`, and say to merge it before the first `/dev-build`.

Report the section as written, what you left at its default, and what is missing.
