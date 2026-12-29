#!/usr/bin/env bash
# Removes the worktree that holds a branch, so nothing holds the branch after its merge, with git worktree remove or the
# project's own remover, a script that takes the worktree's path and may clean up more, such as its database.
# Usage: remove-worktree.sh <branch> [<remover>]   (run from the main worktree)
# Exit 0: removed, or no worktree but the main one holds the branch.
# Exit 1: git refused, as for a worktree with changes, and it stays; or the worktree went but the remover's cleanup failed. The output shows why.
# Exit 2: no branch given, a remover that can't run, or not inside a git repo.
# Exit 3: the shell sits inside the worktree; the output gives the one command that leaves and removes it.
set -uo pipefail
[ $# -eq 1 ] || [ $# -eq 2 ] || { echo "remove-worktree.sh: usage: remove-worktree.sh <branch> [<remover>]" >&2; exit 2; }
branch="$1" remover="${2:-}"
[ -z "$remover" ] || [ -x "$remover" ] || { echo "remove-worktree.sh: can't run $remover" >&2; exit 2; }
list=$(git worktree list --porcelain 2>&1) || { echo "remove-worktree.sh: $list" >&2; exit 2; }
main="" holder="" path=""
while IFS= read -r line; do
  case "$line" in
    "worktree "*) path=${line#worktree }; [ -n "$main" ] || main=$path ;;
    "branch refs/heads/$branch") holder=$path ;;
  esac
done <<<"$list"
if [ -z "$holder" ]; then
  echo "no worktree holds $branch"
  exit 0
fi
if [ "$holder" = "$main" ]; then
  echo "$branch is checked out in the main worktree, $main: nothing to remove"
  exit 0
fi
real=$(cd "$holder" 2>/dev/null && pwd -P) || real=$holder
case "$(pwd -P)/" in
  "$real"/*)
    here=$(cd "$(dirname "$0")" && pwd -P)
    echo "the shell sits in $holder. Call ExitWorktree with action keep (its no-op error is fine), then run this as one Bash command, since a cd alone is undone:"
    echo "cd $main && $here/remove-worktree.sh $branch${remover:+ $remover} && $here/return-to-base.sh <pr>"
    echo "If that is refused too, keep the worktree and report the command for the user to run."
    exit 3
    ;;
esac
remove() {
  if [ -n "$remover" ]; then "$remover" "$1"; else git -C "$main" worktree remove "$1"; fi
}
if out=$(remove "$holder" 2>&1); then
  [ -z "$out" ] || echo "$out"
  echo "removed $holder"
  exit 0
fi
echo "$out"
[ -d "$holder" ] || { echo "the worktree went but the remover's cleanup failed: report what it says above"; exit 1; }
git -C "$holder" status --short 2>/dev/null
echo "kept $holder: report its changes and leave it"
exit 1
