#!/usr/bin/env bash
# Usage: bash merge.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source "$here/gh-stub.sh" "$work"
failed=0
url=https://github.com/o/r/pull/7
tab=$'\t'
sha=abc1234def000000000000000000000000000000
pr_line() { printf '%s' "7${tab}${1:-OPEN}${tab}${2:-false}${tab}main${tab}${3:-feat/save}${tab}${sha}${tab}false${tab}$url${tab}${4:-feat(save): skip unchanged writes}"; }

# expect <label> <exit> <needle in output> <needle in gh.log, or ""> [merge.sh args]
expect() {
  local label="$1" want="$2" needle="$3" called="$4" out code
  shift 4
  : >"$STUB_LOG"
  out=$(bash "$here/merge.sh" "$@" 2>&1)
  code=$?
  if [ "$code" = "$want" ] && [[ $out == *"$needle"* ]] && { [ -z "$called" ] || grep -qF -- "$called" "$STUB_LOG"; }; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code, want $want, '$needle' and a gh call holding '$called'; output:"
    printf '%s\n' "$out" | sed 's/^/     /'
    sed 's/^/     gh /' "$STUB_LOG"
    failed=1
  fi
}
# never <label> <text no gh call may hold>
never() {
  if grep -qF -- "$2" "$STUB_LOG"; then echo "FAIL $1: a gh call holds '$2'"; failed=1; else echo "ok   $1"; fi
}

export STUB_PR STUB_COMMIT=feedc0ffee STUB_NUMBER=7
STUB_PR=$(pr_line)
expect "a green PR merges by squash, pinned to its head" 0 "merged PR #7 by squash at feedc0f into main" \
  "pr merge $url --squash --match-head-commit ${sha} --subject feat(save): skip unchanged writes (#7) --body $url" 7
expect "the head branch is deleted on GitHub" 0 "head feat/save" "api -X DELETE repos/o/r/git/refs/heads/feat/save" 7
never "no draft is readied" "pr ready"
expect "no argument reads the current branch's PR" 0 "merged PR #7" "pr view --json number -q .number"

STUB_PR=$(pr_line OPEN true)
expect "a draft is readied first" 0 "readied draft PR #7" "pr ready $url" 7

STUB_PR=$(pr_line MERGED)
expect "a PR that isn't OPEN ends the run" 1 "reads MERGED: nothing merged" "" 7
never "nothing merges a closed PR" "pr merge"

STUB_PR=$(pr_line)
STUB_ALLOWED="merge rebase" expect "a repo without squash asks for a method" 4 "doesn't allow squash" "" 7
never "nothing merges before the method is picked" "pr merge"
STUB_ALLOWED="merge rebase" expect "the methods the repo allows are named" 4 "allows: merge rebase" "" 7

STUB_PR=$(pr_line OPEN false release/2.0)
expect "a long-lived head asks for a method" 4 "release/2.0 is a long-lived branch" "" 7
expect "a merge commit is taken when asked" 0 "kept, since release/2.0 is a long-lived branch" "pr merge $url --merge --match-head-commit ${sha}" 7 --method merge
never "a long-lived head stays on GitHub" "api -X DELETE"

STUB_PR=$(pr_line OPEN false stack/base)
STUB_TARGETING=12 expect "a head other PRs target asks for a method" 4 "other PRs target stack/base" "pr list --repo o/r --base stack/base" 7

for title in 'feat!: drop the v1 api' 'Revert "fix(auth): refresh the session"' 'Revert "Revert "fix(auth): refresh the session""'; do
  STUB_PR=$(pr_line OPEN false feat/save "$title")
  expect "a repo on Conventional Commits takes the title $title" 0 "merged PR #7" "pr merge" 7
done
for title in 'Fix the session' 'Revert "Fix the session"'; do
  STUB_PR=$(pr_line OPEN true feat/save "$title")
  expect "a repo on Conventional Commits refuses the title $title" 3 "It reads: $title" "" 7
  never "a refused title readies no draft" "pr ready"
  never "a refused title waits for no checks" "pr checks"
  never "a refused title merges nothing" "pr merge"
done
STUB_COMMITS='[{"parents": [1], "commit": {"message": "Update a"}}, {"parents": [1], "commit": {"message": "fix: b"}}]' \
  expect "a repo with titles of its own keeps them" 0 "merged PR #7" "pr merge" 7
STUB_COMMITS='' expect "a history it can't read refuses no title" 0 "merged PR #7" "pr merge" 7
expect "a merge commit leaves the title alone" 0 "merged PR #7 by merge" "pr merge" 7 --method merge

STUB_PR=$(pr_line)
echo 1 >"$STUB_WATCHES"
expect "a failed check stops before the merge" 1 "a check failed on PR #7" "pr checks $url --watch" 7
never "nothing merges past a failed check" "pr merge"
printf '9\n9\n9\n' >"$STUB_WATCHES"
expect "a watch cut short three times asks for a rerun" 5 "run merge.sh again" "" 7
echo 2 >"$STUB_WATCHES"
expect "a cancelled watch stops without a rerun" 1 "cancelled on PR #7: nothing merged" "" 7
never "nothing merges past a cancelled watch" "pr merge"

