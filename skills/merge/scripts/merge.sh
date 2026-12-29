#!/usr/bin/env bash
# Merges a PR once CI passed on its head commit: readies a draft, waits for the checks, merges by squash or the method given,
# pinned to the head commit it read, and deletes the head branch on GitHub unless it is long-lived.
# Usage: merge.sh [<pr number or URL>] [--method squash|merge|rebase] [--admin]   (no PR: the current branch's)
# Exit 0: merged; the last line names the method, the merge commit, the base and the head.
# Exit 1: stop and report the output: the PR isn't OPEN, a check failed, CI didn't pass on the head commit or can't be read,
# the check watch was cancelled, or GitHub refused the merge. No option skips CI; only a repo without CI for PRs merges without it.
# Exit 2: bad arguments, or no PR for the current branch.
# Exit 3: the PR title isn't Conventional Commits, in a repo whose base uses them; nothing ran.
# Exit 4: squash doesn't fit; the output names why and the methods the repo allows.
# Exit 5: the check watch was cut short, or CI is still running; run it again.
set -uo pipefail
here=$(dirname "$0")
source "$here/pr-arg.sh"
method="" admin="" rest=()
while [ $# -gt 0 ]; do
  case "$1" in
    --method) method="${2:-}" && shift $(($# > 1 ? 2 : 1)) ;;
    --admin) admin=--admin && shift ;;
    *) rest+=("$1") && shift ;;
  esac
done
case "$method" in "" | squash | merge | rebase) ;; *) echo "merge.sh: --method takes squash, merge or rebase" >&2 && exit 2 ;; esac
pr_arg merge.sh ${rest[@]+"${rest[@]}"}

IFS=$'\t' read -r number state draft base head sha cross url title < <(gh pr view "$pr" \
  --json number,state,isDraft,baseRefName,headRefName,headRefOid,isCrossRepository,url,title \
  --jq '[.number, .state, .isDraft, .baseRefName, .headRefName, .headRefOid, .isCrossRepository, .url, .title] | map(tostring) | join("\t")' 2>/dev/null)
