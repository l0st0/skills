---
name: prune-tests
description: Cut the low-signal tests from a suite so CI runs faster and flakes less, keeping every test that guards real behaviour.
disable-model-invocation: true
license: MIT
---

# Prune tests

A suite grows until much of it guards nothing: tests that no real bug turns red, or that only bugs the gate already catches do. They cost CI minutes and flakes. This pass cuts them by [rubric.md](rubric.md) and keeps every test that guards real behaviour.

Every file you change stays uncommitted for the user to review. Commit, push or open a PR only on a yes that names that action.

`<scratchpad>` is a directory outside the repo: your session's scratch directory if it has one, else a fresh temp directory. The run's lists and details live there.

Read each step's file when you reach it, so later steps stay out of your context until you need them.

## 1. Baseline

The **scope** is what the user named (a package, a directory, a pattern, or a **change** since a fixed point: a branch, tag or commit), else every test in the repo.

For a change, the diff is `git diff $(git merge-base <fixed point> HEAD)` plus untracked files, and the scope is the tests it adds or whose body it edits. The other tests in those files stay as they are. When the diff adds or edits no test, there is nothing to prune: say so and stop.

Then follow [steps/baseline.md](steps/baseline.md) to its Done when.

## 2. Rubric

Copy [rubric.md](rubric.md) to `<scratchpad>/rubric.md` and fill its **Repo keeps**: every test the repo's docs, agent instructions or comments name as a guard (a performance budget, an upgrade guard, a patched dependency), with where it says so.

List the **sensitive paths**: the files and directories holding authentication, authorization, tenancy, money, persistence, migrations and concurrency.

Done when every documented guard you found is under Repo keeps, and the sensitive paths are listed or noted as none.

## 3. Classify

Follow [steps/classify.md](steps/classify.md) to its Done when.

## 4. Review

Follow [steps/review.md](steps/review.md) to its Done when, which includes the user's approval of the cut.

## 5. Apply

Follow [steps/apply.md](steps/apply.md) to its Done when.

## 6. Verify

Follow [steps/verify.md](steps/verify.md) to its Done when.

## 7. Report

Follow [steps/report.md](steps/report.md) to its Done when.

## 8. Fix on request

Work through the fix list only when the user asks. Change each test as its entry says, break the behaviour it guards, watch the test go red, and revert the break. Then rerun step 6 ([steps/verify.md](steps/verify.md)) and update the report's numbers.

Done when every changed test went red on its break and passes after the revert, and step 6's criteria hold again.
