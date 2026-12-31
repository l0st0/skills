---
name: dev-queue
description: List every open issue by what to type next, in order.
argument-hint: "[repos, what to put first or leave out]"
disable-model-invocation: true
---

# /dev-queue

Read every open issue of the project, or of each repo named, with its comments, leaving out those the Issues line of its `docs/dev-flow.md` names, and check each against the fresh base: a fix may have landed without closing it. With several repos, send one subagent per repo and print one block each. Change nothing until the user answers.

Print one block, most urgent first: what blocks others, then harm to people or their data, then what people gain. One plain line each, saying what changes for whom:

- **Build**: `/dev-build #<n>`, for a spec with no open question, or a fault whose right result is clear. Small faults in the same code or screen share a line, up to about seven.
- **Spec**: `/dev-spec #<n>`, and the question to decide.
- **Yours**: what only a person can do, and where.
- **In a PR**: what it waits for.
- **Close**: done (and released, where the Release line keeps issues open until then), replaced, or not worth it, with the proof.

Then ask in one round which to close, and do it.

Done when each open issue stands on one line.
