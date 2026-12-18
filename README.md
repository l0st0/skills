# skills

Agent skills for the part after the code is written. You implement a change, these skills check it and fix what they find, and then you finish it.

```text
implement  →  verify  →  finish
              (these skills)
```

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

## 1. Implement

Build the change and review it the way you normally do.

## 2. Verify

Type `/verify-change` (`$verify-change` in Codex). It runs these steps, and each one commits its fixes on top:

1. `check-side-effects` reads the diff for security holes, changes that break code still running, slow paths and weakened checks. A small diff that touches no auth, payments, data access, config or env skips this step.
2. `try-every-surface` runs the app and checks each screen, endpoint and command the change reaches, the way its users would.
3. It corrects the docs and agent instructions the change made wrong.
4. It lists each test the change removed or skipped, and restores any that nothing replaces.
5. It reviews only the fixes the steps above made.
6. It runs the tests the change reaches.

It makes judgement calls on its own and lists each one so you can reverse it. Anything a revert can't undo (real data, outside services, secrets, auth and permissions) it leaves for you.

If the change added tests, `/prune-tests` with your base branch cuts the ones that catch nothing.

## 3. Finish

`verify-change` writes what it did to `.git/verify-change.md`: whether the tests passed, what it fixed, each decision with the other options, what is still open, and what it couldn't check. Settle the open items, then land the change.

## Each skill on its own

`verify-change` and `prune-tests` start only when you type them. The other two can also be called by the model or by another skill.

- `/check-side-effects` compares against a commit or branch you give it, else the point where your branch left the default branch. It reports numbered fixes and changes no code until you pick some, for example "fix 1–3".
- `/try-every-surface` checks what you name, else the branch's diff. It learns how to run the app from `docs/local-testing.md`, else `package.json` and the README. Checking screens needs a browser automation skill or MCP server.
- `/prune-tests` prunes a package, a directory, or the tests a branch added or edited, else the whole repo. It shows you the tally before it deletes anything, and commits nothing until you say so.

## Credits

`check-side-effects` adapts material from Addy Osmani's [agent-skills](https://github.com/addyosmani/agent-skills); see [NOTICE.md](skills/check-side-effects/NOTICE.md). `prune-tests` follows a [T3 Code PR](https://github.com/pingdotgg/t3code/pull/22557) that cut 11,000 of its 26,000 tests.

## License

MIT
