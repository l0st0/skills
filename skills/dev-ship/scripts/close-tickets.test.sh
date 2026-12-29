#!/usr/bin/env bash
# Usage: bash close-tickets.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/close-tickets.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0

# A gh stub: the PR's state and base are $PR_STATE and $PR_BASE, its body $BODY; an issue is CLOSED when $CLOSED holds its
# first argument, else OPEN; issue close appends its arguments to $WORK/closed, and fails for the issue $REFUSED.
mkdir -p "$work/bin"
cat >"$work/bin/gh" <<'SH'
#!/usr/bin/env bash
case "$*" in
  "pr view --json body"*) printf '%b' "$BODY" ;;
  "pr view"*) echo "$PR_STATE 9 $PR_BASE" ;;
  "repo view"*) echo main ;;
  "issue view"*) case " $CLOSED " in *" $3 "*) echo CLOSED ;; *) echo OPEN ;; esac ;;
  "issue close"*) [ "$3" != "${REFUSED:-}" ] || exit 1; echo "$*" >>"$WORK/closed" ;;
  *) exit 1 ;;
esac
SH
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH" WORK="$work" PR_STATE=MERGED PR_BASE=next CLOSED="" REFUSED=""
export BODY='Closes #1\nCloses o/r#2\nCloses https://github.com/o/r/issues/3\nRefs #4\nSpec: #5\n\n## Summary\n\nCloses #6\n'

# expect <label> <exit> <stdout, lines joined by |> <gh issue close calls, joined by |>
expect() {
  local out code calls
  rm -f "$work/closed"
  out=$(bash "$here/close-tickets.sh" 2>/dev/null)
  code=$?
  out=$(printf '%s' "$out" | paste -sd'|' -)
  calls=$(cat "$work/closed" 2>/dev/null | paste -sd'|' -)
  if [ "$code" = "$2" ] && [ "$out" = "$3" ] && [ "$calls" = "$4" ]; then echo "ok   $1"; else echo "FAIL $1: exit $code, '$out', closed '$calls'"; failed=1; fi
}
U=https://github.com/o/r/issues/3
expect "each Closes ticket is closed, Refs and Spec aren't" 0 "#1: closed|o/r#2: closed|$U: closed" \
  "issue close 1 --comment Landed on next in #9.|issue close 2 -R o/r --comment Landed on next in #9.|issue close $U --comment Landed on next in #9."
CLOSED="1 2" expect "a closed ticket is left" 0 "#1: already closed|o/r#2: already closed|$U: closed" "issue close $U --comment Landed on next in #9."
REFUSED=2 expect "a ticket gh can't close fails the run, after the rest" 1 "#1: closed|$U: closed" \
  "issue close 1 --comment Landed on next in #9.|issue close $U --comment Landed on next in #9."
PR_BASE=main expect "the default branch is GitHub's" 0 "#9 merged into main: GitHub closes its tickets" ""
PR_STATE=OPEN expect "an open PR closes nothing" 1 "" ""
BODY='## Summary\n' expect "a body with no tickets closes nothing the commits name" 0 "" ""
exit $failed
