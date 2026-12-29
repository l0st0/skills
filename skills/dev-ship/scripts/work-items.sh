#!/usr/bin/env bash
# Prints the tickets /dev-ship works on, one per line as "<source> <ref>":
#   given <ref>    each argument, as given
#   spec|closes|refs <ref>   else the Spec:, Closes and Refs lines above the open PR body's first ## heading
#   commit <ref>   else each issue the branch's commits name since origin/<base>
# A ref is #n, owner/repo#n or an issue URL. Prints "none" when nothing names one.
# Usage: work-items.sh [ref ...]   (run on the branch, inside the repo)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
[ "${1:-}" = -- ] && shift
# The same forms as spec.sh and open-pr's check-body.sh accept; change the three together.
REF='([[:alnum:]_.-]+/[[:alnum:]_.-]+)?#[0-9]+|https://github\.com/[[:alnum:]_.-]+/[[:alnum:]_.-]+/issues/[0-9]+'

if [ $# -gt 0 ]; then
  for ref in "$@"; do echo "given $ref"; done
  exit 0
fi

found=$(gh pr view --json body -q .body 2>/dev/null | tr -d '\r' |
  sed -nE -e '/^##[[:space:]]/q' -e "s/^[[:space:]]*(Spec:|Closes|Refs)[[:space:]]+/\1 /Ip" |
  while read -r kind rest; do
    kind=$(printf '%s' "${kind%:}" | tr '[:upper:]' '[:lower:]')
    for ref in $(printf '%s\n' "$rest" | grep -oE "$REF"); do echo "$kind $ref"; done
  done)
if [ -n "$found" ]; then
  printf '%s\n' "$found" | awk '!seen[$0]++'
  exit 0
fi

base=$("$here/../../commit/scripts/base-branch.sh") || exit 1
git rev-parse -q --verify "origin/$base" >/dev/null || { echo "work-items.sh: no origin/$base to compare with" >&2; exit 1; }
found=$(git log --format=%B "origin/$base..HEAD" 2>/dev/null | grep -oE "$REF" | awk '!seen[$0]++' | sed 's/^/commit /')
if [ -n "$found" ]; then printf '%s\n' "$found"; else echo none; fi
