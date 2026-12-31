# Writing the local testing guide

The guide, `docs/local-testing.md`, says how the project runs locally for checking a change. Every run reads it, so each line costs every future run. It has five sections:

- **Run**: how the working tree, uncommitted edits included, starts on ports and local data no other checkout shares, so a check never collides with the user's own dev server. Where the app has a production build that runs locally (a `preview` script), say how to build and start it: checks run there, since some defects show only in a build.
- **Personas**: each role and how it signs in, credentials as env var names unless the literal is committed in a seed, and how to save a signed-in session (a browser session, a token, a CLI profile) so a check skips the sign-in form.
- **Data**: the seed or reset command; how to arrange each persona's common states without clicking through screens; every store and outside service the app writes to, each local, a stand-in, or a test or staging service the guide allows, with accounts made for checks (a staging backend, a test bucket, a sign-in provider's test environment), and never production; and the **allowed hosts**, the outside hosts a page may call in a local run, written as the command that checks a session's requests against them.
- **Surfaces**: how to drive and observe each (the browser driver, the API client, the CLI), the signal that says a step finished, the devices or widths to check, and the accessibility audit to run, if any.
- **Gotchas**: what no config confesses, each opening on the surface it bites.

An entry earns its place when a check on an unrelated change can't read it off the repo, and leaving it out would cost a wrong verdict, a collision, a write that leaves the machine, or more than a few minutes. These stay out:

- what the app does (behaviour, wording, routes): the code says it, and the next feature changes it;
- what one check needed (a fixture, a selector);
- the state of the day (an outage);
- the tool, not the project (a driver flag that holds everywhere);
- history and reasons, unless the reason changes what a check does.

Each entry is one or two sentences: the command or the fact. A helper longer than a few lines is a script in the repo. Prove each entry by running it before you write it, and a Run or Data entry from a fresh checkout, where nothing left over can make it pass. Past about 15 KB, split the guide into a `docs/local-testing/` folder: a `README.md` index saying when to read each file, then one file per section or per surface. Point at the guide from `AGENTS.md` or `CLAUDE.md` where the repo has one.
