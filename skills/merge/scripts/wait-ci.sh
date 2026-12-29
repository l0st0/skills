#!/usr/bin/env bash
# Waits for CI on the commit checked out here, once it is pushed to its PR, so a run on an earlier push never counts.
# Usage: wait-ci.sh [<pr number or URL>]   (no PR: the current branch's)
# Exit 0: CI passed on HEAD. Exit 1: it failed or never ran on HEAD; the output names the run. Exit 2: bad argument, or no PR.
# Exit 3: the repo has no CI for PRs. Exit 4: HEAD isn't pushed to the PR. Exit 5: still running or cut short; run it again.
set -uo pipefail
here=$(dirname "$0")
source "$here/pr-arg.sh"
pr_arg wait-ci.sh "$@"
sha=$(git rev-parse HEAD) || exit 2
# GitHub moves the PR to a fresh push a few seconds late.
for _ in 1 2 3 4 5 6; do
  IFS=$'\t' read -r head base url < <(gh pr view "$pr" --json headRefOid,baseRefName,url --jq '[.headRefOid, .baseRefName, .url] | join("\t")' 2>/dev/null)
  [ "${head:-}" != "$sha" ] || break
  sleep 5
done
[ "${head:-}" = "$sha" ] || { echo "PR $pr is at ${head:0:7}, not at HEAD ${sha:0:7}: push first"; exit 4; }
repo=${url#https://*/}
number=${url##*/pull/}
repo=${repo%/pull/*}
bash "$here/wait-checks.sh" "$url"
case $? in
  0 | 3) ;;
  1)
    # The run goes on after a job failed, and GitHub shows its log and reruns it only once it has ended.
    gh pr checks "$url" --watch --interval 10 >/dev/null 2>&1
    bash "$here/ci-green.sh" "$repo" "$sha" "$base" "$number"
    echo "a check is red on PR #$number at ${sha:0:7}: gh run view <run id> --log-failed shows why"
    exit 1
    ;;
  *) echo "the check watch on PR $pr was cut short: run wait-ci.sh again" && exit 5 ;;
esac
bash "$here/ci-green.sh" "$repo" "$sha" "$base" "$number"
