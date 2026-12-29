#!/usr/bin/env bash
# Runs a repo's whole test suite once for /dev-ship where its CI doesn't, one landing at a time on this Mac, so it leaves room
# for the sessions beside it. A second landing waits here for the first.
# Usage: whole-suite.sh <command> [args...]   (run on the branch, with a clean tree; the command runs from the repo's root)
# Exit 0: the suite passed. Exit 1: it failed. Exit 2: no command, or the tree isn't clean, so nothing ran.
# Exit 75: another landing held the lock for an hour.
set -uo pipefail
[ $# -gt 0 ] || { echo "whole-suite.sh: no test command, so nothing was tested; usage: whole-suite.sh <command> [args...]" >&2; exit 2; }
root=$(git rev-parse --show-toplevel) || exit 2
cd "$root" || exit 2
[ -z "$(git status --porcelain)" ] || { echo "whole-suite.sh: the tree has changes, so the run wouldn't test the commit that lands" >&2; exit 2; }
command -v -- "$1" >/dev/null || { echo "whole-suite.sh: no command named $1, so nothing was tested" >&2; exit 2; }
lock="$HOME/.cache/dev-flow/whole-suite.lock"
mkdir -p "$(dirname "$lock")"
# The suite's own exit code goes through a file, since lockf's 75 for a held lock could be the suite's too.
result=$(mktemp "${TMPDIR:-/tmp}/whole-suite.XXXXXX")
trap 'rm -f -- "$result"' EXIT
# lockf drops the lock when the run ends, killed runs included.
lockf -k -t "${WHOLE_SUITE_WAIT:-3600}" "$lock" bash -c 'out=$1; shift; "$@"; echo $? >"$out"' whole-suite "$result" "$@"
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
