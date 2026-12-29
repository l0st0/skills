#!/usr/bin/env bash
# Usage: bash remove-worktree.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com \
  GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
# A project's own remover: it removes the worktree, then cleans up, which fails when CLEANUP_EXIT says so.
remover="$work/remover.sh"
printf '%s\n' '#!/usr/bin/env bash' 'git worktree remove "$1" || exit 1' 'echo "cleaned up after $1"' 'exit "${CLEANUP_EXIT:-0}"' >"$remover"
chmod +x "$remover"
failed=0

# expect <label> <exit> <needle> <directory to run from> [remove-worktree.sh args]
expect() {
  local label="$1" want="$2" needle="$3" from="$4" out code
  shift 4
  out=$(cd "$from" && bash "$here/remove-worktree.sh" "$@" 2>&1)
  code=$?
  if [ "$code" = "$want" ] && [[ $out == *"$needle"* ]]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code, want $want and '$needle'; output:"
    printf '%s\n' "$out" | sed 's/^/     /'
    failed=1
  fi
}

git init -q -b main "$work/repo"
cd "$work/repo"
git commit -q --allow-empty -m init
git worktree add -q -b feat "$work/wt"
main=$(pwd -P)

expect "the shell inside the worktree" 3 "cd $main && $here/remove-worktree.sh feat && $here/return-to-base.sh <pr>" "$work/wt/" feat
expect "it says what to do when the shell can't leave" 3 "keep the worktree and report the command" "$work/wt/" feat
[ -d "$work/wt" ] && echo "ok   it stays while the shell is in it" || { echo "FAIL it stays while the shell is in it"; failed=1; }
touch "$work/wt/new.txt"
expect "a worktree with changes stays" 1 "kept $work/wt" "$work/repo" feat
[ -d "$work/wt" ] && echo "ok   its folder is still there" || { echo "FAIL its folder is still there"; failed=1; }
rm "$work/wt/new.txt"
expect "a clean worktree goes" 0 "removed $work/wt" "$work/repo" feat
[ ! -d "$work/wt" ] && echo "ok   its folder is gone" || { echo "FAIL its folder is gone"; failed=1; }
git worktree add -q -b inside "$work/wt2"
out=$(cd "$work/wt2" && bash -c "cd $main && bash $here/remove-worktree.sh inside" 2>&1)
[ ! -d "$work/wt2" ] && echo "ok   the command it gives, run from inside, removes it" || { echo "FAIL the command it gives, run from inside: $out"; failed=1; }
git worktree add -q -b own "$work/wt3"
expect "the command it gives keeps the project's remover" 3 "remove-worktree.sh own $remover &&" "$work/wt3" own "$remover"
expect "a project's own remover does the work" 0 "cleaned up after $work/wt3" "$work/repo" own "$remover"
git worktree add -q -b half "$work/wt4"
CLEANUP_EXIT=1 expect "a cleanup that fails is reported" 1 "cleanup failed" "$work/repo" half "$remover"
expect "a remover that can't run" 2 "can't run $work/nope.sh" "$work/repo" half "$work/nope.sh"
expect "no worktree holds the branch" 0 "no worktree holds feat" "$work/repo" feat
expect "the main worktree holds the branch" 0 "nothing to remove" "$work/repo" main
expect "no argument" 2 "usage:" "$work/repo"
expect "outside a repo" 2 "remove-worktree.sh:" "$work" feat

exit $failed
