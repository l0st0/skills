# Writing the local testing guide

Every run reads the guide and every walker reads its Data, Gotchas and the files for its surfaces, so each line costs every future run. Entries say how to run or observe the app, in exactly these five sections:

- **Run** — how the working tree, uncommitted edits included, gets onto the target and starts there, on ports, devices or simulators, build output and app data no other session shares, so walkers, the baseline (the merge-base run beside the target) and the user's own dev server never collide.
- **Personas** — each role and how it signs in, credentials as env var names unless the literal is already committed in a seed. When agents can't read the env file, say how a walker signs in without it: an emailed code, or a disposable login with a password it sets itself. Say how to sign an account in once and save the session for a walker to load (a driver's state file, a token, a CLI profile).
- **Data** — the seed or reset command, how to **arrange** each persona's common states without the surface (a seed scenario, a script, a query), how to move a record's time (a timestamp to shift, an expiry setting to shorten), how walkers keep records apart, how to copy the database for a walker of its own, and every store and external service the target writes to.
- **Surfaces** — how a walker drives and observes each, runs several steps in one call, and waits on its **settle** signal (the one condition that says a step finished: a hydration marker, a spinner gone, a prompt back), how many walkers it holds at once and, once a run has shown it, how many cases one walker gets through on it; for a surface with screens, how a walker captures one as a text snapshot and a screenshot at a fixed size with motion settled, and diffs each against a baseline capture; a third-party service through a local stand-in, or else a request spy.
- **Gotchas** — what no config confesses, each opening on the surface it bites (`**Browser**:`) unless it bites every walker, since a walker reads only its own surfaces' gotchas.

An entry earns its place when a walker on an unrelated change can't read it off the repo, and leaving it out would cost that walker a wrong verdict, a collision, a write that leaves the machine, or more than a few minutes. These fail that test and stay out:

- **What the app does**: a screen's or an endpoint's behaviour, a message's wording, the fields a form or a request demands, the route or endpoint list. The code and the surface say it, and the next feature changes it.
- **What one walk needed**: a fixture, a workaround, a selector or a request body for one feature. It goes in that run's details file.
- **The state of the day**: an outage, a failing staging endpoint, anything dated "as of". It goes in the report as a blocker; only a dependency it revealed, which the guide was missing, goes in.
- **The tool, not the project**: shell quoting, a driver or simulator flag, a command the OS lacks. It holds on every project, so it belongs to the tool's own docs.
- **History and reasons**: when an entry was proven, which PR moved it, why it is so. Keep a reason only when it changes what the walker does.

Each entry is one or two sentences: the command or the fact. A helper longer than a few lines is a script in the repo the guide names. Past about 15 KB, split the guide into a `docs/local-testing/` folder: a `README.md` index saying when to read each file, one file each for Run, Personas and Data, and one per surface holding its Surfaces entry and its Gotchas; gotchas that bite every walker go in Data.

Sweep the repo for facts, then settle each open decision with the user in rounds — one question per decision, each with your recommendation. Setup changes config, env and scripts; secrets stay out of tracked files. Prove every entry by running it, write the guide, and point at it from `CLAUDE.md` or `AGENTS.md` where one exists.

Done when every section is written, and every entry was proven by running it and passes the test above.
