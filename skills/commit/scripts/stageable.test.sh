#!/usr/bin/env bash
# Usage: bash stageable.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/stageable.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

# has <label> <output> <line>: the output holds the line exactly
has() {
  if printf '%s\n' "$2" | grep -qxF -- "$3"; then echo "ok   $1"; else echo "FAIL $1: no line '$3' in:"; printf '%s\n' "$2" | sed 's/^/     /'; failed=1; fi
}
lacks() {
  if printf '%s\n' "$2" | grep -qF -- "$3"; then echo "FAIL $1: a line holds '$3'"; failed=1; else echo "ok   $1"; fi
}

cd "$work" && git init -q -b main repo && cd repo
printf 'a\n' >a.txt; printf 'd\n' >d.txt; printf 'r\n' >r.txt; printf 'm\n' >m.txt; printf 's\n' >'with space.txt'
printf 'ignored.log\n' >.gitignore
git add -A && git commit -q -m init

printf 'a2\n' >a.txt
git add a.txt
rm d.txt
git mv r.txt r2.txt
printf 'm2\n' >m.txt && git add m.txt && printf 'm3\n' >>m.txt
printf 's2\n' >'with space.txt'
printf 'x\n' >' leading.txt'
printf 'x\n' >ignored.log
printf 'K=1\n' >.env.local
printf 'K=\n' >.env.example
mkdir -p config && printf 'k\n' >config/api.key && printf 'n\n' >config/notes.txt
printf 'x\n' >"$(printf 'new\nline.txt')"

out=$(bash "$here/stageable.sh")
has "a staged change" "$out" "stage a.txt"
has "a deletion" "$out" "stage d.txt"
has "both sides of a staged rename" "$out" "stage r.txt"
has "the rename's new path" "$out" "stage r2.txt"
has "a name with a space" "$out" "stage with space.txt"
has "a leading space" "$out" "stage  leading.txt"
has "an untracked file in a folder" "$out" "stage config/notes.txt"
has "a newline, bash-quoted" "$out" "stage \$'new\\x0aline.txt'"
has "an MM file" "$out" "partial m.txt"
lacks "an MM file is not also stage" "$out" "stage m.txt"
has "an untracked .env file" "$out" "secret .env.local"
has "an untracked key" "$out" "secret config/api.key"
has "an example of a secret file" "$out" "stage .env.example"
lacks "an ignored file" "$out" "ignored.log"
note() {
  if printf '%s\n' "$2" | grep -q "^# note $3:"; then echo "ok   $1"; else echo "FAIL $1: no '# note $3:' line"; failed=1; fi
}
note "a partial path gets its note" "$out" partial
note "a secret path gets its note" "$out" secret
[ -n "$(git diff --cached --name-only -- a.txt)" ] && echo "ok   a.txt still staged without --reset" || { echo "FAIL a.txt unstaged without --reset"; failed=1; }

out=$(bash "$here/stageable.sh" --reset)
staged=$(git diff --cached --name-only)
if [ "$staged" = "m.txt" ]; then echo "ok   --reset keeps only the MM file staged"; else echo "FAIL --reset left staged: $staged"; failed=1; fi
has "--reset lists the old rename path" "$out" "stage r.txt"
has "--reset lists the new rename path" "$out" "stage r2.txt"
has "--reset still flags the MM file" "$out" "partial m.txt"

printf 'not an index' >.git/index
out=$(bash "$here/stageable.sh" 2>&1); code=$?
if [ $code = 1 ] && [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ] && [[ $out == "stageable.sh: git "* ]]; then
  echo "ok   a git failure exits 1 with one line"
else
  echo "FAIL a git failure: exit $code:"; printf '%s\n' "$out" | sed 's/^/     /'; failed=1
fi

bash "$here/stageable.sh" --nope >/dev/null 2>&1
[ $? = 2 ] && echo "ok   an unknown argument exits 2" || { echo "FAIL an unknown argument"; failed=1; }

exit $failed
