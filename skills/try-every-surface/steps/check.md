# Check what came back

- **Hosts**: read each return's Hosts line as it lands. Before cleanup, run the check Data writes on each sign-in session the run made itself, on the target and on the baseline. A host outside the allowed hosts, in a return or in that check, stops the run for the user, as a write to production does: dispatch nothing more, stop the walkers still running, and tell the user the host, the session and the case before anything else.
- **Evidence**: confirm each pass's quoted evidence shows the expected, and each fail's shows the observed and contradicts the expected. Walkers run on a cheaper model; a false pass ships the defect and a false fail costs the user a diagnosis. Evidence that doesn't hold goes to one fresh walker at once, before you dig into why, so it walks while you read; still unsettled, the case is unreached, naming what stays unclear. Outside a regression case, a pass whose before shows the expected too proves nothing, since the expected isn't the change's: rewrite the expected and re-walk the case.
- **Fix leads**: for each confirmed fail and broken item, read the code behind it and name where it breaks and the change that would fix it. It stays unconfirmed.
- **Broken items**: sort each one the verdicts don't already report into one group:
  - **Caused by this change**: the change caused it or may have, and someone needs to decide on it.
  - **Worth knowing**: the change caused it and nothing needs deciding.
  - **Already there**: shown to predate the change, on the default branch or by `git blame` on the code behind it.
- **Guide**: fold in each environment fix that earns its place, as a new Gotchas entry or a correction to the entry it disproved, removing what the fix made obsolete. Tighten a surface's limits where walkers collided on it or left cases unwalked.
- **Cleanup**: stop every server, worktree and driver session the run started, servers by PID or port and sessions by their own names, and drop every database copy it made, leaving what was already running. Another session may be running the same app beside you.

Done when every return's Hosts line and the check on the run's own sign-in sessions are clean, every pass's and fail's evidence holds, every fail and broken item has a fix lead, every broken item sits in a group, every environment fix that earns its place is in the guide, and nothing the run started still runs or remains.
