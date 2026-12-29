---
name: commit
description: Commit the working tree as grouped, atomic commits in the repo's own message style. Use when asked to commit changes.
argument-hint: "[optional scope hint, e.g. 'just the auth changes']"
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git add:*), Bash(git reset:*), Bash(git commit:*), Bash(git log:*), Bash(git show:*), Bash(git switch:*), Bash(*/commit/scripts/*), AskUserQuestion
---

# /commit

Record the working tree as atomic commits, grouped as you judge, without asking. `$ARGUMENTS`, when given, narrows which changes to commit, and the rest stay uncommitted. Where you can't ask the user, take the safe end a note names, and report what it held back.

1. **Read.** In one call, run [scripts/base-branch.sh](scripts/base-branch.sh) `--guard`, [scripts/stageable.sh](scripts/stageable.sh) `--reset`, `git diff HEAD` and `git log --oneline -30`; the scripts' output is all you need, not their source. Exit 3 from the guard means a protected branch: `git switch -c` to a new `<type>/<short-name>` named from the changes, and report it.
2. **Group.** stageable.sh unstaged earlier staging and tagged each path: `stage` paths go into groups, and a `partial` or `secret` path follows the printed note. Make each commit atomic and sound on its own, ordered schema and data → backend → frontend. A generated file or lockfile change goes in the commit of the change that caused it, since CI fails on codegen drift; one the work didn't cause stays out.
3. **Commit.** Write each message in the log's style, scopes included. Where that has a ticket key, use the one the spec, the branch name or the user gave for this work, never one from the log: with none, ask, or leave it out and report that. Where the log has no clear one, use Conventional Commits, lowercase and imperative (`feat(auth): add session refresh`). Name a ticket as `Refs #<n>`. Where the setup (the `## Dev flow` section of the project's agent instructions) has Retro notes on, end the message with a one-line trailer for each time the user corrected this work during the session: `Steered: <what the agent did>; <what the user had it do instead>`. Pass each message with `-m`, or `-F <scratchpad file>`: the Bash tool gives `git commit` no stdin. In one call, stage each group with `git add -A -- <paths>` and commit it, in order, then run the checks below.

Done when `stageable.sh` lists only the paths you left out on purpose, and `git show --stat` of each new commit lists exactly its group's files.

Report each commit as `<short hash> <message>`, then each file left uncommitted and why.
