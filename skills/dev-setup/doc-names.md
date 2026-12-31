# Doc names

Where each kind of fact lives in a project. A file the project already has for it wins, whatever its name. A missing one takes the name here, and is made with its first line, never empty.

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

A line goes in the file read least often that still reaches everyone who needs it: a trap in uploads belongs in `docs/uploads.md`, not in the standards. A new file gets its line in the agent instructions, which names the work that calls for it: "**change an upload or its storage**: read `docs/uploads.md`."
