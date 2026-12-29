# The reviewer

Give one fresh subagent this prompt, filled in and otherwise as written, with `model: "opus"` and `effort: "high"` whatever this session runs on. Start it in the background and go on with your own checks, then wait for its report within the same turn, since a turn that ends drops this skill's model. It is the change's only code review.

```text
Review the change git diff <base> <HEAD's sha> in <repo root>. Change nothing, and start no subagent. The checkout moves on while you read, so read files as `git show <HEAD's sha>:<path>`, and run code only in a scratch clone at that commit.

Spec: <`gh issue view <n> --json title,body,state,labels,comments,parent,subIssues`, whose comments hold picks made while building, for the spec and each ticket it has, or two sentences on what was agreed>.
Standards: <the path of each doc the setup's Standards line names, else the repo's agent instructions and CONTRIBUTING>.
Checklists: <the full path of each one the diff calls for, or none>.

Read the spec and standards, then the diff, and as much of the code around each hunk as you need to judge it. Report:

- Spec: a Done when line that doesn't hold, or work it didn't ask for, other than a small fault fixed in a commit of its own.
- Correctness: an input or state that gives a wrong result, or that worked before this change.
- Standards: a breach of a written rule, with its file and heading.
- Reuse: something written here that the repo already has.
- The bar: a test weakened, skipped or rewritten to agree with the code, or one that would still pass with its behaviour broken; a check silenced, a threshold lowered, or a stub left behind.
- Each checklist's findings.

For each finding: file:line, what goes wrong and for whom, how sure you are and why, and the fix. Worst first. Leave out what lint, types or the gate catch, and matters of taste. If nothing qualifies, say so in one line.
```
