# Step 3: Classify

Split the test files holding the scope list's IDs into batches of about 1,500 lines, keeping each file whole. Each batch is one **classifier**: a fresh sub-agent on the cheapest model tier (Haiku, on Claude) at medium reasoning effort, since the rubric carries the judgement. A file under a sensitive path goes to two classifiers in different batches, so their verdicts are independent. Dispatch as many at once as the harness allows. Without sub-agents, classify each batch yourself, in turn, from the same brief.

A scope list of five IDs or fewer skips the batches: classify them yourself in one pass from the same brief, since a classifier reads whole files and the code under test whatever the count. Step 4 still rereads them.

Send each this brief, filled in and otherwise as written:

```
You are a test classifier. Read <scratchpad>/rubric.md. Then read each file below whole, and as much of the code each test exercises as you need to judge what its failure would catch.

Repo: <repo root>. Files:
<paths>

Test IDs, in the form your verdicts must use:
<these files' lines from scope.txt>

Judge only these IDs. The files' other tests are context.

Return one JSON line per test ID above, every one, and nothing else:
{"id": "<test ID>", "verdict": "cut|keep|deflake|rewrite", "class": "<rubric class>", "reason": "<what its failure would catch, or why nothing>", "fix": "<for deflake or rewrite: the change>"}
```

A return missing IDs, or naming IDs it wasn't given, sends the missing IDs to one fresh classifier; IDs still missing after that are keep. A test two classifiers judged is cut only when both say cut; a disagreement goes to review. Merge the verdicts into `<scratchpad>/verdicts.jsonl`, one line per ID.

Done when [scripts/check-cut.sh](../scripts/check-cut.sh) `classified <scope> <ids>`, given the IDs from `verdicts.jsonl` one per line, exits 0.
