---
name: dev-ship
description: "Take a verified branch to a PR ready for you to merge, or merge it where the project allows that, then check the deploy and what only the live app can show."
argument-hint: "[spec or ticket, defaults to the ones the branch's PR or commits name]"
disable-model-invocation: true
model: sonnet
effort: medium
---

# /dev-ship

**Landing**: take the current branch from verified to a merged PR whose deploy works. The project's own commands, standards and rules are its **setup**, the `## Dev flow` section of its agent instructions: in your context, or in the `AGENTS.md` or `CLAUDE.md` at its root. One headed for another `<owner>/<repo>` is not this project's. With none, the run can't continue (next: `/dev-setup`). Its Merge line says who merges:

- **A person**, also when the line is missing or unclear. The run ends at step 6 on a PR ready for them, and merges, deploys and changes nothing in production: what they have to do there goes under Needs you. Once they merged, `/dev-ship` again checks the deploy and the live app.
- **`/dev-ship`**. Running it is the user's yes for every action on the way, production setup included.

Either way, running it is the yes for changes to this work's own issues and PR. The run is unattended and stops only for these, asking with `AskUserQuestion`:

- **A one-way door** ([one-way-door.md](../dev-verify/one-way-door.md)), where the run merges, that no `(merge)` Door line in the record clears: before the merge, ask, with the PR link and the hunks that make it one-way: merge or hold.
- **A person's step**: a secret only they hold, a paid action, a console with no API or CLI, a check that needs signing in or writing to production. What `gh`, the setup's Services or the repo's scripts reach is yours. Person-only work goes into one wizard, by the `wizard` skill, or without that skill into numbered steps under Needs you.
- **A hold**: a blocker or door the record ends `(hold)`. Ask at the gate, unless the user has answered since this run began: go ahead, ending its line `(ship as is)`, or a door's `(merge)`, or keep holding: can't continue.
- **Can't continue**: work left, or a failure the run can't fix. Name the next command.

When the branch's PR reads MERGED, do step 3, then go on from step 7.

1. **Gate.** With nothing to land here, or `$ARGUMENTS` naming other work, take a branch [scripts/waiting.sh](scripts/waiting.sh) lists: the one whose commits name `$ARGUMENTS`; without it the only one, if `verified` or `merged`; else ask. None can't continue. Go there with `EnterWorktree` (`path`), after `ExitWorktree` (`keep`) from another worktree, or with `git switch` when it has no checkout; refused, the next command is `cd <worktree> && claude`. `git status --short` must print nothing. Then run [scripts/docs-only.sh](scripts/docs-only.sh): exit 0, a docs-only change, passes the gate. Otherwise `$(git rev-parse --git-dir)/dev-verify.md` must name HEAD. A dirty tree, a record that falls short, or an open blocker whose line doesn't end `(ship as is)`, can't continue (next: `/dev-verify`).
2. **Suite.** Unless docs only, first run [scripts/level.sh](scripts/level.sh). Exit 3 merged the base in. On exit 4, merge it, resolve and commit, then it can't continue (next: `/dev-verify`). Where the setup's Whole suite is CI's, step 4 waits for it. Where it runs here, run [scripts/whole-suite.sh](scripts/whole-suite.sh) `'<its command>'`, one quoted argument, within this turn, since a turn that ends drops this skill's model: in the foreground with the longest timeout, or, for a suite that takes longer, in the background while you wait for it. Exit 2 means nothing was tested: do what it says and run it again. Rerun each failing test file alone, then one that still fails in a worktree at the merge-base. A failure only the branch has can't continue; any other goes in the PR's Review section as Open, and in the report. A setup that names no whole suite can't continue either (next: `/dev-setup`), since nothing would have tested the branch; one that says the project has no tests goes in the report.
3. **Waiting criteria.** Run [scripts/work-items.sh](scripts/work-items.sh) with `$ARGUMENTS`, each ref in single quotes (`'#12'`), and read each ticket and spec it lists, and an older spec above a ticket (its `parent`), with `gh issue view <n> --json title,body,state,labels,comments,parent,subIssues`. An **older spec**, one with tickets as sub-issues or a `## Parts` checklist, exists only where the setup has Older specs on: anywhere else a parent or sub-issue is the team's own, left as it is by every step here. Done when you hold the **waiting criteria**, the ones only the live app or a person can show, the record's `Not checked:` lines included, or know there are none.
4. **Open.** Call the Skill tool with `open-pr`. A pre-push hook failure the change caused can't continue. Then run [wait-ci.sh](../merge/scripts/wait-ci.sh) with the longest timeout, again on exit 5 or a timeout, twice at most. Rerun a red check's failed jobs once (`gh run rerun <run> --failed`): green is a flake, which goes in the report, red can't continue. The branch's failure goes to `/dev-verify`; one the merge-base shares goes to the question after the report. A job that won't start goes under Needs you. It prints each workflow that passed, was skipped or didn't run. The one the setup's Whole suite line names has to have passed, unless its `paths` filter leaves out every file the PR changes: then the run ends on the PR ready for a person, whoever merges here, and the report says why. Where the workflows skip drafts, run `gh pr ready` before `wait-ci.sh`. Whenever readying a draft starts a workflow, here or in step 6, wait until its new run shows in `gh run list --commit <sha>`, so the draft's own run doesn't count. Done when CI passed on HEAD, or the repo has none (exit 3) and the setup doesn't count on it for the whole suite.
5. **Production.** Where a person merges, do none of this: list it under Needs you, saying what has to happen before the merge. Else do the steps of each sub-issue [scripts/spec.sh](scripts/spec.sh) `ready '<spec>'` lists, but none marked `later:`, which waits for other work, this PR's included: those go under Needs you. A secret production lacks and no person holds, such as a signing key, is yours: generate and set it where the deploy reads it, keeping the value out of the output. Check each value landed, and close each sub-issue whose steps are done.
6. **Merge.** Where a person merges: unless docs only, rerun `level.sh`, and on exit 3 repeat steps 2 and 4. Check that the PR's Merge Danger names each one-way door, then run `gh pr ready` if it is still a draft, and `wait-ci.sh` again when that started a workflow. Report the PR as ready, which ends the run.
   Else stop for each uncleared one-way door, in the diff or the PR body: merge writes its Door line, ending `(merge)`, and hold leaves the user's answer and PR comments as work left. Unless docs only, rerun `level.sh`: on exit 3, repeat steps 2 and 4. Then call the Skill tool with `merge`, and leave its Worktree and Return steps for last. Once merged, run [scripts/close-tickets.sh](scripts/close-tickets.sh). Done when the PR reads merged and its finished tickets are closed.