# Green checks aren't enough: CI must have passed on the commit to merge. ci-green.test.sh has every other answer.
ci() { printf '{"workflow_runs": [{"path": ".github/workflows/ci.yml", "id": 1, "status": "%s", "conclusion": %s, "html_url": "https://run/1"}]}\n' "$1" "$2" >"$STUB_RUNS"; }
no_ci='{"data": {"repository": {"commit": {"oid": "a"}, "head": null, "base": null}}}'
no_checks="no checks reported on the 'feat/save' branch"
for args in "" "--admin" "--method merge"; do
  ci completed '"cancelled"'
  expect "a cancelled run stops the merge$args" 1 "CI isn't green on PR #7 at abc1234: nothing merged" "actions/runs?head_sha=${sha}" 7 $args
  never "nothing merges past a cancelled run$args" "pr merge"
  echo '{"workflow_runs": []}' >"$STUB_RUNS"
  expect "green checks from another app stop without a CI run$args" 1 "CI never ran on abc1234" "" 7 $args
  never "nothing merges without a CI run$args" "pr merge"
  STUB_CHECKS=$no_checks expect "no check where the repo has CI stops$args" 1 "nothing merged" "" 7 $args
  never "nothing merges unchecked$args" "pr merge"
  ci in_progress null
  expect "a run still going asks for a rerun$args" 5 "run merge.sh again" "" 7 $args
  never "nothing merges during a run$args" "pr merge"
done
STUB_RUNS_ERROR=1 expect "runs that can't be read stop the merge" 1 "nothing merged" "" 7
never "nothing merges on a failed read" "pr merge"
STUB_WORKFLOWS="<html>" expect "workflows that can't be read stop the merge" 1 "nothing merged" "" 7
never "nothing merges on unreadable workflows" "pr merge"
skips='{"path": ".github/workflows/lint.yml", "id": 1, "status": "completed", "conclusion": "success", "html_url": "https://run/1"}, {"path": ".github/workflows/test.yml", "id": 2, "status": "completed", "conclusion": "skipped", "html_url": "https://run/2"}'
export STUB_WORKFLOWS='{"data": {"repository": {"commit": {"oid": "a"}, "head": {"entries": [{"name": "lint.yml", "object": {"text": "on: pull_request"}}, {"name": "test.yml", "object": {"text": "on: pull_request"}}]}, "base": null}}}'
echo "{\"workflow_runs\": [$skips]}" >"$STUB_RUNS"
STUB_PR=$(pr_line OPEN true) expect "tests that skipped the draft stop the merge" 1 "hasn't run since: nothing merged" "" 7
never "nothing merges on a draft's skipped tests" "pr merge"
STUB_PR=$(pr_line) expect "a skip on a PR that was no draft is only named" 0 "test.yml was skipped" "pr merge" 7
{ echo "{\"workflow_runs\": [$skips]}"; echo "{\"workflow_runs\": [$skips, {\"path\": \".github/workflows/test.yml\", \"id\": 3, \"status\": \"completed\", \"conclusion\": \"success\", \"html_url\": \"https://run/3\"}]}"; } >"$STUB_RUNS"
STUB_PR=$(pr_line OPEN true) expect "a readied PR waits for the tests that skipped its draft" 0 "test.yml passed" "pr merge" 7
unset STUB_WORKFLOWS
rm -f "$STUB_RUNS"
STUB_PR="7${tab}OPEN${tab}false${tab}release/2.0${tab}feat/save${tab}${sha}${tab}false${tab}$url${tab}feat(save): skip unchanged writes" \
  expect "CI is asked about on the PR's own base" 0 "into release/2.0" "base=release/2.0:.github/workflows" 7
STUB_EVENTS='[{"event": "base_ref_changed", "created_at": "2026-12-26T11:00:00Z"}]' expect "a pass on the PR's old base stops the merge" 1 "nothing merged" "issues/7/events" 7
never "nothing merges on another base's pass" "pr merge"
STUB_WORKFLOWS=$no_ci STUB_CHECKS=$no_checks expect "a repo without CI merges, and says so" 0 "merges without CI" "pr merge" 7

STUB_MERGE_EXIT=1 STUB_MERGE_OUT="Head branch was modified" expect "a moved head stops the merge" 1 "Head branch was modified" "pr merge" 7
never "a refused merge deletes nothing" "api -X DELETE"
expect "--admin reaches gh" 0 "merged" "--admin" 7 --admin

# The merge commit reaches the checkout it ran from, when that is a checkout of the PR's repo.
(
  export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
  for name in O/R x/y; do
    git init -q --bare -b main "$work/hub/$name.git"
    git clone -q "$work/hub/$name.git" "$work/up/$name" 2>/dev/null
    (cd "$work/up/$name" && git switch -q -c main 2>/dev/null; git commit -q --allow-empty -m one && git push -q origin main) 2>/dev/null
    git clone -q "$work/hub/$name.git" "$work/clone/$name"
    (cd "$work/up/$name" && git commit -q --allow-empty -m two && git push -q origin main)
  done
)
# fetched <label> <repo> <commits origin/main must hold>
fetched() {
  cd "$work/clone/$2" && bash "$here/merge.sh" 7 >/dev/null 2>&1
  local count
  count=$(git rev-list --count origin/main)
  if [ "$count" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: origin/main holds $count commits, want $3"; failed=1; fi
}
fetched "the merge commit is fetched, whatever the case of origin's name" O/R 2
fetched "another repo's checkout is left alone" x/y 1

expect "a bad method is refused" 2 "takes squash, merge or rebase" "" 7 --method fast-forward
expect "an argument that isn't a PR is refused" 2 "is not a PR number or URL" "" seven
STUB_NUMBER="" expect "a branch without a PR is refused" 2 "no PR for the current branch" ""

exit $failed
