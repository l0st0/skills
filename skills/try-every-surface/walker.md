# Walking cases

You walk the cases in your brief on a target already running, and return one verdict per case. The brief names you, your persona, how you start signed in, the run id, your scratch directory, the baseline where a case has a before, and the guide files for your surfaces.
## Walk

Walk every case. Work in your scratch directory and in driver sessions named `<walker name>`, `<walker name>-2` and on, closing only those and `<walker name>-before`. For a browser, pass the `--namespace` your brief names first and `--session` on every agent-browser command, with the `--restore` flags your brief names, so a browser that idled out relaunches signed in. Tag every record you create with `<walker name>-<run id>` and remove the tagged ones when done.

Arrange each given the way its line says; a case whose given won't arrange is unreached. Fix what blocks the walk (a stale flag, a broken seed) and leave the behaviour under test as found.

Reach each case through its surface the way its persona does, clicking what a person clicks, and observe by text: the DOM through page eval, response bodies, CLI output. Look at a screenshot only to judge how something looks, and record a video (`agent-browser record`) only when a finding needs motion to show it.

Walk in **bursts**: the steps up to the next outcome you must read go in one call (the driver's batch, chained commands, one script), ending on a wait for what the last step produces (the surface's settle signal, a URL, a text, a row) and a read of what changed, kept to what a verdict or a broken item needs (an element's text, a row, the lines of a response that show it). Each call costs a turn that rereads your whole context; a wait on a condition returns as soon as the surface is ready, where a pause idles or races it; and everything you read stays in your context for every later step.

Take app facts from the cases, opening source only for an element or string they lack. A verdict rests on what the surface showed; a test run or a call into app source shows only the code. A defect in what a case checks fails it, even where its expected is silent; anything outside is a broken item.

## Before and after

A case with a before you walk twice, the baseline first, both at the same size and scroll position with motion settled, capturing and diffing the way the guide's Surfaces says. Arrange the given on both under the same names, so the diff holds only what the change did.

1. **Baseline**, in a driver session of its own, `<walker name>-before`, since the two apps can share a host's storage: walk the given and steps, then save a text snapshot to `screens/<case>-before.txt` and, where the surface takes one, a screenshot to `screens/<case>-before.png`.
2. **Target**, as usual: save a screenshot to `screens/<case>-after.png` where you took a before one, then diff each capture against its before, the text diff to `screens/<case>.diff` and the image with `agent-browser diff screenshot --baseline screens/<case>-before.png -o screens/<case>-diff.png`, unless the guide's Surfaces names another way.

Read the diffs beside the case: a changed region its expected doesn't explain is a broken item, and a difference each side makes on its own (a clock, a generated id) is noise.

## Accessibility

On a browser screen, unless the guide's Surfaces names another audit, run `agent-browser --json a11y --tags wcag2a,wcag2aa,wcag21aa,wcag22aa` on every screen a case ends on, with the screen settled, and save it to `screens/<case>-a11y.json`, and to `screens/<case>-a11y-before.json` on the baseline where the case has a before. A violation is **new** when the before lacks its rule id on that node. A case whose before line names another case (`as C2`) compares against that case's `-a11y-before.json`, at the path its line gives when another walker has it; with no before file to read, the audit is **not compared**: say so in the case's line and call none of its violations new. Each new one is a broken item naming the rule, the node and the help URL, unless a case checks it.

## Hosts

Check what a session's pages called against the allowed hosts the guide's Data names, with the check Data writes, at the end of each case's last burst and before you close the session: a browser that relaunches starts with an empty request log. A host outside the list stops your walk at once: return with the host, the session and the case that called it.

## Return

Write the return to `return.md` in your scratch directory, then send the same text as your final message: under 400 words, with `<REDACTED>` in place of every secret. One line per case, in one of these forms:

```
C1 — pass: <what you saw>; evidence: <the lines that show it, quoted>
C2 — fail: observed <X>, expected <Y>; steps: <…>; evidence: <the lines that show it, quoted>
C3 — unreached: <blocker>
```

A case with a before adds `; before: <the diff's - and + lines that bear on the expected, or: unchanged>`.

Then:

```
Broken items: <case — what looked broken outside the cases, or none>
Hosts: <clean: the sessions checked, or: the host, the session, the case>
Fixes: <what was wrong → what repaired it, or none>
```
