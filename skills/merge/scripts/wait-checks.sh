#!/usr/bin/env bash
# Waits for a PR's checks to finish, first giving a fresh push up to 90 s for its checks to register.
# Usage: wait-checks.sh [<pr number or URL>]   (no PR: the current branch's)
# Exit 0: every check passed. Exit 1: a check failed, and gh's output names it.
# Exit 2: the argument is not a PR number or URL, or the branch has no PR, so nothing was checked.
# Exit 3: no check registered in 90 s, so the branch runs none (a bot's release PR); at once in a repo without CI.
# Exit 6: gh's watch was cancelled (gh's exit 2), so nothing is known about the checks.
# Exit 7: gh's watch ended like a failed check three times while no check reads failed, as when the connection drops.
# Any other code is gh's own, after three watches cut short.
set -uo pipefail
source "$(dirname "$0")/pr-arg.sh"
pr_arg wait-checks.sh "$@"

# True only when no check can come: the PR's head holds no workflow, and none of the repo's last merged PRs had a check, so no
# outside app reports one either. A failed read is false, and the full wait stands.
without_ci() {
  local url head repo
  IFS=$'\t' read -r url head < <(gh pr view "$pr" --json url,headRefOid --jq '[.url, .headRefOid] | join("\t")' 2>/dev/null)
  [[ "${url:-}" == https://*/*/*/pull/* ]] && [ -n "${head:-}" ] || return 1
  repo=${url#https://*/}
  repo=${repo%/pull/*}
  [ "$(gh api graphql -f owner="${repo%/*}" -f name="${repo#*/}" -f head="$head" -f workflows="$head:.github/workflows" -f query='
    query($owner: String!, $name: String!, $head: GitObjectID!, $workflows: String!) {
      repository(owner: $owner, name: $name) {
        head: object(oid: $head) { oid }
        workflows: object(expression: $workflows) { oid }
        pullRequests(states: MERGED, last: 10) {
          nodes { commits(last: 1) { nodes { commit { statusCheckRollup { state } } } } }
        }
      }
    }' --jq '.data.repository | .head != null and .workflows == null and (.pullRequests.nodes | length > 0)
      and ([.pullRequests.nodes[].commits.nodes[].commit.statusCheckRollup | select(. != null)] | length == 0)' 2>/dev/null)" = true ]
}

asked=""
for _ in 1 2 3 4 5 6 7 8 9; do
  out=$(gh pr checks "$pr" 2>&1 || true)
  if [[ "$out" == *"no checks reported"* ]]; then
    if [ -z "$asked" ] && without_ci; then
      echo "no checks reported on PR $pr, in a repo without CI"
      exit 3
    fi
    asked=1
    sleep 10
    continue
  fi
  for _ in 1 2 3; do
    gh pr checks "$pr" --watch --fail-fast --interval 10
    code=$?
    case $code in
      0) exit 0 ;;
      1)
        # gh exits 1 for a dropped connection too, so only a check that reads failed counts as one.
        failed=$(gh pr checks "$pr" --json bucket -q '[.[] | select(.bucket == "fail" or .bucket == "cancel")] | length' 2>/dev/null)
        [ "${failed:-0}" = 0 ] || exit 1
        code=7
        sleep 10
        ;;
      2) echo "the check watch on PR $pr was cancelled" && exit 6 ;;
    esac
  done
  exit $code
done
echo "no checks reported on PR $pr after 90 s"
exit 3
