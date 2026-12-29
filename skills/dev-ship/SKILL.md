---
name: dev-ship
description: "Take a verified branch to a PR ready for you to merge, or merge it where the project allows that, then check the deploy and what only the live app can show."
argument-hint: "[spec or ticket, defaults to the ones the branch's PR or commits name]"
disable-model-invocation: true
model: sonnet
effort: medium
---

# /dev-ship

**Landing**: take the current branch from verified to a merged PR whose deploy works. The project's own commands and rules are its **setup**, the `## Dev flow` section of its agent instructions, already in your context when there is one; with none, follow [dev-setup](../dev-setup/SKILL.md) first. Its Merge line says who merges:

- **A person**, also when the line is missing or unclear. The run ends at step 6 on a PR ready for them, and merges, deploys and changes nothing in production: what they have to do there goes under Needs you. Once they merged, `/dev-ship` again goes on from step 7.
- **`/dev-ship`**. Running it is the user's yes for every action on the way, production setup included.

Either way, running it is the yes for changes to this work's own issues and PR. The run is unattended and stops only for these, asking with `AskUserQuestion`:

- **A one-way door** ([one-way-door.md](../dev-verify/one-way-door.md)), where the run merges, that no `(merge)` Door line in the record clears: before the merge, ask, with the PR link and the hunks that make it one-way: merge or hold.
- **A person's step**: a secret only they hold, a paid action, a console with no API or CLI, a check that needs signing in or writing to production. What `gh`, the setup's Services or the repo's scripts reach is yours. Person-only work goes into one wizard, by the `wizard` skill, or without that skill into numbered steps under Needs you.
- **A hold**: a blocker or door the record ends `(hold)`. Ask at the gate, unless the user has answered since this run began: go ahead, ending its line `(ship as is)`, or a door's `(merge)`, or keep holding: can't continue.
- **Can't continue**: work left, or a failure the run can't fix. Name the next command.

When the branch's PR reads MERGED, go on from step 7.

1. **Gate.** With nothing to land here, or `$ARGUMENTS` naming other work, take a branch [scripts/waiting.sh](scripts/waiting.sh) lists: the one whose commits name `$ARGUMENTS`; without it the only one, if `verified` or `merged`; else ask. None can't continue. Go there with `EnterWorktree` (`path`), after `ExitWorktree` (`keep`) from another worktree, or with `git switch` when it has no checkout; refused, the next command is `cd <worktree> && claude`. `git status --short` must print nothing. Then run [scripts/docs-only.sh](scripts/docs-only.sh): exit 0, a docs-only change, passes the gate. Otherwise `$(git rev-parse --git-dir)/dev-verify.md` must name HEAD. A dirty tree, a record that falls short, or an open blocker whose line doesn't end `(ship as is)`, can't continue (next: `/dev-verify`).
2. **Suite.** Unless docs only, first run [scripts/level.sh](scripts/level.sh). Exit 3 merged the base in. On exit 4, merge it, resolve and commit, then it can't continue (next: `/dev-verify`). Where the setup's Whole suite is CI's, step 4 waits for it. Where it runs here, run [scripts/whole-suite.sh](scripts/whole-suite.sh) `<its command>` in the foreground with the longest timeout, since a turn that ends drops this skill's model. Rerun it on a timeout. Rerun each failing test file alone, then one that still fails in a worktree at the merge-base. A failure only the branch has can't continue; note any other in step 10. A setup that names no whole suite can't continue either (next: `/dev-setup`), since nothing would have tested the branch; one that says the project has no tests goes in the report.
3. **Waiting criteria.** Run [scripts/work-items.sh](scripts/work-items.sh) with `$ARGUMENTS`, each ref in single quotes (`'#12'`), and read each ticket and spec it lists, and an older spec above a ticket (its `parent`, unless that is a report, an issue a user, a colleague or a tool filed about a problem), with `gh issue view <n> --json title,body,state,labels,comments,parent,subIssues`. Done when you hold the **waiting criteria**, the ones only the live app or a person can show, the record's `Not checked:` lines included, or know there are none.
4. **Open.** Call the Skill tool with `open-pr`. A pre-push hook failure the change caused can't continue. Then run [wait-ci.sh](../merge/scripts/wait-ci.sh) with the longest timeout, again on exit 5 or a timeout, twice at most. Rerun a red check's failed jobs once (`gh run rerun <run> --failed`): green is a flake for step 10, red can't continue. The branch's failure goes to `/dev-verify`; one the merge-base shares goes to the question after the report. A job that won't start goes under Needs you. Done when CI passed on HEAD, or the repo has none (exit 3) and the setup doesn't count on it for the whole suite.
5. **Production.** Where a person merges, do none of this: list it under Needs you, saying what has to happen before the merge. Else do the steps of each sub-issue [scripts/spec.sh](scripts/spec.sh) `ready '<spec>'` lists, but none marked `later:`, which waits for other work, this PR's included: those go under Needs you. A secret production lacks and no person holds, such as a signing key, is yours: generate and set it where the deploy reads it, keeping the value out of the output. Check each value landed, and close each sub-issue whose steps are done.
6. **Merge.** Where a person merges: unless docs only, rerun `level.sh`, and on exit 3 repeat steps 2 and 4. Check that the PR's Merge Danger names each one-way door, run `gh pr ready`, and report it as ready, which ends the run.
   Else stop for each uncleared one-way door, in the diff or the PR body: merge writes its Door line, ending `(merge)`, and hold leaves the user's answer and PR comments as work left. Unless docs only, rerun `level.sh`: on exit 3, repeat steps 2 and 4. Then call the Skill tool with `merge`, and leave its Worktree and Return steps for last. Once merged, run [scripts/close-tickets.sh](scripts/close-tickets.sh). Done when the PR reads merged and its finished tickets are closed.
