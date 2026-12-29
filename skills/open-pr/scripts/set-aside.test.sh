#!/usr/bin/env bash
# Usage: bash set-aside.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/set-aside.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got '$2', want '$3'"; failed=1; fi; }
run() { bash "$here/set-aside.sh" "$@" >/dev/null 2>&1; echo $?; }
state() { git status --porcelain -uall; git diff; git diff --cached; }

cd "$work" && git init -q -b main main && cd main
printf 'a\n' >split.txt; printf 'a\n' >edited.txt; printf 'a\n' >gone.txt; printf 'a\n' >other.txt
git add -A && git commit -q -m init
git worktree add -q -b feat "$work/tree" && cd "$work/tree"
printf 'b\n' >split.txt && git add split.txt && printf 'c\n' >>split.txt
printf 'b\n' >edited.txt; rm gone.txt
printf 'n\n' >added.txt && git add added.txt && printf 'n2\n' >>added.txt
mkdir config && printf 'k\n' >'config/api key.pem' && chmod 600 'config/api key.pem'
printf 'b\n' >other.txt
before=$(state)

check "sets every kind of change aside" "$(run split.txt edited.txt gone.txt added.txt 'config/api key.pem')" 0
check "only the unnamed change is left" "$(git status --porcelain -uall)" " M other.txt"
check "a second run refuses" "$(run other.txt)" 1
git cat-file -e "$(printf 'k\n' | git hash-object --stdin)" 2>/dev/null; check "a secret stays out of git's objects" "$?" 1
check "the shared stash stays empty" "$(git stash list)" ""
printf 'commit\n' >new.txt && git add new.txt && git commit -q -m new
check "restores after a commit" "$(run --restore)" 0
check "content and staging are as before" "$(state)" "$before"
check "permissions are as before" "$(ls -l 'config/api key.pem' | cut -c1-10)" "-rw-------"
check "nothing waits after a restore" "$(run --restore)" 1
check "a path without a change" "$(run new.txt)" 1
check "a folder" "$(run config)" 1
check "a refused run changes nothing" "$(state)" "$before"
check "no argument" "$(run)" 2
check "outside a repo" "$(cd "$work" && run a)" 2

exit $failed
