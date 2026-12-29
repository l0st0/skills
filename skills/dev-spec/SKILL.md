---
name: dev-spec
description: "Settle a feature or fix with the user and write it as a spec, a GitHub issue /dev-build builds in one run; several only when a big change splits into pieces worth landing alone."
argument-hint: "[idea, or the issue to go on planning]"
disable-model-invocation: true
---

# /dev-spec

Settle what to build with the user, then write it down once. The **spec** is a GitHub issue that `/dev-build` builds whole, in one run, without the user or this conversation. No code changes here.

1. **Look.** The user describes what they want as fully as they can, so take all of it, and find the rest yourself: the code, docs, ADRs and issues it touches, the running app or live site, the analytics the setup (the `## Dev flow` section of the project's agent instructions) names when the answer is in how people use it, and the docs of an outside service. Send wide searches to subagents. Then say back in a few lines what you understood, and what you found that changes it.
   An issue number means go on with that spec, its comments and its Open questions. A **report**, an issue a user, a colleague or a tool filed about a problem, is never rewritten, since its reporter is answered through it, and neither is any other issue someone else wrote, unless it is a spec in this shape already or the user says to replace its text: its spec is an issue under it: the one already there, or a new one (`--parent <report>`).
2. **Decide.** The build runs without the user, so what matters is settled now. Ask what changes what people see or can do, what it costs, what happens to their data, or what is hard to undo later, and what the build will need that only the user has (a secret, an account, a text, the ticket key where the setup has a Ticket key line). Settle too, as a Decision, how each thing that needs a person before landing gets done, such as a mailbox, someone's consent or a check on a real phone, which needs an address the phone can open. For a step in an admin or console, look that it exists there, changing nothing. The most consequential first, a few related ones at a time with `AskUserQuestion`, each with your recommended answer and why. Everything smaller you pick yourself, for the user to see in the spec. Say so when the idea is bigger than it needs to be, or when something in the repo already does it. When a decision stays hard, suggest `/grill-with-docs`; when only seeing it would settle it, suggest `/ui-references` and then the `prototype` skill for a look, or `prototype` alone for a state model, each where it is installed. Done when no answer still missing would change what gets built.
   A change to logic is settled by example: inputs with the output each gives, the edge cases included. They go under Done when, and the build's tests take them.
   A new or redesigned screen is decided here, because the build follows the spec closely and what the spec leaves open comes out generic. Settle its sections in order, the existing components each is built from, the copy in every language, its empty, error and long states, and how it holds at the narrowest width.
3. **One spec, or several.** A small change is one. In a big one, look for pieces that can each be built, landed and useful alone, which a Goal joining two things with "and" often hides ("a shorter form and quicker work with photos"). When there are any, offer the user the split: each spec in a line, which ones need another landed first, and why, since the first piece ships sooner and pieces that touch different code can be built at the same time. Each is then a full spec of its own. A piece that means nothing until another is there belongs in the same spec, and work the Goal doesn't need is an issue of its own.
   Where the setup has Older specs on, an older spec keeps its shape: one with a `## Parts` checklist is planned a part at a time: its Decisions and Done when speak for the next unticked part alone.
4. **Save the files it names**, if any, since this conversation and its folders are gone after `/clear`. Fold a prototype's approved rounds into its pages, so no value is defined twice, and put each sketch, screenshot or drawing the user gave or picked in its `references/` folder, asking for the file when a pasted image has no path. Then [scripts/save-prototype.sh](scripts/save-prototype.sh) `<name> <folder>` pushes the folder to its own branch, `prototype/<name>`, apart from the repo's history, and prints the commit to name in the spec. Each save replaces what the branch holds, so in a later session start from a copy of it (`git archive`). Anything visual goes there, references without a prototype too, and the issue stays text. `/dev-ship` deletes the branch once no open spec names it.
5. **Write the spec** as a scratchpad draft in this shape, leaving out a heading with nothing under it. It says what and why, and leaves how to the builder: a value, a text or a layout the prototype holds is pointed to there, never copied. With several, each stands alone and names the prototype it uses: only a shared decision is written once, in the first, and named by the others (`as decided in #<n>`).

   ```markdown
   ## Goal
   <who gets what, and why now>
   <Ticket: the key, where the setup has a Ticket key line>

   ## Decisions
   - <each one the user made, its reason, and what they rejected>

   ### Picks
   - <each one you made for them, and its reason; the build may change it for a better one>

   ## Starting points
   - <at most ten, of what you found that a fresh session would search for: where the change goes, the screen or function to copy, the tests that cover it, a trap; `path`: what is there>

   ## Prototype
   <`prototype/<name>`, its commit and link, the version picked, and what to keep from it>

   ## References
   - `references/<file>` on the prototype's branch: <what it shows, and what to match or ignore in it>

   ## Done when
   - <what a person can see or a test can prove, one per line, each naming how to check it; for speed or quality, a number: today's value, the target, the command that measures it, and what must not change>

   ## Out of scope
   - <what this leaves alone>

   ## Open questions
   - <what nobody can answer yet, and what would answer it>
   ```

6. **Check and publish.** Have the draft read as [reader.md](reader.md) says, all of them together when there are several. Then create the issue, or update the one you were given, straight away: it is the spec's only home, and where the user reads it. Create several in build order, with `--blocked-by <n>` on each that needs another landed first or changes the same code. Give the issue's link, your picks and what the reader changed, ask what to correct, and make each correction on the issue. When a finding or a correction changes the prototype, save it again and put the new commit in each spec that names it.

**Unclear work** uses the same issue. It keeps the Open questions while you research or prototype them, over as many sessions as it takes, and each answer moves up into Decisions. The spec is ready when no open question touches what is built next.

**An ADR** is rare. Offer one, for the build to write where the repo keeps them, only for a decision that is hard to reverse, would surprise someone who knows the code, and beat a real alternative whose loss the code doesn't explain.

Done when the issue holds everything the build needs, the user has nothing left to correct, and what is built next has no open question. With several, give the link of each, and `/dev-build #<n> in a new worktree` for each after the first that waits for no other, to start now in a session of its own. Then ask whether to build it now, the first one when there are several. On a yes, read [dev-build](../dev-build/SKILL.md) and follow it here with that issue. Otherwise end with its link and `/dev-build #<n>`.
