#!/usr/bin/env bash
# Brings the PR's base into the branch for /dev-ship, so the whole suite tests the code that will be on the base. A clean
# merge moves dev-verify's record to the new HEAD, since the suite proves the combination.
# Usage: level.sh [base]   (run on the branch, with a clean tree; base defaults to base-branch.sh's)
# Exit 0: already level. Exit 3: merged cleanly, the suite must run again. Exit 4: conflicts, listed; nothing changed.
# Exit 2: the tree isn't clean. Exit 1: git or the base failed; nothing changed.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
base=${1:-$("$here/../../commit/scripts/base-branch.sh")} || exit 1
git fetch -q origin "$base" || { echo "level.sh: can't fetch origin/$base" >&2; exit 1; }
tip=$(git rev-parse --verify -q "origin/$base^{commit}") || { echo "level.sh: no origin/$base" >&2; exit 1; }
if git merge-base --is-ancestor "$tip" HEAD; then
  echo "level with origin/$base"
  exit 0
fi
[ -z "$(git status --porcelain)" ] || { echo "level.sh: the tree has changes" >&2; exit 2; }

before=$(git rev-parse HEAD)
if ! out=$(git merge --no-edit "$tip" 2>&1); then
  conflicts=$(git diff --name-only --diff-filter=U)
  git merge --abort 2>/dev/null
  if [ -n "$conflicts" ]; then
    printf 'origin/%s conflicts with this branch in:\n%s\n' "$base" "$conflicts"
    exit 4
  fi
  printf 'level.sh: the merge failed:\n%s\n' "$out" >&2
  exit 1
fi
after=$(git rev-parse HEAD)

record=$(git rev-parse --absolute-git-dir)/dev-verify.md
if [ -f "$record" ]; then
  named=$(sed -n 's/^HEAD: *\([0-9a-f]\{7,\}\).*/\1/p' "$record" | head -1)
  if [ -n "$named" ] && [[ $before == "$named"* ]]; then
    moved=$(mktemp "${TMPDIR:-/tmp}/level.XXXXXX")
    sed -e "s/^HEAD: .*/HEAD: $after/" -e "s/^Base: .*/Base: $tip/" "$record" >"$moved" && cat "$moved" >"$record"
    rm -f -- "$moved"
    echo "Checks: the lines above ran at ${before:0:7}; /dev-ship then merged origin/$base at ${tip:0:7} with no conflict" >>"$record"
  fi
fi
echo "merged origin/$base at ${tip:0:7} into the branch, now at ${after:0:7}"
locks=$(git diff --name-only "$before" "$after" | grep -E '(^|/)(pnpm-lock\.yaml|package-lock\.json|yarn\.lock|bun\.lockb?|Cargo\.lock|uv\.lock|poetry\.lock|Pipfile\.lock|Gemfile\.lock|composer\.lock|go\.sum)$')
[ -z "$locks" ] || printf 'a lockfile changed, so install its dependencies again:\n%s\n' "$locks"
exit 3
