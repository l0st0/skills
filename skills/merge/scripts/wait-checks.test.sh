#!/usr/bin/env bash
# Usage: bash wait-checks.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source "$here/gh-stub.sh" "$work"
failed=0

# expect <label> <exit> <needle in output> <times gh pr checks --watch ran> [wait-checks.sh args]
expect() {
  local label="$1" want="$2" needle="$3" watches="$4" out code ran
  shift 4
  : >"$STUB_LOG"
  out=$(bash "$here/wait-checks.sh" "$@" 2>&1)
  code=$?
  ran=$(grep -c -- '--watch' "$STUB_LOG")
  if [ "$code" = "$want" ] && [[ $out == *"$needle"* ]] && [ "$ran" = "$watches" ]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code after $ran watches, want $want after $watches and '$needle'; output:"
    printf '%s\n' "$out" | sed 's/^/     /'
    failed=1
  fi
}

export STUB_NUMBER=7
echo 0 >"$STUB_WATCHES"
expect "green checks" 0 "" 1 7
echo 1 >"$STUB_WATCHES"
expect "a failed check" 1 "" 1 7
printf '1\n0\n' >"$STUB_WATCHES"
STUB_FAILING=0 expect "a dropped connection is watched again" 0 "" 2 7
printf '1\n0\n' >"$STUB_WATCHES"
STUB_FAILING="" expect "a dropped connection that fails the reading too" 0 "" 2 7
printf '1\n1\n1\n' >"$STUB_WATCHES"
STUB_FAILING=0 expect "three dropped connections aren't a failed check" 7 "" 3 7
printf '9\n0\n' >"$STUB_WATCHES"
expect "a watch cut short is watched again" 0 "" 2 7
printf '9\n9\n9\n' >"$STUB_WATCHES"
expect "three watches cut short give gh's code" 9 "" 3 7
echo 2 >"$STUB_WATCHES"
expect "a cancelled watch is not a bad argument" 6 "cancelled" 1 7
STUB_CHECKS="no checks reported on the 'x' branch" expect "no checks in 90 s" 3 "no checks reported on PR 7 after 90 s" 0 7
# slept <label> <times 10 s>
slept() {
  local ran
  ran=$(grep -c '^sleep 10' "$STUB_LOG")
  if [ "$ran" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1: slept $ran times, want $2"; failed=1; fi
}
slept "it waits nine times 10 s" 9

# repo <workflows at the head> <the last merged PRs, each a statusCheckRollup> [the head, when GitHub can't find it]
repo() {
  local head='{"oid": "abc1234def"}'
  jq -nc --argjson workflows "$1" --argjson rollups "$2" --argjson head "${3:-$head}" '{data: {repository: {head: $head, workflows: $workflows,
    pullRequests: {nodes: [$rollups[] | {commits: {nodes: [{commit: {statusCheckRollup: .}}]}}]}}}}'
}
none="no checks reported on the 'x' branch"
STUB_REPO=$(repo null '[null, null]') STUB_CHECKS=$none expect "a repo without CI" 3 "in a repo without CI" 0 7
slept "a repo without CI is not waited for" 0
STUB_REPO=$(repo '{"oid": "f00"}' '[null]') STUB_CHECKS=$none expect "a PR that adds the first workflow" 3 "after 90 s" 0 7
slept "a head with a workflow gets the full wait" 9
STUB_REPO=$(repo null '[null, {"state": "SUCCESS"}]') STUB_CHECKS=$none expect "checks from an app outside GitHub" 3 "after 90 s" 0 7
slept "a repo whose merged PRs had checks gets the full wait" 9
STUB_REPO=$(repo null '[]') STUB_CHECKS=$none expect "a repo with no merged PR" 3 "after 90 s" 0 7
slept "a repo with nothing to judge by gets the full wait" 9
STUB_REPO=$(repo null '[null]' null) STUB_CHECKS=$none expect "a head GitHub can't find" 3 "after 90 s" 0 7
slept "an unknown head gets the full wait" 9
expect "no argument watches the current branch's PR" 0 "" 1
if grep -q '^pr checks 7 --watch' "$STUB_LOG"; then echo "ok   the current branch's PR is 7"; else echo "FAIL the current branch's PR is 7"; failed=1; fi
expect "a URL" 0 "" 1 https://github.com/o/r/pull/7
expect "an argument that isn't a PR" 2 "is not a PR number or URL" 0 "#7"
expect "two arguments" 2 "usage:" 0 7 8
STUB_NUMBER="" expect "a branch without a PR" 2 "no PR for the current branch" 0

exit $failed
