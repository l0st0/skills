---
name: try-every-surface
description: Run a finished change on every surface it touches and report what it actually does.
disable-model-invocation: true
license: MIT
---

# Try every surface

The last gate after code review: the diff was read, now the built thing runs. Walkers walk the cases; the rest is yours.

Every sub-agent you send for legwork, a walker or a search through the repo, runs one model tier below yours, when there is one: the judgement is in the cases, and walking and searching are legwork.

The run lasts as long as its longest **chain**, and most of that chain is your own turns, each one rereading your whole context. Work in **bursts**: the files, searches and commands one question needs go in one call. Start whatever runs long (a build, a database copy, a server boot, a walker) in the background the moment you know it's needed, and carry on with whatever doesn't need its answer while it runs.

Every file you change stays uncommitted for the user to review. Commit, push, open a PR or post only on a yes that names that action; a general "ok" approves none of them. Guide edits go in a commit of their own.

Read each step's file when you reach it, so later steps stay out of your context until you need them; where steps overlap, the step says when to read the next one early.

## 1. Derive the cases

Take the first input that exists:

1. what the user passed: a spec, ticket, PR or sentence
2. a spec or ticket referenced from the branch's commits
3. the branch's PR
4. the **diff** of the branch against the default branch, uncommitted edits included

With no input, ask what to test. The user's words set the scope, so a spec found on the branch supplies expecteds only for what they named.

When the change alters no runtime behaviour (docs, types, tests, or config with no runtime effect; a change to app source always has some), report `Nothing to walk: <why>.` and stop. Otherwise, once the input shows which surfaces the change touches, start their target in the background the way [steps/target.md](steps/target.md) says, and derive the cases while it comes up, following [steps/cases.md](steps/cases.md) to its Done when.

## 2. Prepare the target

Follow [steps/target.md](steps/target.md) to its Done when. Dispatch a batch (step 3) as soon as target.md's Done when holds for that batch's cases, and prepare the rest while it walks.

## 3. Dispatch the walkers

Follow [steps/dispatch.md](steps/dispatch.md) to its Done when.

## 4. Check what came back

Read [steps/check.md](steps/check.md) before the first walker returns. Check each walker's return as it lands, while the rest still walk, and follow the file to its Done when.

## 5. Report

Follow [steps/report.md](steps/report.md) to its Done when.

When the user asks about a numbered entry, answer from the details file.

After the report, re-walk a case or fix the change only on the user's go-ahead, and report a re-walk only from its walker's return.
