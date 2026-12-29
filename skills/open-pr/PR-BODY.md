Brief, no preamble, in the repo's `GLOSSARY.md` words, where it has one. A repo with a PR template of its own (`pull_request_template.md` in `.github/`, `docs/` or the root) keeps its headings: the ticket lines go above them, they are filled in place of Summary and Evidence, and Review and Merge Danger follow, with what couldn't be checked as a `**Not checked:**` bullet under Review. Tick a checklist item only when it was done.

```markdown
<one Closes #N line per finished ticket, Refs #N per stopped one, then Spec: #N for an older spec with tickets>

## Summary

<what changes and why, with a short tree, diff sketch or diagram when it shows it faster than words>

## Evidence

- **Before:** <screenshot, output or failing test>
  **After:** <screenshot, output or passing test>

Not checked: <what dev-verify couldn't check>

## Review

- **Fixed:** <what each fix closes, in plain words, `file:line`>
- **Decisions:** <each judgement call: the question, the pick, the other options>
- **Open:** <each problem left, blockers first: what goes wrong and for whom, `file:line`>
- **Escaped:** <a bug that reached users: the PR that brought it in, and the step that should have caught it>
- **Steered:** <only with Retro notes on in the setup: what the agent did, and what the user had it do instead>
- **Landing:** <only with Retro notes on, added by `/dev-ship`: what went wrong, and what would have caught it>

## Merge Danger

**Door:** <one-way or two-way>

**Blast radius:** <who or what breaks if this is wrong>
```

## Tickets

The tickets are the spec and any other GitHub issues the commits, the record's `Tickets:` line or this session name. Write `Closes #N` for each one the branch finishes (an older spec with a `## Parts` item left to land gets `Refs #N`), `Closes <owner>/<repo>#N` for one in another repo that this work was asked for by, and `Refs #N` for one it stopped short of, so the merge closes only finished work. Where the setup has Older specs on, then `Spec: #N` for the older spec whose sub-issues the tickets are, or the one the existing body's `Spec:` line keeps: it gets no `Closes`, since `/dev-ship` closes it. When a report (an issue a user, a colleague or a tool filed about a problem) is above the spec, add `Closes #N` for it and each duplicate confirmed, once no other spec under it is open, when the record's `Closes:` lines or the user say to close them, or the setup's Others' issues line says unasked, else `Refs #N`. With no GitHub issue, leave the lines out.

## Review

What is still the merger's to weigh, in plain sentences. Read dev-verify's record, `$(git rev-parse --git-dir)/dev-verify.md`, when it names HEAD: its `Fixed:`, `Decision:`, `Open:` and `Escaped:` lines become Fixed, Decisions, Open and Escaped, and what it couldn't check becomes Evidence's `Not checked:` line. Steered holds one item per trailer `git log --format='%(trailers:key=Steered,valueonly)' origin/<base>..HEAD` prints. Leave out an empty bullet, and an empty section. On an existing PR, keep each entry that still holds, drop those since fixed, and add the new ones.

## Merge Danger

**Door** is one-way when anything on the branch is a one-way door, whatever an existing body says, else two-way ([one-way-door.md](../dev-verify/one-way-door.md)). Name each one under Blast radius, with what a revert can't undo.
