# Tips

What goes wrong in some projects and not in others. A tip is for a project only when its **Applies when** holds there, checked in the project itself. Then its **Do** goes into the `docs/dev-flow.md` line or the doc it belongs to, with the project's own commands. **Used in** says which step it helps.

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

## Scripts drive the app

- **Applies when:** agents check the app through scripts that drive a browser, a simulator or a terminal.
- **Goes wrong:** each step ends in a fixed sleep, and a loop over widths, themes or states starts before its script has worked once. Most of the check is then waiting, and a loop with a mistake in it runs twice.
- **Do:** name in the local testing guide what shows that a slow screen is ready, such as a text or an element, and have checks wait for that. Run one combination first, and the rest once its output is right.
- **Used in:** verify, running the app.

## Tests stay green with their subject broken

- **Applies when:** a mutation testing tool exists for the project's test runner, such as Stryker for Vitest or Jest, and neither a check nor a doc has it run.
- **Goes wrong:** tests pass with a condition flipped or a guard removed, and only a user finds out. A tool that runs one of several test configs can run no mutants in the code the others test, and still exit clean.
- **Do:** once the change is committed, mutation-test only the code it changed, through every test config that reaches it, and see in the output that mutants ran. Each mutant that no config's tests caught gets a test, or is seen to change nothing a caller observes. Where no tool is installed, offer one before you write this down, and leave the tip out on a no.
- **Used in:** build, rereading the diff.

## The app saves while the person goes on

- **Applies when:** code auto-saves, retries or queues writes while the person keeps working.
- **Goes wrong:** example tests play the orders their author thought of, and what was entered is lost without a word in another, such as leaving the page before the save lands.
- **Do:** add a property test that plays the person's acts and the server's answers in random order and checks, once every answer is in, that what was entered last is stored or the person is told. See it go red on a fault you plant. Turn each failing order it finds into an example test, since a rare one turns up only in some runs. Where no property testing library is installed, such as fast-check, offer one before you write this down, and leave the tip out on a no.
- **Used in:** build, writing the tests.

## A pattern that is slow on crafted text

- **Applies when:** server code runs regular expressions over what users type or upload, in a language whose engine backtracks (JavaScript, Python and Java do, Go and Rust don't), and no check looks for slow ones.
- **Goes wrong:** a pattern that is instant on normal text takes seconds or minutes on a crafted one, and blocks the server for everyone. Tests with honest text stay green.
- **Do:** offer a lint rule that finds them, such as `slow-regex` and `super-linear-regex` of `eslint-plugin-sonarjs`. Then write down what no rule covers, which is at least each pattern built at run time: time a new or changed one on the longest text the app accepts, or 100,000 characters where nothing caps it, made to almost match, and rewrite it when it takes over 100 ms.
- **Used in:** build, rereading the diff; verify, the review.
