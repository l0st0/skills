---
"l0st0-skills": patch
---

New: `/dev-docs` polishes the docs your agents work from. The other skills now ask you sooner and leave less for later.

- **`/dev-docs`** holds your project's docs, and the skills it wrote itself, line by line against the code, and follows a few merged PRs on paper to see what an agent had to guess. It corrects what is wrong in a PR, and asks only what is yours to decide. With `report` it changes nothing. On long docs it uses many tokens, so start with one folder.
- **`project-docs.md`**, in `/dev-setup`, takes the place of `doc-names.md`. It also says when a line earns its place and how to write it, and `/dev-build`, `/dev-retro` and `/dev-setup` follow it.
- **`/dev-build`** asks you as soon as it meets something only you can decide, and builds the rest meanwhile.
- **`dev-verify`** waits for your answers before its second round. It fixes or asks about an older fault it meets, and files an issue only when the fix needs a spec of its own. A change to docs alone now gets a reader too.
- **`/dev-setup`** writes down where the live secrets and settings are listed, and makes the agent instructions where a project has none.
- **Three new tips**: tests that stay green with their subject broken, apps that save while the person goes on, and patterns that are slow on crafted text.
