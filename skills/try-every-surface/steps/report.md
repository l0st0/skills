# Report

Write the details first, to `<scratchpad>/try-every-surface-<run id>.md`: per failure its observed, expected, steps a person takes to see it, evidence and fix lead; per broken item its proof and fix lead; per beyond-the-spec item the hunk it comes from; then the path of every walker's `return.md`. The report stays short because the details are one question away, even after the walker returns have left your context.

When a case had a before, build the before/after page, `node <this skill>/scripts/before-after.mjs <scratchpad> <scratchpad>/try-every-surface-<run id>.html`, and open it for the user: each screen's before, after and diff image side by side over its text diff. Where Node isn't installed, list each screen's files under its case in the details file instead, and the footer points there.

Then report exactly this:

```
N cases across M personas: P pass, F fail, U unreached · B possibly broken by this change. No spec.

### Pass
- C1 <label>
- C4 <label> (regression)

### Fail
1. **<what's wrong, in plain words>**
   - Should: <what it should do, half a sentence, or the numbers when they say it faster>
   - Where: <the screen and the condition to see it> · C3, C7

### Unreached
- C5 <label>: blocked by <…>; to reach: <…>

### Looked broken along the way
**Caused by this change**
2. **<what breaks, in plain words>**
   - Should: <what it should do, or the decision someone has to make>
   - Where: <the screen and the condition to see it> · C2

**Worth knowing**
3. **<what happens, in plain words>**
   - Should: <…>
   - Where: <…> · C1

**Already there**
4. **<what breaks, in plain words>**
   - Should: <…>
   - Where: <…> · C4

### Spec
- AC2 — C3 fail
- AC1, AC3–AC5 pass
- AC6 unobservable — not checked by running
- Beyond the spec: <what the change also does, in plain words> — not walked

- **Before/after:** <the page's path> · <N screens, K changed> · <no before for C3: why>
- **Accessibility:** <N screens audited · K new violations, numbered above · C not compared: the cases>
- **Hosts:** <clean: S sessions against the allowed hosts>
- **Guide:** <each entry added, corrected or cut>
- **Stopped:** <servers, sessions>
```

- Leave out empty groups and footer lines, and **Spec** or `No spec.`, whichever does not apply.
- Write for someone who hasn't seen the code: what a person sees, in plain units (px, "on phones"), with file names, classes, breakpoint names and design tokens kept to the details.
- **Fail** holds an entry per cause, most serious first; cases sharing a cause share one, and a case failing for two causes sits in each.
- An entry ends at its Where line. The cause, the fix lead, whether the case itself was wrong, what predates the change and which walkers saw it all go to the details file: a paragraph under the entry makes the reader weigh your diagnosis before they've decided the entry matters, and the group it sits in already says whether it's this change's.
- Number the broken items on from the failures, so every entry has its own number. B counts **Caused by this change**.

Done when the details file holds every failure's observed, expected, steps, evidence and fix lead; the before/after page is open, or its files listed in the details file, where a case had a before; the report holds only the template's lines, tally first and footer last, with nothing after any entry's Where line; every Fail and broken-item entry is three short lines cut down from a walker's return; and every case has exactly one verdict.
