#!/usr/bin/env bash
# Usage: bash ci-green.test.sh   (prints one line per case, exits 1 when one fails). Covers wait-ci.sh too.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source "$here/gh-stub.sh" "$work"
failed=0
sha=abc1234def000000000000000000000000000000

# expect <label> <exit> <needle in output> <script> [args]
expect() {
  local label="$1" want="$2" needle="$3" out code
  shift 3
  : >"$STUB_LOG"
  out=$(bash "$here/$1" "${@:2}" 2>&1)
  code=$?
  if [ "$code" = "$want" ] && [[ $out == *"$needle"* ]]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code, want $want and '$needle'; output:"
    printf '%s\n' "$out" | sed 's/^/     /'
    failed=1
  fi
}
green() { expect "$1" "$2" "$3" ci-green.sh o/r "$sha" release/2.0 7; }
# asked <label> <text a gh call must hold>...
asked() {
  local label="$1" text
  shift
  for text; do
    grep -qF -- "$text" "$STUB_LOG" || { echo "FAIL $label: no gh call holds '$text'"; sed 's/^/     gh /' "$STUB_LOG"; failed=1; return; }
  done
  echo "ok   $label"
}
# run <file> <id> <status> <conclusion, or null>, and runs <run>...: one line of the answers GitHub gives in turn
run() { jq -nc --arg f "$1" --argjson id "$2" --arg s "$3" --arg c "$4" '{path: ".github/workflows/\($f)", id: $id, status: $s, conclusion: (if $c == "null" then null else $c end), created_at: "2026-12-26T10:00:0\($id)Z", html_url: "https://run/\($id)"}'; }
runs() { printf '%s\n' "$@" | jq -sc '{workflow_runs: .}'; }
none='{"workflow_runs": []}'
# files <head: name=text>... -- <base: name=text>...
files() {
  local side=head head='[]' base='[]' entry
  for arg; do
    [ "$arg" != -- ] || { side=base; continue; }
    entry=$(jq -nc --arg n "${arg%%=*}" --arg t "${arg#*=}" '{name: $n, object: {text: $t}}')
    if [ $side = head ]; then head=$(jq -c ". + [$entry]" <<<"$head"); else base=$(jq -c ". + [$entry]" <<<"$base"); fi
  done
  jq -nc --argjson h "$head" --argjson b "$base" '{data: {repository: {commit: {oid: "a"}, head: {entries: $h}, base: {entries: $b}}}}'
}
pr=$'on:\n  pull_request:'

green "CI passed" 0 "ci.yml passed on abc1234: https://run/1"
asked "it asks for PR runs on the commit, and for the workflows of the commit and of the base" \
  "actions/runs?head_sha=$sha&event=pull_request&" "head=$sha:.github/workflows" "base=release/2.0:.github/workflows" "head=o:feat/save"
same() { printf '[{"number": 7, "head": {"sha": "%s"}, "base": {"ref": "release/2.0"}}, {"number": 8, "head": {"sha": "%s"}, "base": {"ref": "%s"}}]' "$sha" "$1" "$2"; }
STUB_SAME_HEAD=$(same "$sha" dev) green "a PR into another base with the same commit" 1 "#8 has the same commit"
STUB_SAME_HEAD=$(same "$sha" release/2.0) green "an earlier PR into the same base" 0 "ci.yml passed"
STUB_SAME_HEAD=$(same 0123 dev) green "another PR of the branch at another commit" 0 "ci.yml passed"
STUB_SAME_HEAD="<html>" green "PRs that can't be read" 1 "unknown"
STUB_SAME_HEAD="" green "an empty answer about PRs" 1 "unknown"
STUB_LABEL="" green "a head that can't be read" 1 "unknown"
for event in base_ref_changed automatic_base_change_succeeded; do
  STUB_EVENTS='[{"event": "'$event'", "created_at": "2026-12-26T10:05:00Z"}]' green "a base changed after the run ($event)" 1 "moved to release/2.0 after CI ran"
  STUB_EVENTS='[{"event": "'$event'", "created_at": "2026-12-26T09:00:00Z"}]' green "a base changed before the run ($event)" 0 "ci.yml passed"
done
STUB_EVENTS="" green "an empty answer about events" 1 "unknown"
STUB_EVENTS='<html>' green "events that can't be read" 1 "unknown"
for conclusion in failure cancelled timed_out action_required startup_failure stale neutral; do
  runs "$(run ci.yml 1 completed $conclusion)" >"$STUB_RUNS"
  green "a run that ended $conclusion" 1 "ci.yml ended $conclusion on abc1234"
