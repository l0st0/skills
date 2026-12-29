# Walk

Run the change and look at it the way the people who use it will. Tests and types can't show this: what the running app shows.

## Set up

List the **surfaces** the diff reaches: each screen, endpoint, command or job, a screen with each width the guide names and each theme. Read the repo's local testing guide (`docs/local-testing.md`, or the `README.md` in `docs/local-testing/` and only the files it names for those surfaces), then start the app, its production build where one runs locally, seed and sign in as it says. With no guide, find these in the manifest's scripts and the README, and write down what you proved as [local-testing-guide.md](local-testing-guide.md) says.

Every write goes to local data, a stand-in, or a test or staging service the guide's Data section allows, so before the first one, read in the app's config where its database and outside services point. A write that would reach production or any other shared system, or a page that calls a host that section doesn't allow, stops the walk: record it as an open blocker, with what called where.

## Look

Reach each surface the way its user does, with data on it, since an empty list proves nothing. A pass is the surface showing what the change meant, not a page that loads.

Drive the browser as the guide's Surfaces section says. With none to drive, note each screen as not checked. With `agent-browser`, send commands together: every one up to the next output you need to read goes in a single `agent-browser <flags> batch --bail`, as a JSON array of commands on stdin (`[["open", "<url>"], ["wait", "h1"], ["screenshot", "<file>"]]`). A sweep over pages, widths and themes is one batch. Each separate call starts a new process, and that takes most of a sweep's time.

Look at each changed screen in pictures, at every width and in every theme on your list, since its text can't show a weak layout. An email is a screen too, read at phone width. Check that the screen:

- **looks finished**: spacing, alignment and hierarchy hold up beside the repo's best screens;
- **works**: the change does its job, and the controls and links it touched go where they say. Open each popup, menu and viewer on the screen, tab through them, and leave the page and come Back;
- **reads right**: no placeholder, raw key, `undefined` or `[object Object]`, and no wording that contradicts what happens;
- **fits**: nothing overflows, clips, overlaps or wraps onto a line of its own, in the longest language and with the longest data (a date range, a long name) too, and on every page a shared part (header, footer) changed;
- **handles its states**: the empty, loading, error and long-input states the change can reach;
- **stays quiet**: no console error or failed request the change causes.

An endpoint or a command also answers empty, invalid and failing input with the right status, shape and message.

Walk a big spec by its user journeys, start to finish across its screens, rather than screen by screen.

## Second look

Only for a new or redesigned screen that no design reviewer, such as `impeccable-finish-reviewer`, has looked at yet. Start it with the screen's first screenshots, before any fix, so its findings share the review's rebuild and CI run. Save those to files, then give one fresh subagent, with `model: "opus"` whatever this session runs on, their paths, the spec's References (from its `prototype/` branch: `git fetch origin <branch>`, then `git archive <commit> references | tar -x -C <folder>`), the repo's `DESIGN.md`, if any, and one sentence on who uses the screen and for what. Ask it to change nothing and to name, worst first, what looks unfinished, crowded, misaligned or hard to read, and what departs from the references or `DESIGN.md`. Start it in the background and walk on, then wait for its report within the same turn. Fix what holds up.

## Fix

Fix, decide or leave open each finding as SKILL.md says. Its step 4 rechecks the fixes, on one rebuild with the review's. A logic bug a test could have caught gets that test.

When something about running the app cost you real time (a sign-in, a seed, a port), add it to the guide as [local-testing-guide.md](local-testing-guide.md) says, and correct an entry that proved wrong.

Done when everything on the list was checked or is noted as not checked with why, the second look has reported, and every page called only allowed hosts, by the guide's check where it has one. Stop the servers and browser sessions you started after the last recheck.
