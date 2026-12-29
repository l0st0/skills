#!/usr/bin/env bash
# Runs a repo's whole test suite once for /dev-ship where its CI doesn't, one landing at a time on this Mac, so it leaves room
# for the sessions beside it. A second landing waits here for the first.
# Usage: whole-suite.sh '<command>'   (run on the branch, with a clean tree; one quoted shell command, run from the repo's root)
# Exit 0: the suite passed. Exit 1: it failed. Exit 2: not one command, or the tree isn't clean, so nothing ran.
# Exit 75: another landing held the lock for an hour.
set -uo pipefail
[ $# -eq 1 ] && [[ $1 == *[![:space:]]* ]] || { echo "whole-suite.sh: nothing was tested: give the test command as one quoted argument; usage: whole-suite.sh '<command>'" >&2; exit 2; }
root=$(git rev-parse --show-toplevel) || exit 2
cd "$root" || exit 2
[ -z "$(git status --porcelain)" ] || { echo "whole-suite.sh: the tree has changes, so the run wouldn't test the commit that lands" >&2; exit 2; }
lock="$HOME/.cache/dev-flow/whole-suite.lock"
mkdir -p "$(dirname "$lock")"
# The suite's own exit code goes through a file, since the 75 for a held lock could be the suite's too.
result=$(mktemp "${TMPDIR:-/tmp}/whole-suite.XXXXXX")
trap 'rm -f -- "$result"' EXIT
# Either tool drops the lock when the run ends, killed runs included: lockf comes with macOS, flock with Linux.
wait=${WHOLE_SUITE_WAIT:-3600}
if command -v lockf >/dev/null; then locked=(lockf -k -t "$wait" "$lock"); else locked=(flock -E 75 -w "$wait" "$lock"); fi
"${locked[@]}" bash -c 'bash -c "$2"; echo $? >"$1"' whole-suite "$result" "$1"
code=$?
suite=$(cat "$result")
if [ "$suite" = 0 ]; then
  echo "whole-suite: passed at $(git rev-parse --short HEAD)"
elif [ -n "$suite" ] || [ $code != 75 ]; then
  echo "whole-suite: failed at $(git rev-parse --short HEAD)" >&2
  exit 1
else
  echo "whole-suite.sh: another landing still holds $lock" >&2
  exit 75
fi