done
runs "$(run ci.yml 1 completed skipped)" >"$STUB_RUNS"
green "a skipped run is no pass" 1 "CI never ran"
runs "$(run ci.yml 2 completed failure)" "$(run ci.yml 1 completed success)" >"$STUB_RUNS"
green "the newest run counts, not an older pass" 1 "ended failure"
runs "$(run ci.yml 1 completed failure)" "$(run ci.yml 2 completed success)" >"$STUB_RUNS"
green "the newest run counts, not an older failure" 0 "https://run/2"
runs "$(run ci.yml 1 in_progress null)" >"$STUB_RUNS"
green "a run still going" 5 "ci.yml is in_progress"
{ runs "$(run ci.yml 1 in_progress null)"; runs "$(run ci.yml 1 completed success)"; } >"$STUB_RUNS"
green "a run GitHub closes a moment late" 0 "ci.yml passed"
{ echo "$none"; runs "$(run ci.yml 1 completed success)"; } >"$STUB_RUNS"
green "a run GitHub lists a moment late" 0 "ci.yml passed"
echo "$none" >"$STUB_RUNS"
green "no run on the commit" 1 "CI never ran on abc1234"
runs "$(run preview.yml 1 completed success)" >"$STUB_RUNS"
STUB_WORKFLOWS=$(files "ci.yml=$pr" "preview.yml=$pr") green "another workflow doesn't stand in for ci.yml" 1 "CI never ran"
STUB_WORKFLOWS=$(files "preview.yml=$pr") green "a repo whose PR workflow has another name" 0 "preview.yml passed"
echo "$none" >"$STUB_RUNS"
STUB_WORKFLOWS=$(files -- "ci.yml=$pr") green "a PR that deletes the workflow" 1 "CI never ran"
STUB_WORKFLOWS=$(files "ci.yml=$pr" --) green "a PR that adds the workflow" 1 "CI never ran"
STUB_WORKFLOWS=$(files) green "a repo without workflows" 3 "no workflow that runs on a PR"
STUB_WORKFLOWS=$(files $'deploy.yml=on:\n  push: # not pull_request' -- $'deploy.yml=on: push') green "a repo that only deploys on a push" 3 "no workflow that runs on a PR"
STUB_WORKFLOWS='{"data": {"repository": {"commit": null}}}' green "a commit GitHub doesn't have" 1 "unknown"
STUB_WORKFLOWS='<html>' green "workflows that can't be read" 1 "unknown"
STUB_RUNS_ERROR=1 green "runs that can't be read" 1 "unknown"
rm -f "$STUB_RUNS"
expect "a short sha is refused" 2 "usage:" ci-green.sh o/r abc1234 main 7

git init -q -b feat "$work/repo" && cd "$work/repo" || exit 1
GIT_CONFIG_GLOBAL=/dev/null git -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
export STUB_HEAD STUB_NUMBER=7
STUB_HEAD=$(git rev-parse HEAD)
expect "wait-ci: green on HEAD" 0 "ci.yml passed" wait-ci.sh
asked "wait-ci: it asks about HEAD and the PR's base" "actions/runs?head_sha=$STUB_HEAD&" "base=release/2.0:.github/workflows" "issues/7/events"
printf '1\n1\n' >"$STUB_WATCHES"
runs "$(run ci.yml 1 completed failure)" >"$STUB_RUNS"
expect "wait-ci: a red check names its run" 1 "ci.yml ended failure on ${STUB_HEAD:0:7}: https://run/1" wait-ci.sh 7
if [ "$(grep -c -- --watch "$STUB_LOG")" = 2 ]; then echo "ok   wait-ci: a red run is waited to its end"; else echo "FAIL wait-ci: a red run is waited to its end"; failed=1; fi
rm -f "$STUB_RUNS"
echo 1 >"$STUB_WATCHES"
expect "wait-ci: another app's red check stays red" 1 "a check is red on PR #7" wait-ci.sh 7
echo 9 >"$STUB_WATCHES"; echo 9 >>"$STUB_WATCHES"; echo 9 >>"$STUB_WATCHES"
expect "wait-ci: a watch cut short" 5 "run wait-ci.sh again" wait-ci.sh 7
STUB_WORKFLOWS=$(files) STUB_CHECKS="no checks reported on the 'feat' branch" expect "wait-ci: a repo without CI" 3 "no workflow" wait-ci.sh 7
STUB_HEAD=$sha expect "wait-ci: a PR behind HEAD never counts" 4 "push first" wait-ci.sh 7
if grep -q -- --watch "$STUB_LOG"; then echo "FAIL wait-ci: an older commit's checks are watched"; failed=1; else echo "ok   wait-ci: an older commit's checks aren't watched"; fi
STUB_NUMBER="" expect "wait-ci: a branch without a PR" 2 "no PR" wait-ci.sh

runs "$(run lint.yml 1 completed success)" >"$STUB_RUNS"
STUB_WORKFLOWS=$(files "lint.yml=$pr" "test.yml=$pr" --) green "a workflow that didn't run is named" 0 "test.yml didn't run on abc1234"
runs "$(run unit-test.yml 1 completed success)" >"$STUB_RUNS"
STUB_WORKFLOWS=$(files "unit-test.yml=$pr" "test.yml=$pr" --) green "one whose name ends another's is named too" 0 "
test.yml didn't run on abc1234"
runs "$(run lint.yml 1 completed success)" "$(run test.yml 2 completed skipped)" >"$STUB_RUNS"
STUB_WORKFLOWS=$(files "lint.yml=$pr" "test.yml=$pr" --) green "a workflow that was skipped is named" 0 "test.yml was skipped on abc1234"

exit $failed
