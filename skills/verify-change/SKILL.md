---
name: verify-change
description: Verify a finished change before it lands. Sweeps it for side effects, runs it on every surface, fixes stale docs, reviews the fixes and runs the tests.
disable-model-invocation: true
license: MIT
---

# Verify change

The phase between implementing a change and landing it. Each step fixes what it finds, a review reads those fixes, and the tests run on the result, so every line that lands has been reviewed and tested.

Every step decides on its own: fix what is clear-cut; on a **judgement call**, take the pick you would recommend and note the decision; leave **open** anything a revert can't undo (real data, an outside service, secrets, auth or permissions). Pass this to each skill below in its args, with: commit your fixes on top.

1. **Start.** Uncommitted edits belong to the change: commit them first. Note HEAD as the **start commit**, and the **base**: the merge-base with the branch the change merges into, the default branch unless the repo's agent instructions or the open PR name another. Write the **rules digest** against the base, as [rules-digest.md](../check-side-effects/rules-digest.md) says; every reviewer below reads it in place of the rule documents.
2. **Side effects.** Skip this step when the diff against the base touches at most 2 files and 50 lines, and none of auth, payments, data access, config or env. Otherwise call the Skill tool with `check-side-effects`, comparing against the base.
3. **Walk.** Call the Skill tool with `try-every-surface`, the scope being the diff against the base.
4. **Docs.** Search the repo's docs and agent instructions (`AGENTS.md`, `CLAUDE.md`, READMEs, `docs/`, ADRs, the glossary) for what the change renamed, removed or made behave differently. Correct each line it made wrong, and commit on top. A decision the change made that is hard to reverse, surprising without context and a real trade-off, where the repo keeps ADRs and has none for it, is open.
5. **Removed tests.** Run [scripts/removed-tests.sh](scripts/removed-tests.sh) `<base>`. For each test it lists, name the test that now covers its case or the behaviour the change meant to remove, and note that as a decision; restore the rest and commit. Done when every listed test is a decision or back.
6. **Review.** When start commit..HEAD holds commits, run `/code-review` on that range, with the rules digest as the Standards axis's list of standards. Fix each finding that has one clear fix, decide the judgement calls, and commit on top.
7. **Tests.** With everything committed, run the tests the change reaches since the base, and only those: with the command the repo's agent instructions or scripts give for a branch's tests, else the test runner's changed mode (`vitest --changed <base>`, `jest --changedSince=<base>`), else the test files that cover the changed code. Fix each failure, commit, and take that commit through step 6 before running again; one you can't fix is an open blocker. Done when the run passed on HEAD and its output shows tests ran, or you checked that no test reaches the changed code.
8. **Record.** Write `$(git rev-parse --git-dir)/verify-change.md`: HEAD, the base, a `Tests:` line (`passed` or `failed`, the command, how many ran), then one line each for what was fixed, each decision (its question, the pick, the other options), what is open, and what couldn't be checked.

Done when every step ran or was skipped by its own rule, and the record names the current HEAD.

End with the record's content, the decisions numbered so the user can say "change 2".
