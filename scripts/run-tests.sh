#!/usr/bin/env bash
# Runs every skill script's test, each *.test.sh under skills/, eight at a time.
# Usage: run-tests.sh
# Exit 0: all passed. Exit 1: some failed, each named with the end of its output, or there are none to run.
set -uo pipefail
# A git hook's own GIT_DIR would point the throwaway repos the tests make at this one.
unset $(git rev-parse --local-env-vars)
cd "$(dirname "$0")/.." || exit 1
logs=$(mktemp -d "${TMPDIR:-/tmp}/run-tests.XXXXXX")
trap 'rm -rf -- "$logs"' EXIT
count=$(find skills -name '*.test.sh' | wc -l | tr -d ' ')
[ "$count" -gt 0 ] || { echo "run-tests.sh: no *.test.sh to run" >&2; exit 1; }
find skills -name '*.test.sh' -print0 | xargs -0 -n 1 -P 8 bash -c '
  if ! bash "$1" >"$0/$$" 2>&1 </dev/null; then printf "%s\n" "$1" >"$0/$$.failed"; fi' "$logs"
failed=0
for name in "$logs"/*.failed; do
  [ -e "$name" ] || continue
  failed=$((failed + 1))
  echo "failed: $(cat "$name")"
  grep -v '^ok' "${name%.failed}" | tail -20 | sed 's/^/  /'
done
echo "$((count - failed)) of $count test files passed"
[ $failed = 0 ]
