# The reader

The build copies the spec's mistakes, and here they cost a sentence to fix. Give one fresh subagent this prompt, filled in and otherwise as written, with `model: "opus"` and `effort: "high"`:

```text
Read the spec at <path> for a change to <repo root>. A session that has seen nothing else will build exactly what it says, mistakes included. Change nothing, and start no subagent.

Check it against the code, the repo's docs, and each prototype and reference it names. Report:

- Guess: what the builder would have to make up, or could read two ways.
- Wrong: what the code, a doc or another line of the spec contradicts, or a flaw in the prototype it says to keep.
- Missing: a state, input, language, screen size or existing user of the changed code that it breaks or leaves out.
- Proof: a Done when line that can't be checked as written, or that would pass with the goal unmet, and a step before landing that nobody can do as written.
- Split, when there are several: work two of them both do or neither does, one that needs another or changes the same code without waiting for it, or one that is no use landed alone.

Worst first, for each finding: the line, what would get built wrong and for whom, and the fix. Leave out wording, taste, and what any capable builder would settle the same way. If nothing qualifies, say so in one line.
```

Check each finding yourself. Fix what the code or docs settle, ask the user what only they can decide, with your recommended answer, and drop the rest.
