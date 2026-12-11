# skills

Four skills. Three check a change after you've written it:

- `verify-change` runs the other two, corrects the docs the change made stale, and reviews the fixes they made.
- `check-side-effects` reads the diff for side effects nobody intended: security holes, changes that break code still running, slow paths, weakened checks, failures nobody would see.
- `try-every-surface` runs the app, checks the change where people meet it, and fixes what is broken.

The fourth, `prune-tests`, cuts the tests that cost CI time and catch nothing.

Type `/verify-change`, `/check-side-effects`, `/try-every-surface` or `/prune-tests` to run one (`$verify-change` and so on in Codex). `verify-change` and `prune-tests` start only when you type them; the other two can also be called by the model or another skill.

## Install

Any agent, via the [skills CLI](https://skills.sh):

```sh
npx skills add l0st0/skills -g
```

Claude Code, as a plugin:

```
/plugin marketplace add l0st0/skills
/plugin install l0st0-skills@l0st0
```

## Verify change

Type it once a change is implemented and reviewed, before it lands. It runs four steps, each fixing what it finds and committing on top:

1. `check-side-effects`, skipped for a small diff that touches no auth, payments, data access, config or env.
2. `try-every-surface` on the running app.
3. A pass over the docs and agent instructions for lines the change made wrong.
4. A code review of only the fixes the first three made.

It decides judgement calls itself and lists each one, so you can reverse it, and leaves alone anything a revert can't undo: real data, outside services, secrets, auth and permissions. It records what it did in `.git/verify-change.md` for a landing step to read.

## Check side effects

Give it a commit or branch to compare against. Without one, it compares against the point where your branch left the default branch, uncommitted work included.

It always checks whether the change lowered a bar: a silenced linter or type error, a skipped or weakened test, a lowered threshold, unfinished work. Other checks run only when the diff calls for them:

- Security, when the change crosses a trust boundary: request handlers, auth, uploads, secrets, LLM calls, new dependencies.
- Compatibility, when it changes something that code outside the deploy still reads: a migration, an API payload, a route, an env var.
- Performance, when it adds queries, list endpoints, caching or heavy client dependencies.
- Doubt, when a mistake would be expensive: authorization, money, deletion, concurrency, migrating live data.
- Observability, when it adds an outside call, a background job or a new error path: a failure there should leave a trace someone reads.

Each check runs as its own sub-agent, all in parallel. It then checks every finding against the code and drops the ones that are wrong, already handled elsewhere, or accepted by a decision written down in the repo.

The report has three parts:

1. Numbered fixes to make before merge.
2. Things to do later.
3. What it checked and found fine.

It changes no code until you pick fixes, for example "fix 1–3". If any of them needs a decision from you, it asks all those questions at once before editing. Then it reruns the repo's own checks. Called by `verify-change`, it fixes and decides without asking.

The checks adapt material from Addy Osmani's [agent-skills](https://github.com/addyosmani/agent-skills). See [NOTICE.md](skills/check-side-effects/NOTICE.md).

## Try every surface

Give it what to check, or nothing to check the branch's diff. It starts the app from your working tree and looks at each screen, endpoint or command the change reaches the way its users would:

- on a screen: that the change works, the text makes sense, nothing overflows at phone width, empty, loading and error states hold, and the console stays clean;
- on an API or CLI: the intended path, plus empty, invalid and error input.

It fixes what has one obvious fix inside the change, rechecks it, and runs the repo's quick check. A big change is split by area across up to four sub-agents that report, and it fixes what they find.

It learns how to run the app from `docs/local-testing.md`, else a `/run` or `/verify` recipe, else `package.json` and the README, and adds to the guide what cost it time to work out. [local-testing-guide.md](skills/try-every-surface/local-testing-guide.md) sets the guide's shape. It needs a way to drive each surface: a browser automation skill or MCP server for screens.

## Prune tests

Give it a package, a directory, or a branch or commit to prune only the tests your change adds or edits. Give it nothing and it prunes the whole repo. It then:

1. Records the suite as it stands: every test's ID, the time it takes, and what already fails.
2. Hands the test files to sub-agents on a cheaper model, which mark each test against one rubric. Files that hold auth, money, data or concurrency code get two independent passes, and a test there goes only when both agree.
3. Rereads the risky verdicts itself: every cut in that code, every cut for timing (a test on a fake clock isn't flaky), and every test that names a bug.
4. Shows you the tally and waits. Say up front that you don't need to review it, and it goes on.
5. Deletes the cut tests and whatever only they used: helpers, fixtures, and paths in CI and docs.
6. Checks the result: the test list shrank by exactly the cut list, the repo's checks fail only where they failed before, and bugs it plants in the code the cut tests ran are still caught.

It cuts tests of what the types already guarantee, constants, the framework, mocks called in the order the code calls them, smoke tests, duplicate table rows, and tests that wait on real time or assert a duration. It keeps tests of auth and permissions, data, money, external formats, domain logic, concurrency fixes, past bugs, what users see or screen readers announce, and any test the repo documents as a guard.

A flaky test that guards something real stays and goes on a fix list with its deterministic replacement. So does a mock-heavy test that is the only one to catch a bug on its path. It works through the list when you ask. Behaviour that no test catches, before or after the cut, is reported as a gap.

The report doubles as the PR body, and nothing is committed until you say so.

The approach follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
