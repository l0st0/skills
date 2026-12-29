#!/usr/bin/env bash
# Usage: bash level.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/level-test.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

git init -q --bare -b main "$work/origin.git"
git clone -q "$work/origin.git" "$work/repo" 2>/dev/null
git clone -q "$work/origin.git" "$work/other" 2>/dev/null
cd "$work/repo"
git switch -q -c main 2>/dev/null
echo one >a.txt && git add -A && git commit -q -m init && git push -q origin main && git remote set-head origin main
record=.git/dev-verify.md

# upstream <file> <text>: another PR lands on origin/main
upstream() {
  (cd "$work/other" && git fetch -q && git switch -q -C main origin/main && echo "$2" >"$1" && git add -A && git commit -q -m "add $1" && git push -q origin main)
}
# expect <label> <exit> <text the output holds> [args...]
expect() {
  local label="$1" want="$2" text="$3" out code
  shift 3
  out=$(bash "$here/level.sh" "$@" 2>&1)
  code=$?
  if [ "$code" = "$want" ] && [[ $out == *"$text"* ]]; then echo "ok   $label"; else echo "FAIL $label: exit $code and '$out', want $want and '$text'"; failed=1; fi
}
# same <label> <got> <want>
same() {
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: '$2', want '$3'"; failed=1; fi
}

git switch -q -c feat && echo two >b.txt && git add -A && git commit -q -m feat
expect "level already" 0 "level with origin/main"

printf 'HEAD: %s\nBase: %s\nTests: passed, x, 3\n' "$(git rev-parse HEAD)" "$(git rev-parse origin/main)" >"$record"
upstream c.txt three
echo dirty >d.txt
expect "a dirty tree" 2 "the tree has changes"
rm d.txt
expect "a clean merge" 3 "merged origin/main"
same "the base's file arrived" "$(cat c.txt)" three
same "the record names the new HEAD" "$(sed -n 's/^HEAD: //p' "$record")" "$(git rev-parse HEAD)"
same "the record names the new base" "$(sed -n 's/^Base: //p' "$record")" "$(git rev-parse origin/main)"
same "the tests line stays" "$(grep -c '^Tests: passed, x, 3$' "$record")" 1
expect "level after the merge" 0 "level with origin/main"

echo later >e.txt && git add -A && git commit -q -m later
stale=$(cat "$record")
upstream pnpm-lock.yaml lock
expect "a lockfile change" 3 "pnpm-lock.yaml"
same "a stale record stays stale" "$(cat "$record")" "$stale"

echo ours >a.txt && git commit -q -am ours
upstream a.txt theirs
head=$(git rev-parse HEAD)
expect "a conflict" 4 "a.txt"
same "a conflict leaves HEAD" "$(git rev-parse HEAD)" "$head"
same "a conflict leaves the tree clean" "$(git status --porcelain)" ""
expect "a base origin lacks" 1 "can't fetch origin/nope" nope

exit $failed