7. **Deploy.** When a person merged, first run [scripts/close-tickets.sh](scripts/close-tickets.sh), unless an earlier run of this landing reopened one of its tickets. Then watch the deploy the merge starts, as the setup's Deploy line says, else the workflow runs on the merge commit (`gh run list --commit <sha>`). A deploy a person starts, and hasn't, goes under Needs you and ends the run. Any failure can't continue; one the change caused is a failed criterion (step 8).
8. **Check live.** Read-only: the production URL answers 200, and each waiting criterion holds through the setup's Services or public pages. With no live app, such as a library, there is nothing to check here. A failed criterion reopens its ticket, and the report this PR closed above it (`gh issue reopen`), with a comment giving the evidence, and the next command is `/dev-build #<n>`. Done when each criterion passed, reopened its ticket or sits in the wizard.
9. **Close.**
   - An older spec with tickets: `spec.sh close '<spec>'` closes it once every sub-issue is closed. When one of its own criteria failed live, comment that on it and leave it open instead. Exit 3 lists the tickets left: the `ready-for-human` ones go under Needs you, with this step to run after them, and the next command is `/dev-build #<spec>` when any other waits for none of them.
   - An older spec with a `## Parts` checklist: tick the part this PR landed (`gh issue edit --body-file`), unless a criterion of it failed live, and close the spec when none is left, else name `/dev-spec #<n>`, which plans the next part.
   - A closed spec: delete the prototype branch it names, `git push origin --delete prototype/<name>`, unless another open issue names it. When an open spec was waiting for this one (`gh issue view <n> --json blocking`), comment on it what this landing leaves for it, and name `/dev-build #<that spec>` as the next command.
10. **Note**, only with Retro notes on in the setup. Also when the run stopped, add a `- **Landing:**` bullet to the PR's Review section (`gh pr edit --body-file`) for each thing that went wrong or stopped it needlessly: what happened, and what would have caught it.

Report, without empty blocks, a one-way door and what to do before the merge under Needs you:

```text
✅ Landed #<pr> "<title>", live on production.
   Closed #<n>, … · reopened #<n> (<what failed>)

Checked on the live app
  ✅ <criterion> (<evidence>)
  ❌ <criterion>: <what failed> → reopened #<n>

Needs you
  1. <what to do>: <the wizard's path or the next command>

Went sideways
  • <what happened>
```

A run that ends on a PR for a person heads its report `🔎 Ready to merge: #<pr> "<title>", CI green at <sha>. Next: merge it, then /dev-ship`, with what the live check will look at. One that stopped before the merge heads it `⏸ Not landed: <why>. Next: <command>`, and one that stopped after it `⚠️ Merged, not live: <why>. Next: <command>`.

After any report, ask in one `AskUserQuestion` round which unanswered Open lines and faults this run noticed get an issue. Another repo's is asked about too, unless the setup has an issue opened there unasked, or an open one covers it. End each line with its answer. After a run that found or made the PR merged, do `merge`'s Worktree and Return steps ([merge](../merge/SKILL.md)), whoever merged it.
