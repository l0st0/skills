# Step 4: Review

Classifiers run on a cheaper model, and their mistakes cluster where a test looks like a smell but guards a boundary. Expect review to overturn a quarter of what it rereads. Hand the rereads to sub-agents on your own model, each given a group of items, the rubric and this step's rules. Reread, with the code under test open:

- every verdict other than keep under a sensitive path, and every disagreement;
- every wall-clock and real-time cut: confirm it waits on real time rather than a controlled clock, and check what its other assertions guard, since the timing may be the only low-signal part;
- every cut whose title or nearby comment names a bug, issue or incident;
- every cut mirror or smoke test, and every rewrite, against the rubric's rule for rewrites;
- every cut obsolete test: confirm the code it names is gone and nothing outside the repo still reaches that name;
- five cuts per remaining class, picked across packages; one wrong verdict there sends you through the whole class.

Flip each verdict you overturn and mark it **restored**, naming what the test guards. The deflakes and rewrites form the **fix list**, and every gap a verdict's reason names starts the **gap list**.

Then show the user this, and wait for their answer:

```
Cut N of T tests (P%): F files go whole, G are trimmed. Keep K, X of them on the fix list.

| Class | Cut |
|---|---|

| Package | Tests | Cut |
|---|---|---|

Restored in review: R — <what they guard, one line per group>
Fix list: <file › test — deflake or rewrite: what's wrong → the fix>, one per line
Samples: <two per class: file › test — reason>

Apply, or change something? Full list: <scratchpad>/verdicts.jsonl
```

Apply what the user changes: flip the verdicts of the tests or paths they name; when they change a class itself, edit the rubric and reclassify that class's tests. Skip the wait when the user said up front to apply without review.

Done when every verdict this step rereads is settled, and the user has approved the cut or said up front to apply without review.
