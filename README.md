# skills

A short dev flow for [Claude Code](https://code.claude.com) and GitHub. The skills hold the steps and are the same everywhere. What is particular to your project stands in its own `docs/dev-flow.md`.

```text
/dev-spec   →   /dev-build   →   /dev-ship
settle it       build, test      merge and
once            and verify       check live
```

## Start

```sh
npx skills add l0st0/skills -g -s dev-setup dev-spec dev-build dev-verify dev-ship dev-queue dev-retro open-pr
```

Then type `/dev-setup` once in each project. It reads how your team works, tries your commands, asks what it couldn't settle, and writes `docs/dev-flow.md`: how to check, run, merge and deploy here, a line each, with a pointer from your `AGENTS.md` or `CLAUDE.md`. Edit it as you like. The skills themselves you leave alone, so `npx skills update -g` keeps them current.

You need `gh` signed in, and a browser tool such as [agent-browser](https://github.com/vercel-labs/agent-browser) if your project has screens to check. Three skills of [Matt Pocock's](https://github.com/mattpocock/skills), whose short style these follow, fit in where they are installed:

```sh
npx skills add mattpocock/skills -g -s grilling prototype wizard
```

As a Claude Code plugin instead, where the commands start with `/l0st0-skills:`:

```text
/plugin marketplace add l0st0/skills
/plugin install l0st0-skills@l0st0
```

## The skills

| Skill | What it does |
| --- | --- |
| `/dev-spec` | settles a change with you and writes it as one GitHub issue |
| `/dev-build #<n>` | builds it with its tests, in a draft PR, and has it verified |
| `/dev-verify` | has one fresh agent read the change and another use the app, and records the result on the PR; the build runs it for you |
| `/dev-ship` | merges the PR as your project does it, watches the deploy and checks the live app |
| `/dev-queue` | reads every open issue and lists what to build, decide, do by hand or close, in order |
| `/dev-retro` | reads finished runs, finds what went wrong, and proposes the fix where it belongs: a check, a doc, an issue, and a skill's text last |
| `open-pr` | commits, pushes, and writes the PR; the others use it |

A small change needs no issue: agree it in the session, then type `/dev-build`. You are asked only about what can't be undone, what blocks the change, and what only you have.

Where your team has rules of its own, put them in the docs your Standards line names, or better, in a check. The skills read the first, and can't get past the second.

## prune-tests

`/prune-tests` stands apart: it cuts the tests that cost CI time and catch nothing. It shows you the tally before it deletes anything, and commits nothing until you say so.

```sh
npx skills add l0st0/skills -g -s prune-tests
```

It follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
