# Tips

What goes wrong in some projects and not in others. A tip is for a project only when its **Applies when** holds there, checked in the project itself. Then its **Do** goes into the step it names, in that skill's words and with the project's own commands. The rest of the list stays here.

## Only CI scans for secrets

- **Applies when:** a CI workflow runs a secret scanner, such as gitleaks or trufflehog, and neither the check command nor a git hook does.
- **Goes wrong:** a made-up key in a test, a public token that moved to another file, or a deleted ignore entry passes every local check and turns CI red after the push.
- **Do:** run the scanner with CI's own arguments before the first push, and before deleting an ignore entry. Give test keys an obviously fake, repetitive value.
- **Used in:** build, the checks before a commit.

## Deploys watch a list of paths

- **Applies when:** the repo holds several packages, and a deploy starts only for changes to listed paths, in a workflow's `paths:` or in the host's build settings.
- **Goes wrong:** a shared package that isn't on the list changes, nothing deploys, and nothing says so.
- **Do:** when the change adds a shared package, or a new use of one, compare what each app depends on with its list, and add what is missing before the merge. After it, check that each app that uses the package deployed.
- **Used in:** verify, the review; ship, the deploy.

## Several worktrees run the app

- **Applies when:** work happens in git worktrees, and the app runs on a fixed port or a local database named in an env file.
- **Goes wrong:** another checkout's server answers on that port, so the wrong code gets checked, or a migration in one checkout breaks the other's data.
- **Do:** give each worktree its own port and database in its untracked env file, have the server fail on a taken port, and check that what answers runs from this checkout.
- **Used in:** build, the new worktree; verify, running the app.

## A local build can carry production's keys

- **Applies when:** the build loads production values, such as from `.env.production`, or puts public keys or service addresses into the client bundle, and checks run that build locally.
- **Goes wrong:** the page looks local while it writes to production's analytics, error reports or API.
- **Do:** build for local checks without those keys, or with a stand-in. After the first page loads, list the hosts it called: one that is neither local nor meant for tests stops the check.
- **Used in:** build, before the first run; verify, running the app.

## SQLite rebuilds a table to change it

- **Applies when:** the project has migrations for SQLite or a hosted form of it, such as Cloudflare D1 or Turso, with foreign keys that cascade or set null.
- **Goes wrong:** many changes are made by copying a table, dropping the old one and renaming the copy. `PRAGMA foreign_keys=OFF` does nothing inside a transaction, so the drop can delete or blank the rows that point to that table.
- **Do:** read each generated migration for a dropped table that others point to. Run it on a copy with rows in both, and compare the counts before and after. Where rows go missing, set them aside first and put them back after.
- **Used in:** build, writing a migration; verify, the review.

## Cloudflare fills in a missing resource

- **Applies when:** the project deploys to Cloudflare Workers with database, KV or bucket bindings, and the change touches that config, the framework's Cloudflare adapter or the deploy command.
- **Goes wrong:** where the deploy tool creates resources by itself, a binding that lost its ID gets a new, empty one, and the deploy still succeeds.
- **Do:** check that each binding in the built config, not only in the source, names its existing resource. An adapter can add one nobody wrote.
- **Used in:** verify, the review; ship, before the merge.

## A skill's permission has a wildcard before the script

- **Applies when:** a skill's `allowed-tools` has a `Bash` rule with a `*` before the end, such as `Bash(*/scripts/merge.sh *)` or `Bash(bash */scripts/*)`.
- **Goes wrong:** the `*` matches any text, so `sh -c '<anything>' x/scripts/merge.sh 1` matches the first rule and, outside auto mode, runs without a question until the user's next message.
- **Do:** start the rule with the script's own path, `Bash("${CLAUDE_SKILL_DIR}/scripts/merge.sh" *)`. Claude Code fills the variable in, in the rule and in the skill's text. Write the command in the text exactly as in the rule, quotes included, or it doesn't match.
- **Used in:** any skill that runs its own scripts.
