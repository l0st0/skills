# skills

A starter for your own dev flow, for [Claude Code](https://code.claude.com) and GitHub. One setup copies a set of short skills into your project and fits them to it. From there they are yours: change them, and let them grow with how you work.

```text
/dev-spec  →  /dev-build  →  /dev-ship  →  /dev-improve
settle it     build, test,   merge and      learn from it,
once          verify         check live     now and then
```

## Start

```sh
npx skills add l0st0/skills -g -s dev-setup
```

Then, in your project, type `/dev-setup`. It reads how your team works, tries your check and test commands, asks who merges, and writes the skills to `.claude/skills/` with your real commands in them. Or to `~/.claude/skills/`, if you want them for yourself alone.

You need `gh` signed in, and a browser tool such as [agent-browser](https://github.com/vercel-labs/agent-browser) if your project has screens to check.

As a Claude Code plugin instead, where the command is `/l0st0-skills:dev-setup`:

```text
/plugin marketplace add l0st0/skills
/plugin install l0st0-skills@l0st0
```

## What you get

| Skill | What it does |
| --- | --- |
| `/dev-spec` | settles a change with you and writes it as one GitHub issue |
| `/dev-build #<n>` | builds it with its tests on a branch, in a draft PR, and has it verified |
| `/dev-verify` | runs the change, has a fresh agent review it, and records the result on the PR; the build runs it for you |
| `/dev-ship` | gets the PR ready for a person to merge, or merges it, then checks the deploy and the live app |
| `/dev-improve` | finds what keeps going wrong and proposes edits to your skills |
| `commit`, `open-pr`, `merge` | the steps the others share, which work alone too |

A small change needs no issue: agree it in the session, then type `/dev-build`.

## Make it yours

The copies are plain Markdown, each about a page. Edit them by hand, or type `/dev-improve` after a few changes have gone through: it reads your corrections, reviews and failed runs, and proposes a few exact edits. Nothing changes without your yes.

The baseline improves too. To see what is new, update the setup and run it again:

```sh
npx skills update dev-setup -g
```

`/dev-setup update` compares your copies with the new baseline and offers what they would gain. It never overwrites your edits.

## prune-tests

`/prune-tests` stands apart: it cuts the tests that cost CI time and catch nothing. It shows you the tally before it deletes anything, and commits nothing until you say so.

```sh
npx skills add l0st0/skills -g -s prune-tests
```

It follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
