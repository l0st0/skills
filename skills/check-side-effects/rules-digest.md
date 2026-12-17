# Rules digest

One file of the repo's rules that bear on one diff, written once per change and handed to every reviewer of it, so each reads the rules already cut to the diff.

1. **Sources.** Take the rule documents [scripts/scope.sh](scripts/scope.sh) lists, plus every document the agent instructions in context point to for writing or reviewing code: agent instructions, standards and sanctioned exceptions, decisions (ADRs), the glossary, and the gate.
2. **Cut.** Read each source whose subject the diff touches. Pick ADRs by title, and glossary terms by the names the diff's paths, identifiers and strings use.
3. **Write** `$(git rev-parse --git-dir)/rules-digest.md`:

   ```
   base: <merge-base sha>

   ## <source path>#<heading anchor>
   - <each rule that bears on the diff, in the source's words, at most two lines>

   ## Skipped
   - <source path>: <why nothing in it bears on the diff>

   ## Absent
   - <each kind of source the repo lacks>

   ## Gate
   - <the commands that check the repo>
   ```

Every rule keeps its path and anchor, so a reviewer opens the full text at that heading when a finding turns on it.

Done when every source sits in the digest under its own heading, under Skipped, or under Absent.
