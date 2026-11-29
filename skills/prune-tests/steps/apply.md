# Step 5: Apply

Write the cut IDs to `<scratchpad>/cut.txt`, one per line. Delete each cut test by matching its describe chain and title; past a few dozen edits, script it over the language's syntax tree rather than editing by hand. A suite may be titled by a function (`describe(parseUrl, …)`), which the runner names by that function's name. Removing a file's first statement keeps the comments above it: they are the file's header, such as a test-environment pragma. Step 6 catches a miss either way.

Then remove what only the cut tests used:

- blocks and files left with no tests;
- imports, helpers, fixtures, mocks and fixture files. Delete obsolete snapshot entries by hand, since updating snapshots would also accept changed output;
- paths to deleted files in CI test lists, shard or timing files, package scripts and docs, and any package script left with no tests. A package left with no tests also loses its entry in the runner's project list and the dev dependencies only its tests used;
- production code only the cut tests used: when the gate's dead-code tool flags it, un-export it, or delete it when nothing calls it. Without such a tool, list it in the report and leave it.

Production code changes only as the last bullet says.

Done when every cut test is gone and nothing remains that only cut tests used.
