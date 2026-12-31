---
name: dev-spec
description: Settle a change with the user and write it as one GitHub issue a fresh session can build alone.
argument-hint: "[idea, or an issue number]"
disable-model-invocation: true
---

# /dev-spec

The **spec** is one GitHub issue that a fresh session builds without this conversation. No code changes here.

1. **Look.** Read the project's `docs/dev-flow.md`, and the code, docs, ADRs and issues the idea touches. Say back in a few lines what you understood, and what you found that changes it.
2. **Decide** in detail, since the build runs without the user. Walk the change through as each kind of person who meets it, and as its data: every state, role, input and size; what happens when a step fails, is repeated, is left halfway or is done by two people at once; and what becomes of what people already have.
   Ask only what matters and you can't find out: what the change covers first, then what people see, what it costs, what happens to their data, each one-way door (what a revert can't undo once live), what only the user has. Recommend an answer to each. Settle the rest yourself, edge cases included.
   Logic is settled by example inputs and outputs, a screen by its sections, copy, and empty, error and long states. When a decision stays hard, call the Skill tool with `grilling`, and when only seeing it would settle it, with `prototype`; without them, ask one question at a time, or build a throwaway page.

   Done when each edge case has its answer, and no answer still missing would change what gets built.
3. **Write** the issue, leaving out empty headings:

   ```markdown
   ## Goal
   <who gets what, and why now>
   ## Decisions
   - <the user's, with the reason and what lost; yours marked "pick", which the build may better>
   ## Edge cases
   - <the case: what happens then>
   ## Starting points
   - <`path`, reference, or pushed prototype branch and what to match in it: what a fresh session would have to search for>
   ## Before landing
   - <what only a person can do: what, where, when>
   ## Done when
   - <what a person can see or a test can prove, and how to check it; and what must stay as it is>
   ## Out of scope
   ## Open questions
   - <what nobody can answer yet, and what would answer it>
   ```

   Split it only when each piece is useful live on its own, with `--blocked-by` on one that waits for another. The user's own issue becomes the spec in place; someone else's report stays as they wrote it, with the spec as a new issue under it (`--parent`). Attach each picture the user gave or picked, asking for the file when it has no path.
4. **Check.** A fresh subagent, told that the author missed something, reads the draft against the code and reports what a builder would have to guess, which edge case has no answer, what the code contradicts, what would break, and what can't be checked. Fix what holds up, and publish.
5. **Hand over** the issue's link and your picks, and ask what to correct.

Done when the user has nothing to correct and no open question changes what gets built. Then label the issue `ready`, creating the label where it is missing, and end with `/dev-build #<n>`.