[ -n "${number:-}" ] || { echo "merge.sh: can't read PR $pr"; exit 1; }
[ "$state" = OPEN ] || { echo "PR #$number reads $state: nothing merged"; exit 1; }
repo=${url#https://*/}
repo=${repo%/pull/*}

long_lived=""
if [[ $head =~ ^(main|master|dev|develop|staging|release/.+)$ ]]; then
  long_lived="$head is a long-lived branch"
elif [ -n "$(gh pr list --repo "$repo" --base "$head" --state open --json number -q '.[].number' 2>/dev/null)" ]; then
  long_lived="other PRs target $head"
fi
if [ -z "$method" ]; then
  allowed=$(gh repo view "$repo" --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed \
    --jq '[(select(.squashMergeAllowed) | "squash"), (select(.mergeCommitAllowed) | "merge"), (select(.rebaseMergeAllowed) | "rebase")] | join(" ")' 2>/dev/null)
  why=()
  [[ " $allowed " == *" squash "* ]] || why+=("$repo doesn't allow squash merges")
  [ -z "$long_lived" ] || why+=("$long_lived: squashing orphans its commits and its next PR conflicts, so a merge commit fits")
  if [ ${#why[@]} -gt 0 ]; then
    echo "squash doesn't fit PR #$number:"
    printf '  %s\n' "${why[@]}"
    echo "the repo allows: ${allowed:-unknown}; run again with --method <method>"
    exit 4
  fi
  method=squash
fi

# The squash takes the title as its commit. Any number of Revert " wrappers is GitHub's own Revert button at work.
conventional='^(Revert ")*(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._/,-]+\))?!?: [^ ]'
# The base's own history says whether the repo uses them: more than half of its last commits, merge commits aside.
uses_conventional() {
  local subjects count
  subjects=$(gh api -X GET "repos/$repo/commits" -f sha="$base" -f per_page=30 --jq '.[] | select((.parents | length) < 2) | .commit.message | split("\n")[0]' 2>/dev/null) || return 1
  [ -n "$subjects" ] || return 1
  count=$(printf '%s\n' "$subjects" | grep -cE "$conventional")
  [ $((count * 2)) -gt "$(printf '%s\n' "$subjects" | wc -l)" ]
}
if [ "$method" = squash ] && ! printf '%s' "$title" | grep -qE "$conventional" && uses_conventional; then
  echo "PR #$number's title isn't Conventional Commits, such as fix(auth): refresh the session. It reads: $title"
  echo "retitle it with gh pr edit $url --title '<title>', then run merge.sh again"
  exit 3
fi

if [ "$draft" = true ]; then
  gh pr ready "$url" >/dev/null 2>&1 || { echo "gh pr ready failed on PR #$number"; exit 1; }
  echo "readied draft PR #$number"
  readied=1
fi

bash "$here/wait-checks.sh" "$url"
case $? in
  # No check in 90 s (3) is for ci-green.sh to judge.
  0 | 3) ;;
  1) echo "a check failed on PR #$number: nothing merged" && exit 1 ;;
  6) echo "the check watch was cancelled on PR #$number: nothing merged" && exit 1 ;;
  *) echo "the check watch on PR #$number was cut short: run merge.sh again" && exit 5 ;;
esac
# The watch reads the PR's newest commit and every app's checks, so the commit to merge is asked for by name.
ci=$(bash "$here/ci-green.sh" "$repo" "$sha" "$base" "$number")
code=$?
# A workflow that skips drafts starts only now that the PR is readied, so its skipped run says nothing.
if [ -n "${readied:-}" ] && [ $code = 0 ]; then
  for _ in 1 2 3 4 5 6 7 8 9; do
    [[ $ci == *" was skipped on "* ]] || break
    sleep 10
    ci=$(bash "$here/ci-green.sh" "$repo" "$sha" "$base" "$number")
    code=$?
    [ $code = 0 ] || break
  done
fi
echo "$ci"
if [ -n "${readied:-}" ] && [ $code = 0 ] && [[ $ci == *" was skipped on "* ]]; then
  echo "PR #$number was a draft until now, and a workflow that skipped it hasn't run since: nothing merged. Run merge.sh again once it ran, or when it isn't needed"
  exit 1
fi
case $code in
  0) ;;
  3) echo "PR #$number merges without CI" ;;
  5) echo "CI is still running on PR #$number: run merge.sh again" && exit 5 ;;
  *) echo "CI isn't green on PR #$number at ${sha:0:7}: nothing merged" && exit 1 ;;
esac

args=("--$method" --match-head-commit "$sha")
[ "$method" != squash ] || args+=(--subject "$title (#$number)" --body "$url")
[ -z "$admin" ] || args+=("$admin")
if ! out=$(gh pr merge "$url" "${args[@]}" 2>&1); then
  echo "$out"
  echo "GitHub refused to merge PR #$number at ${sha:0:7}: nothing merged. When the head moved past ${sha:0:7}, report its new commits: they haven't been through the checks."
  exit 1
fi
if [ -z "$long_lived" ] && [ "$cross" = false ]; then
  gh api -X DELETE "repos/$repo/git/refs/heads/$head" >/dev/null 2>&1 || true
fi
# The merge commit exists only on GitHub so far, and a deploy watch run from this checkout needs it.
origin=$(git remote get-url origin 2>/dev/null | tr '[:upper:]' '[:lower:]')
wanted=$(printf '%s' "$repo" | tr '[:upper:]' '[:lower:]')
[[ ${origin%.git} != *[/:]"$wanted" ]] || git fetch -q origin "$base" 2>/dev/null || true
commit=$(gh pr view "$url" --json mergeCommit -q .mergeCommit.oid 2>/dev/null)
echo "merged PR #$number by $method at ${commit:0:7} into $base; head $head${long_lived:+ kept, since $long_lived}"
