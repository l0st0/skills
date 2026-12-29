#!/usr/bin/env bash
# Closes the tickets a merged PR's Closes lines name, when its base isn't the default branch, the only one GitHub closes them for.
# Usage: close-tickets.sh   (run once, on the merged branch: a second run would close a ticket /dev-ship reopened since)
# Exit 0: each is closed, now or before, or GitHub does it. Exit 1: the PR isn't merged, or gh failed on a ticket it names.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
read -r state pr base < <(gh pr view --json state,number,baseRefName -q '"\(.state) \(.number) \(.baseRefName)"' 2>/dev/null) || true
[ "${state:-}" = MERGED ] || { echo "close-tickets.sh: this branch's PR reads ${state:-nothing}, not MERGED" >&2; exit 1; }
default=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null) || { echo "close-tickets.sh: gh can't read the default branch" >&2; exit 1; }
if [ "$base" = "$default" ]; then
  echo "#$pr merged into $default: GitHub closes its tickets"
  exit 0
fi
failed=0
while read -r kind ref; do
  [ "$kind" = closes ] || continue
  case "$ref" in
    https://*) issue=("$ref") ;;
    */*#*) issue=("${ref#*#}" -R "${ref%%#*}") ;;
    *) issue=("${ref#\#}") ;;
  esac
  state=$(gh issue view "${issue[@]}" --json state -q .state 2>/dev/null)
  if [ "$state" = CLOSED ]; then
    echo "$ref: already closed"
  elif [ "$state" = OPEN ] && gh issue close "${issue[@]}" --comment "Landed on $base in #$pr." >/dev/null; then
    echo "$ref: closed"
  else
    echo "close-tickets.sh: gh can't close $ref" >&2
    failed=1
  fi
done < <("$here/work-items.sh")
exit $failed
