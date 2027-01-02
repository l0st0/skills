# dev-skills

[Claude Code](https://code.claude.com) skills that take a change from idea to live, in any project on GitHub.

```text
/dev-spec   →   /dev-build   →   /dev-ship
plan it         build and        merge it and
                test it          check it live
```

## Install

```sh
npx skills add l0st0/dev-skills -g -s '*'
```

You need [`gh`](https://cli.github.com) signed in. If your project has screens, install a browser tool too, such as [agent-browser](https://github.com/vercel-labs/agent-browser).

Then type `/dev-setup` once in each project. It looks at how the project works, asks what it can't find out, and writes `docs/dev-flow.md`: how to check, run, merge and deploy. The other skills read that file, so change it when your project changes.

## Use

1. **`/dev-spec`** asks you about the decisions that matter and writes the plan as a GitHub issue.
2. **`/dev-build #12`** builds that issue, with tests, in a draft PR. One new agent then reads the code and another uses the app.
3. **`/dev-ship`** merges the PR, watches the deploy and checks the live app. Typing it is your yes to merge.

For a small change, skip the issue: agree on it in the chat, then type `/dev-build`.

When you need them:

| Skill | What it does |
| --- | --- |
| `/dev-docs` | checks your project's docs and own skills against the code, and corrects what misleads an agent |
| `/dev-queue` | sorts your open issues into what to build, decide, do yourself or close |
| `/dev-retro` | finds what went wrong or took too long in finished work and proposes how to fix it |
| `/dev-verify` | checks a branch you built another way |
| `/open-pr` | commits, pushes and writes the PR |
| `/prune-tests` | finds tests that catch nothing and removes them, after you've seen the list |

## Good to know

- To update, run `npx skills update -g`.
- To install as a plugin instead, type `/plugin marketplace add l0st0/dev-skills`, then `/plugin install l0st0-skills@l0st0`. The commands then start with `/l0st0-skills:`.
- Something didn't fit your project? [Open an issue](https://github.com/l0st0/dev-skills/issues), without names, code or URLs from a private project.
- `grilling`, `prototype` and `wizard` from [Matt Pocock's skills](https://github.com/mattpocock/skills) fit in where they are installed. These skills follow their short style.

## License

MIT
