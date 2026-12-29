# skills

Agent skills that take a change from an idea to a merged PR, for [Claude Code](https://code.claude.com) and GitHub.

```text
/dev-spec  →  /dev-build  →  /dev-ship  →  you merge  →  /dev-ship
settle it     build, test,   PR ready,                    deploy and
once          verify         CI green                     live check
```

You decide what to build once, in `/dev-spec`. The build and its verification then run without you, and come back with a short list of what is yours to decide.

## Install

```sh
npx skills add l0st0/skills -g
npx skills add mattpocock/skills -g -s grilling grill-with-docs domain-modeling prototype wizard
```

The second line installs the skills by Matt Pocock that the flow hands over to. The flow works without them, minus those steps.

You need macOS, `gh` signed in, `jq` and `python3`. To check screens it also needs a browser tool such as [agent-browser](https://github.com/vercel-labs/agent-browser).

As a Claude Code plugin instead, where the commands start with `/l0st0-skills:`:

```text
/plugin marketplace add l0st0/skills
/plugin install l0st0-skills@l0st0
```

## Set up a project

Type `/dev-setup` once in each project. It finds the project's check, test and deploy commands, tries them, asks who merges, and writes a `## Dev flow` section into `AGENTS.md` or `CLAUDE.md`. The skills read everything project-specific from there. When your team doesn't use this flow, it can go in your own `~/.claude/CLAUDE.md` instead.

By default a person merges: `/dev-ship` stops at a PR that is ready for review and changes nothing in production. Set `**Merge**: `/dev-ship`` to have it merge once CI is green and watch the deploy.

## The flow

| Step | Command | Ends on |
| --- | --- | --- |
| Spec | `/dev-spec` | one GitHub issue: goal, decisions, starting points, done when |
| Build | `/dev-build #<n>` | the whole change on one branch with its tests, in a draft PR, verified |
| Verify | run by the build; `/dev-verify` for a branch built another way | the running app checked, one fresh review, green CI |
| Land | `/dev-ship` | a PR ready to merge; after the merge, the deploy watched and the live app checked |

A small change needs no issue: agree it in the session, then type `/dev-build`.

`commit`, `open-pr` and `merge` are the steps the flow shares, and work alone too. Install the eight together, since they use each other's files.

`/prune-tests` stands apart: it cuts the tests that cost CI time and catch nothing. It shows you the tally before it deletes anything, and commits nothing until you say so.

## Credits

The checklists in `dev-verify` adapt material from Addy Osmani's [agent-skills](https://github.com/addyosmani/agent-skills); see [NOTICE.md](skills/dev-verify/checklists/NOTICE.md). `prune-tests` follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
