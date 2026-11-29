# Step 7: Report

Write the details to `<scratchpad>/prune-tests-<run id>.md`, the run id being the short commit hash and the time (`a1b2c3d-1432`): every cut grouped by file with class and reason, every restored test, the fix list, the gap list, the planted bugs and which tests turned red on each, and the after numbers per package.

Then report exactly this, which doubles as the PR body:

```
Cut N of T tests (P%): F test files deleted, G trimmed. Summed test time S → S′ (−X%).

| Package | Tests before → after | Wall time before → after |
|---|---|---|
| **total** | | |

### How the tests were picked
- Cut: <cut classes>. Keep: <keep classes>.
- <classifier passes: model, batches, which files got two passes, disagreements>
- Review restored R: <what they guard>

### Fix list
- `<file › test>` — <deflake or rewrite>: <what's wrong> → <the fix>
- <the share of the remaining test time these tests hold, when it is most of it>

### Gaps
- <behaviour no test guards, before or after the cut: what could break unnoticed>

### Follow-on cleanup
- <helpers, fixtures, exports, CI lists, scripts, docs; production code left unused, by name>

### Verification
- Test list: after = before − cut, exactly.
- Gate: <passes, or fails only as on the baseline: what>
- Suite: <passes, or each failure and that it is a baseline failure>
- Coverage: <losses accepted and why, or not measured>
- Planted bugs: <P planted, B guarded by the new suite, G by the gate, R restored; every one the old suite caught is guarded>

Details: <path>
```

Leave out empty sections. End with one line offering to commit and open a PR with this body, and, when the fix list is not empty, one offering to work through it.
