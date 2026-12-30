# skills

A starter for your own dev flow, for [Claude Code](https://code.claude.com) and GitHub. One setup copies a set of short skills into your project and fits them to it. From there they are yours. Already have your own? Keep them, and let the retro find what they could gain.

```text
/dev-spec  →  /dev-build  →  /dev-ship  →  /retro-dev-flow
settle it     build, test,   merge and      learn from it,
once          verify         check live     now and then
```

## Start

```sh
npx skills add l0st0/skills -g -s dev-setup retro-dev-flow
```

**No dev flow yet?** In your project, type `/dev-setup`. It reads how your team works, tries your check and test commands, asks who merges, and writes the skills to `.claude/skills/` with your real commands in them. Or to `~/.claude/skills/`, if you want them for yourself alone.

You need `gh` signed in, and a browser tool such as [agent-browser](https://github.com/vercel-labs/agent-browser) if your project has screens to check.

**Have your own skills already?** Type `/retro-dev-flow`, and see [below](#improve-what-you-have).

As a Claude Code plugin instead, where the commands are `/l0st0-skills:dev-setup` and `/l0st0-skills:retro-dev-flow`:

```text
/plugin marketplace add l0st0/skills
/plugin install l0st0-skills@l0st0
```

## What /dev-setup gives you

| Skill | What it does |
| --- | --- |
| `/dev-spec` | settles a change with you and writes it as one GitHub issue |
| `/dev-build #<n>` | builds it with its tests on a branch, in a draft PR, and has it verified |
| `/dev-verify` | runs the change, has a fresh agent review it, and records the result on the PR; the build runs it for you |
| `/dev-ship` | gets the PR ready for a person to merge, or merges it, then checks the deploy and the live app |
| `/dev-queue` | reads every open issue and lists what to build, decide, do by hand or close, in order |
| `commit`, `open-pr`, `merge` | the steps the others share, which work alone too |

A small change needs no issue: agree it in the session, then type `/dev-build`. A fault found on the way is fixed, filed or dropped by one rule, so you are asked only about what blocks the change, can't be undone, or touches permissions, secrets or stored data.

The copies are plain Markdown, each about a page. Edit them as you like. Nothing here updates them.

## Improve what you have

`/retro-dev-flow` works on the dev flow skills your project has, copied from here or written by you, whatever they are called. Type it after a few changes have gone through:

1. It learns how your flow works. Your steps, names, tools and order stay.
2. It proofreads the skills: files and commands that are gone, unclear words, rules that clash.
3. It looks back for what kept going wrong: your corrections, reviews, failed runs. Sessions are read on your machine, and only yours.
4. It compares your skills with the baseline and the [tips](skills/dev-setup/tips.md), by meaning.
5. It proposes at most five edits, each with its evidence and exact text. You pick, and nothing changes without your yes.

For skills that are already good, it says so and changes nothing. What you turn down isn't offered again.

The baseline and the tips improve too. To compare with the newest:

```sh
npx skills update dev-setup retro-dev-flow -g
```

## prune-tests

`/prune-tests` stands apart: it cuts the tests that cost CI time and catch nothing. It shows you the tally before it deletes anything, and commits nothing until you say so.

```sh
npx skills add l0st0/skills -g -s prune-tests
```

It follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
