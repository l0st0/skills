#!/usr/bin/env bash
# Usage: bash spec.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/spec.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0

# A gh stub: the repo is o/r; sub_issues prints $SUBS as the --jq filter would (state, labels, URL, title, open blockers, tab-separated);
# an issue's state is $STATE; `issue close` appends its arguments to $work/closed. GH_FAIL=1 makes every call fail.
mkdir -p "$work/bin"
cat >"$work/bin/gh" <<'SH'
#!/usr/bin/env bash
[ -z "${GH_FAIL:-}" ] || exit 1
case "$1 $2" in
  "repo view") echo o/r ;;
  "api --paginate") printf '%b' "$SUBS" ;;
  "issue close") echo "$*" >>"$WORK/closed" ;;
  api*) echo "$STATE" ;;
  *) exit 1 ;;
esac
SH
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH" WORK="$work" STATE=open SUBS=""

# expect <label> <exit> <stdout, lines joined by |> <args...>
expect() {
  local label="$1" want="$2" out_want="$3" out code
  shift 3
  out=$(bash "$here/spec.sh" "$@" 2>/dev/null)
  code=$?
  out=$(printf '%s' "$out" | paste -sd'|' -)
  if [ "$code" = "$want" ] && [ "$out" = "$out_want" ]; then echo "ok   $label"; else echo "FAIL $label: exit $code and '$out', want $want and '$out_want'"; failed=1; fi
}
U=https://github.com/o/r/issues

SUBS="open\tready-for-human,setup\t$U/3\tSet the key\nopen\tsetup\t$U/4\tOther\nclosed\tready-for-human\t$U/5\tDone one\n"
expect "ready lists the open ready-for-human sub-issues" 0 "$U/3 Set the key" ready '#2'
SUBS="open\tready-for-human\t$U/3\tSet the key\t0\nopen\tready-for-human\t$U/6\tCut over\t2\n" \
  expect "ready marks one an open issue still blocks" 0 "$U/3 Set the key|later: $U/6 Cut over" ready 2
SUBS="" expect "ready with no sub-issues" 0 "" ready o/r#2

expect "close leaves a spec with open sub-issues" 3 "open: $U/3 Set the key|open: $U/4 Other" close "$U/2"
SUBS="" expect "close leaves a spec with no sub-issues" 3 "o/r#2: no sub-issues, left open" close 2
[ ! -e "$work/closed" ] && echo "ok   nothing closed yet" || { echo "FAIL something was closed"; failed=1; }
SUBS="closed\t\t$U/3\tA\nclosed\tx\t$U/4\tB\n" expect "close closes a spec whose sub-issues are all closed" 0 "o/r#2: closed" close "$U/2"
if [ "$(cat "$work/closed" 2>/dev/null)" = "issue close 2 -R o/r --comment Every sub-issue is closed." ]; then echo "ok   gh issue close ran on o/r#2"; else echo "FAIL gh issue close ran as: $(cat "$work/closed" 2>/dev/null)"; failed=1; fi
STATE=closed expect "close on a closed spec" 0 "o/r#2: already closed" close o/r#2

expect "a bad mode" 2 "" open 2
expect "a spec that isn't an issue" 2 "" ready abc
expect "an issue URL whose owner isn't a GitHub name" 2 "" ready "https://github.com/o o/r/issues/2"
GH_FAIL=1 expect "gh failing" 1 "" ready o/r#2

exit $failed
