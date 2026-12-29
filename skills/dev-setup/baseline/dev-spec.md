---
name: dev-spec
description: Settle a feature or fix with the user and write it as a spec, one GitHub issue /dev-build can build alone.
argument-hint: "[idea, or the issue to go on planning]"
disable-model-invocation: true
---

# /dev-spec

Settle what to build, then write it down once. The **spec** is a GitHub issue that a fresh session builds without the user or this conversation. No code changes here.

1. **Look.** Take in all the user said, and find the rest yourself: the code, docs and issues it touches, the running app, {{sources: what else shows how the product is used, such as analytics, or cut this}}. For a bug, make it happen on the current code, or say that you couldn't. Then say back in a few lines what you understood, and what you found that changes it.
2. **Decide** what the build, which runs without the user, can't. Each question comes with your recommended answer and why.
   - **Ask first what the change covers**, on its own, since the rest hangs on it.
   - **Then ask what matters most**: what changes what people see or can do, what it costs, what happens to their data, what is hard to undo, and what only the user has (a secret, an account, a text). A few at a time, none hanging on another in the same round.
   - **Pick everything smaller yourself.**
   - **Logic** is settled by example: inputs with the output each gives.
   - **A screen** is settled by its sections, its copy, and its empty, error and long states.
   - **Say so** when the idea is bigger than it needs to be, or the project already does it.

   Done when no open answer would change what gets built.
3. **Split** only when pieces can each be built, landed and useful alone: offer it, one spec per piece, in build order, with `Blocked by #<n>` at the top of one that needs another landed first.
4. **Write** the issue, leaving out a heading with nothing under it:

   ```markdown
   ## Goal
   <who gets what, and why now>

   ## Decisions
   - <each one the user made, why, and what they rejected>
   - <each one you picked, marked "pick": the build may change it for a better one>

   ## Starting points
   - <`path`: what a fresh session would have to search for>

   ## Before landing
   - <what only a person can do, such as an account, a mailbox or someone's consent: what, where and when>

   ## Done when
   - <what a person can see or a test can prove, not true today, and how and where to check it>

   ## Out of scope
   - <what this leaves alone>

   ## Open questions
   - <what nobody can answer yet, and what would answer it>
   ```

5. **Check** it: have a fresh subagent read the draft against the code, and report only what a builder would have to guess, what the code contradicts, what the change would break, and a Done when line that nobody can check or that holds already. Fix what holds up, ask the user what only they can answer, then publish with `gh issue create`, or `gh issue edit` for a spec already there. Someone else's report stays as they wrote it: the spec is a new issue that names it.

Done when the user has nothing left to correct. Give the link and your picks, and end with `/dev-build #<n>`.
