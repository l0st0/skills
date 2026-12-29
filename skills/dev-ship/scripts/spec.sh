#!/usr/bin/env bash
# The spec's sub-issues, for /dev-ship.
# Usage: spec.sh ready <spec>   lists each open sub-issue labelled ready-for-human, as "<url> <title>", with "later: " before one
#                               an open issue still blocks
#        spec.sh close <spec>   closes the spec once it has sub-issues and every one is closed
# <spec>: #n or n (this checkout's repo), owner/repo#n, or an issue URL.
# Exit 0: done (close: the spec is closed, now or before). Exit 3: close left the spec open, each open sub-issue
# printed. Exit 2: bad arguments. Exit 1: gh failed.
set -uo pipefail
usage="usage: spec.sh ready|close <spec>"
[ $# -eq 2 ] && { [ "$1" = ready ] || [ "$1" = close ]; } || { echo "spec.sh: $usage" >&2; exit 2; }
mode=$1 spec=$2
# The same forms as work-items.sh and open-pr's check-body.sh accept, plus a bare n; change the three together.
if [[ "$spec" =~ ^https://github\.com/([[:alnum:]_.-]+/[[:alnum:]_.-]+)/issues/([0-9]+)$ ]]; then
  repo=${BASH_REMATCH[1]} n=${BASH_REMATCH[2]}
elif [[ "$spec" =~ ^([[:alnum:]_.-]+/[[:alnum:]_.-]+)#([0-9]+)$ ]]; then
  repo=${BASH_REMATCH[1]} n=${BASH_REMATCH[2]}
elif [[ "$spec" =~ ^#?([0-9]+)$ ]]; then
  n=${BASH_REMATCH[1]}
  repo=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null) || { echo "spec.sh: gh can't read this checkout's repo" >&2; exit 1; }
else
  echo "spec.sh: $spec is not an issue; $usage" >&2
  exit 2
fi

subs=$(gh api --paginate "repos/$repo/issues/$n/sub_issues" \
  --jq '.[] | [.state, (.labels | map(.name) | join(",")), .html_url, .title, (.issue_dependencies_summary.blocked_by // 0)] | @tsv' 2>/dev/null) ||
  { echo "spec.sh: gh can't read the sub-issues of $repo#$n" >&2; exit 1; }

if [ "$mode" = ready ]; then
  printf '%s\n' "$subs" | awk -F'\t' '$1 == "open" && ("," $2 ",") ~ /,ready-for-human,/ { print ($5 > 0 ? "later: " : "") $3, $4 }'
  exit 0
fi

state=$(gh api "repos/$repo/issues/$n" --jq .state 2>/dev/null) || { echo "spec.sh: gh can't read $repo#$n" >&2; exit 1; }
if [ "$state" = closed ]; then
  echo "$repo#$n: already closed"
  exit 0
fi
if [ -z "$subs" ]; then
  echo "$repo#$n: no sub-issues, left open"
  exit 3
fi
open=$(printf '%s\n' "$subs" | awk -F'\t' '$1 != "closed" { print "open:", $3, $4 }')
if [ -n "$open" ]; then
  printf '%s\n' "$open"
  exit 3
fi
gh issue close "$n" -R "$repo" --comment "Every sub-issue is closed." >/dev/null || { echo "spec.sh: gh can't close $repo#$n" >&2; exit 1; }
echo "$repo#$n: closed"
