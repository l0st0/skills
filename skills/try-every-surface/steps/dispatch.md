# Dispatch the walkers

Pick a **run id**, the short commit hash and the time (`a1b2c3d-1432`). Walkers tag their records with it, which keeps their data apart and lets cleanup find it. `<scratchpad>` is a directory outside the repo: your session's scratch directory if it has one, else a fresh temp directory.

Group the cases by persona; cases without one go to system walkers. Cut each group into batches of at most four cases, fewer where a Surfaces limit among them is tighter: a walker's context grows with every case it walks, so its cost grows faster than its batch. Walkers sharing data overwrite each other, so give each batch records of its own under its tag, arranged in its given, and an account of its own, in a session of its own, where its cases change state the whole account shares (its settings, its profile); where Personas signs in only one account, those batches walk one after another. Order a batch so each case starts, where it can, from the state the one before it leaves. Put a case whose before is another's (`as C2`) after that case in its batch where they share a persona; otherwise write the path of that case's audit, `<scratchpad>/<its walker>/screens/C2-a11y-before.json`, into its before line. Give a case whose walk runs an irreversible write on shared data (a migration, a one-time script run with `--apply`, a backfill) its own copy of the database, made before any walker starts the way the guide's Data says, and named in its given. Pass Personas' agent-browser namespace first on every agent-browser command, here and in each brief, since a session saved in one namespace is invisible from another. Sign each persona, and each batch's own account, in once before dispatch the way the guide's Personas says, on the baseline too where a batch has a before: for a browser, its sign-in command run from each worktree into the named session that worktree's `session id` gives, so the two never share one. Then open Personas' check page in each saved session: a URL ending on the sign-in page means the session expired, so run the sign-in command again and recheck. Run Data's hosts check on each session then, before its browser closes and its request log empties. A walker starts its own browser from that save with `--namespace <the namespace> --session <walker name> --restore <the persona's session> --restore-save never`, so walkers of one persona neither drive one browser nor write over its save; a case about signing in starts signed out.

Each batch is one walker.

Open the dispatch message on `N cases across M personas, W walkers.`, then one line per case, `C1 · persona · surface — what it walks`. Givens, expecteds and sources stay in the briefs. Dispatch as many walkers at once as every surface holds, and start each queued walker as one finishes. A surface that holds one walker at a time chains its batches end to end: give those batches only the cases that need that surface, and start them first. Give a case that waits on something no given can arrange away (a model's reply, a simulator boot, a build) a walker of its own, and start it first too. Send each this brief, filled in and otherwise as written:

```
You are <walker name>, walking as <persona>, starting signed in from <the saved session and how to load it, or: signed out>. The run id is <run id>; your scratch directory is <scratchpad>/<walker name>/. <Where a case has a before: The baseline runs at <where to reach it: a URL, a device, a binary>, starting signed in from <its saved session, or: signed out>.>

Before the first case, read <the absolute path of this skill's walker.md> for how to walk and return, and <the guide files holding these cases' surfaces, its Data and its Gotchas>.

Cases — entry point, given, steps, expected:
<cases>
```

A return counts only with one line per case in the forms [walker.md](../walker.md) sets. Send a batch whose return lacks them to one fresh walker; when that one's lacks them too, its cases are unreached, blocked by the walker.

Done when every case has one **verdict**: pass, fail or unreached.