7. **Deploy.** The setup's Deploy line says what brings a merge to production. Where that is more than this merge, such as a release from another branch or a deploy a person starts, and it hasn't happened for the merge commit yet, end the run here: list the waiting criteria under Needs you, close and reopen nothing, and leave the branch and its worktree, so that `/dev-ship` after the release goes on from here. Else watch the deploy to its end, without a Deploy line through the workflow runs on the merge commit (`gh run list --commit <sha>`). When a person merged, then run [scripts/close-tickets.sh](scripts/close-tickets.sh), unless an earlier run of this landing reopened one of its tickets. Any failure can't continue; one the change caused is a failed criterion (step 8).
8. **Check live.** Read-only: the production URL answers 200, and each waiting criterion holds through the setup's Services or public pages. With no live app, such as a library, there is nothing to check here. A failed criterion reopens its ticket, and the report this PR closed above it (`gh issue reopen`), with a comment giving the evidence, and the next command is `/dev-build #<n>`. Done when each criterion passed, reopened its ticket or sits in the wizard.
9. **Close.**
   - An older spec with tickets: `spec.sh close '<spec>'` closes it once every sub-issue is closed. When one of its own criteria failed live, comment that on it and leave it open instead. Exit 3 lists the tickets left: the `ready-for-human` ones go under Needs you, with this step to run after them, and the next command is `/dev-build #<spec>` when any other waits for none of them.
   - An older spec with a `## Parts` checklist: tick the part this PR landed (`gh issue edit --body-file`), unless a criterion of it failed live, and close the spec when none is left, else name `/dev-spec #<n>`, which plans the next part.
   - A closed spec: delete the prototype branch it names, `git push origin --delete prototype/<name>`, unless another open issue names it. When an open spec was waiting for this one (`gh issue view <n> --json blocking`), comment on it what this landing leaves for it, and name `/dev-build #<that spec>` as the next command.
10. **Note**, only with Retro notes on in the setup. Also when the run stopped, add a `- **Landing:**` bullet to the PR's Review section (the body read and checked as steps 4 and 5 of [open-pr](../open-pr/SKILL.md) say, then `gh pr edit --body-file`) for each thing that went wrong or stopped it needlessly: what happened, and what would have caught it.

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

A run that ends on a PR for a person heads its report `🔎 Ready to merge: #<pr> "<title>", CI green at <sha>. Next: merge it, then /dev-ship`, with what the live check will look at. One that waits for a release heads it `⏳ Merged, not released: #<pr>. Next: /dev-ship once <what releases it>`. One that stopped before the merge heads it `⏸ Not landed: <why>. Next: <command>`, and one that stopped after it `⚠️ Merged, not live: <why>. Next: <command>`.

After any report, ask in one `AskUserQuestion` round which unanswered Open lines and faults this run noticed get an issue. One in another repo is asked about too, unless the setup's Others' issues line says unasked, or an open one covers it. End each line with its answer. After a run that found or made the PR merged, and isn't waiting for a release, do `merge`'s Worktree and Return steps ([merge](../merge/SKILL.md)), whoever merged it.
