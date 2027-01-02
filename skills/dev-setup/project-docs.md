# Project docs

Where each kind of fact lives, and how it is written. A file the project already has for it wins, whatever its name. A missing one takes the name here, and is made with its first line, never empty.

| What it says | File | Read |
| --- | --- | --- |
| what every session needs, and when to read each file below | `AGENTS.md`, with a `CLAUDE.md` that holds `@AGENTS.md` | always |
| how to check, merge, deploy and look at the live app | `docs/dev-flow.md` | at each step of the dev flow |
| how to run and test the app | `docs/local-testing.md` | to build or verify |
| how code is written here | `docs/CODING_STANDARDS.md` | to write or review any code |
| what holds for one part of the code | `docs/<area>.md`, named for what people change: `docs/uploads.md`, `docs/sign-in.md` | when that part changes |
| how screens look and behave | `DESIGN.md` | when a screen changes |
| who the product is for, and what it may claim | `PRODUCT.md` | when a screen or its copy changes |
| words people mix up | `GLOSSARY.md` | to name something |
| a choice someone would undo, not knowing why | `docs/adr/0001-<title>.md` | when that choice comes up |

A line goes in the file read least often that still reaches everyone who needs it: a trap in uploads belongs in `docs/uploads.md`, not in the standards. What holds for one package goes in a doc of that package, which the root's agent instructions name.

## A line

It earns its place when an agent with the code open would get it wrong without it: an unwritten rule, a trap, the reason behind a choice.

- **Say what to do, then why**, in one or two plain sentences, with the exact command, path or name. A ban also names what to do instead.
- **End a step on what shows it is done**: an output, a file, a green check.
- **Use one word for one thing**, the one the code and the user use.
- **Give each fact one place**, its reason and exceptions beside it, and link to it from elsewhere. Correct or replace a line before you add one.
- **Leave to the code** what a look at it, its config or `--help` tells, and to git what is history.
- **Prefer a check.** What a lint rule, a test or a script holds needs no line.

`docs/dev-flow.md` and the local testing guide name commands the code shows too, since every run needs them: they follow [dev-setup](SKILL.md) step 3 and [local-testing-guide.md](local-testing-guide.md).

## What the skills look for

- **`docs/dev-flow.md`**: each line by the name `/dev-setup` gives it. What only one step needs goes in a doc its line names.
- **The agent instructions**: a line for each doc that names the work calling for it, in the words of someone asking for that work: "**change an upload or its storage**: read `docs/uploads.md`." `/dev-build` and `dev-verify`'s reader find a change's docs through these lines and the Standards line. One that lists many kinds of work points at a doc with several subjects: split it.
- **The standards and `DESIGN.md`**: rules a reader can hold a diff against.
- **The local testing guide**: each role's sign-in, how to arrange its common states, and the narrowest and widest screen.
- **The glossary**: the words for an issue, a PR and a name in the code.
