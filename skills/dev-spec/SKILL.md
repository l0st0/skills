---
name: dev-spec
description: Settle a change with the user and write it as one GitHub issue a fresh session can build alone.
argument-hint: "[idea, or an issue number]"
disable-model-invocation: true
---

# /dev-spec

The **spec** is one GitHub issue that a fresh session builds without this conversation. No code changes here.

1. **Look.** Read the code, docs, ADRs and issues the idea touches. Say back in a few lines what you understood, and what you found that changes it.
2. **Decide.** Ask what the change covers first, then only what you can't find out and a wrong guess would hurt: what people see, what it costs, what happens to their data, each one-way door, what only the user has. Recommend an answer to each. Pick the rest yourself.
   Logic is settled by example inputs and outputs, a screen by its sections, copy, and empty, error and long states. When a decision stays hard, call the Skill tool with `grilling`, and when only seeing it would settle it, with `prototype`; without them, ask one question at a time, or build a throwaway page.

   Done when no answer still missing would change what gets built.
3. **Write** the issue, leaving out empty headings:

   ```markdown
   ## Goal
   <who gets what, and why now>
   ## Decisions
   - <the user's, with the reason and what lost; yours marked "pick", which the build may better>
   ## Starting points
   - <`path`, prototype branch or reference: what a fresh session would have to search for>
   ## Before landing
   - <what only a person can do: what, where, when>
   ## Done when
   - <what a person can see or a test can prove, and how to check it>
   ## Out of scope
   ## Open questions
   - <what nobody can answer yet, and what would answer it>
   ```

   Split it only when each piece is useful live on its own, with `--blocked-by` on one that waits for another. Someone else's report stays as they wrote it: the spec is a new issue under it (`--parent`). Attach each picture the user gave or picked, asking for the file when it has no path.
4. **Check.** A fresh subagent reads the draft against the code and reports what a builder would have to guess, what the code contradicts, what would break, and what can't be checked. Fix what holds up, and publish.

Done when the user has nothing to correct. Label the issue `ready` once nothing in it is left that only the user can answer, creating the label where it is missing. Give its link, your picks and `/dev-build #<n>`.
