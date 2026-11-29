# Step 6: Verify

- **List**: write the after list with the same command as the before list, then run [scripts/check-cut.sh](../scripts/check-cut.sh) `applied <before> <after> <cut>`. Fix what it reports until it exits 0.
- **Gate**: fails only where the baseline failed.
- **Suite**: run it as in step 1. A failure outside the baseline failures is a kept test the cut broke, usually through a helper or setup it shared, or an order dependency the cut exposed. Fix its cause and keep the test.
- **Coverage**, when step 1 measured it: a production line covered before and not after lost its guard. Reread the cuts that exercised it, restore each one that guards behaviour a Keep class names, and rerun.
- **Planted bugs**: coverage shows a line still runs, not that a kept test turns red when it breaks. For each cut test that ran code a Keep class names, find what it asserts that no kept test asserts, and plant a bug in behaviour a Keep class names that only that assertion would catch (read only the first item, flip a comparison, drop a check, skip a write), one at a time. Run the suite with and without the cut, each in its own worktree. A bug is **guarded** when the new suite turns red on it or the gate fails on it. A bug the old suite catches and the new one leaves unguarded: restore the cut test that caught it. A bug that leaves both suites green and passes the gate joins the gap list. Revert every planted bug before going on.

Done when the list check exits 0, the gate and suite fail only where the baseline did, every coverage loss is restored or named in the report with why it can go, every planted bug the old suite caught is guarded, and every planted bug is reverted.
