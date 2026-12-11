---
name: try-every-surface
description: Run a change in the app and check it where people meet it, on screens, API and CLI, then fix what is safely fixable. Use when a change needs checking in the running app, or a skill such as verify-change asks for a walk.
license: MIT
---

# Try every surface

Run the change and look at it the way the people who use it will, then fix what is broken. The tests and type checks already ran; this is the check they can't make: what the running app shows.

## 1. Scope

The scope is what the user named; otherwise it is the **diff**: the branch against its merge-base with the default branch, uncommitted edits included. A spec or ticket in the conversation says what the change was meant to do.

When the diff changes no runtime behaviour (docs, types or tests only), say so in one line and stop.

Done when you have listed each **surface** the scope reaches: a screen, an endpoint, a command, a job.

## 2. Run the app

Read the repo's local testing guide: `docs/local-testing.md`, or the `README.md` of a `docs/local-testing/` folder and the files it points you to. With no guide, use a run recipe the repo keeps (`.claude/skills/run-*/`, `.claude/skills/verify/`), else its `package.json` scripts and README. Start the app from the working tree, on ports of your own, and leave any server already running alone.

A run writes only to local stores or stand-ins. A target that would write to production or an outside service, or a page that calls a host outside the guide's allowed hosts, stops the run: tell the user what called where.

What only the user knows, such as a test account or a secret, ask for. When something cost you real time to work out (a sign-in, a seed, a port, a gotcha), add it to the guide the way [local-testing-guide.md](local-testing-guide.md) says, and correct any entry that proved wrong.

Done when every surface in the scope answers, signed in as whoever uses it.

## 3. Walk

Reach each surface the way its user does: click what a person clicks, call the API or CLI as a developer would. Arrange the data it needs to show anything first, since an empty list proves nothing. Read what it shows as text (the DOM, the response, the output), and look at a screenshot to judge how it looks.

On a screen, check that it:

- **works**: the change does what it set out to, and every control, link and way back or out goes where it says;
- **reads right**: no typos, placeholder text, raw keys (`form.error.required`), `undefined`, `NaN` or `[object Object]`, and no wording that contradicts what happens;
- **fits**: nothing overflows, clips or overlaps, on the guide's first device and at phone width;
- **handles its states**: empty, loading, error, and long or odd input (a 200-character name, an emoji, markup);
- **stays quiet**: no console errors or failed requests the change causes;
- passes the accessibility audit the guide names, when it names one.

On an API or CLI, check the intended path and empty, invalid and error input: the status, the shape and the message each make sense.

A page that loads is no pass; a pass is what the surface showed matching what the change meant.

**A big scope**, such as a whole spec, splits by area: a screen, a flow, the API. Send up to 4 sub-agents at once, one model tier below yours, each with its area, how to reach the running app and sign in, and this section. They change no code and report each finding with where it shows, the steps to see it and what it showed. You fix.

Done when every surface in the scope was walked, or is noted as not checked with why.

## 4. Fix

Sort each finding:

- **Safe fix**: one obvious fix, inside the code the change touched. Make it.
- **Judgement call**: two sound fixes, a wording to choose, a fix outside the change, or a bug that predates it. Take the pick you would recommend, make it, and note the decision.
- **Open**: anything a revert can't undo (real data, an outside service, secrets, auth or permissions). Leave it unfixed.

Recheck each fix on its surface; one that still fails after a second try is open. A logic fix gets a test where the repo already tests that layer and the bug could come back. Then run the repo's quick check (its `check:changed`, else its tests and type check).

Commit the fixes on top, in one commit, when the change is committed, and leave them uncommitted with it when it isn't. Push nothing.

Done when every finding is fixed, decided or open, and the repo's check passes.

## 5. Finish

Stop every server and browser session you started. End with what you fixed; each decision as its question, your pick and the other options, numbered so the user can say "change 2"; what is open; and what you couldn't check and why.
