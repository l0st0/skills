---
name: dev-improve
description: Look back over recent work for corrections and failures that keep coming back, and propose edits to this project's own skills.
argument-hint: "[what to improve, or how far back; defaults to since the skills last changed]"
disable-model-invocation: true
---

# /dev-improve

These skills belong to the people who use them. This turns what went wrong lately into a few exact edits, made only on a yes.

1. **Gather.** With something to improve in `$ARGUMENTS`, start from that. Else look back to the last change to the skill files, at:
   - what the user corrected, repeated or undid in past sessions of this project, its worktrees' included ({{sessions: where the agent keeps them, such as `~/.claude/projects/<the project's path with dashes>/*.jsonl`}}; search for the user's messages rather than reading whole files);
   - merged PRs: review comments, Verified sections, fixes pushed after a review, and later PRs that fixed or reverted them;
   - failed CI runs and deploys.
2. **Find the patterns.** Group them by the mistake underneath. Keep one that came up twice, or once at real cost, such as a bug that reached users. Drop the rest: a rule for every slip makes the skills worse.
3. **Place** each one where it works best. A check, a test or a safer default beats a sentence. A fact about the project goes in its docs. A step the flow lacks, or one nobody needs, is an edit to the skill that let it happen.
4. **Propose** at most five, the most useful first, each with its evidence and the exact edit. Replace or cut a sentence before you add one. Cutting a step that never caught anything counts as an improvement. Ask which to make.
5. **Edit** the picked ones, and commit them with the [commit](../commit/SKILL.md) skill where the skills live in a repo.

Done when each picked edit is in and the skills read as one piece, with no rule said twice. With no pattern found, say so and change nothing.
