# Step 1: Baseline

From the agent instructions, manifests and CI config, find:

- each test runner in scope, the command CI runs it with, and how it lists test IDs without running them, or else where its JSON report names them;
- the **gate**: typecheck, lint, format check, and any dead-code tool;
- every file that names tests or test files by path: CI test lists, shard or timing files, package scripts, docs.

Then, on the tree as you found it, for each package in scope:

- write the **before list** to `<scratchpad>/before.txt`: one test ID per line in the runner's own format, prefixed with the package path when there are several. A table test (`it.each`) lists as one ID, and is cut or kept whole;
- write the **scope list** to `<scratchpad>/scope.txt`: the before list's IDs that are in scope, which for a package, directory or pattern is all of them;
- run the suite as CI does, recording test count, wall time and every failing test: the **baseline failures**;
- run the gate and record what fails;
- when the repo has a coverage command, run it and keep the per-file report.

Done when every package in scope has its before list, scope list, count, wall time, baseline failures and gate result, and every file that names tests by path is noted.
