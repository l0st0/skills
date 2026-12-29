#!/usr/bin/env bash
# Usage: bash removed-tests.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/removed-tests.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
cd "$work" && git init -q -b main

cat >a.test.ts <<'TS'
describe("cart", () => {
  test("adds an item", () => {});
  test("refuses a sold-out item", () => {});
  test.each([["a", 1], ["b)", 2]])("prices %s", () => {});
  test.skip("was skipped already", () => {});
});
TS
echo 'test("moves house", () => {});' >b.test.ts
printf 'def test_x(): pass\ndef test_y(): pass\n' >test_x.py
echo 'test.each<{ n: number }>([{ n: 1 }])("counts %s", () => {});' >t.test.ts
git add -A && git commit -q -m base

# expect <label> <exit> <stdout>: commits the tree on a fresh branch, runs the script, returns to main
expect() {
  local out code
  git switch -q -c "case-$RANDOM$RANDOM" && git add -A && git commit -q --allow-empty -m change
  out=$(bash "$here/removed-tests.sh" main 2>/dev/null)
  code=$?
  if [ "$code" = "$2" ] && [ "$out" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: exit $code and '$out', want $2 and '$3'"; failed=1; fi
  git switch -q main
}
swap() { perl -0pi -e "$1" a.test.ts; }

echo 'test("new", () => {});' >c.test.ts
expect "a test added" 0 "no test removed or skipped"
swap 's/  test\("refuses.*?\n//'
expect "a test removed" 3 "removed  a.test.ts:3  refuses a sold-out item"
swap 's/  test\("refuses/  \/\/ test("refuses/'
expect "a test commented out" 3 "removed  a.test.ts:3  refuses a sold-out item"
swap 's/test\("adds/test.skip("adds/'
expect "a test skipped" 3 "skipped  a.test.ts:2  adds an item"
swap 's/describe\(/describe.skip(/; s/  test.skip.*?\n//; s/  test.each.*?\n//; s/  test\("refuses.*?\n//'
expect "a describe skipped" 3 "removed  a.test.ts:3  refuses a sold-out item
removed  a.test.ts:4  prices %s
removed  a.test.ts:5  was skipped already
skipped  a.test.ts:2  adds an item"
swap 's/  test.each.*?\n//'
expect "a table test removed" 3 "removed  a.test.ts:4  prices %s"
git mv b.test.ts d.test.ts
expect "a test moved to another file" 0 "no test removed or skipped"
git rm -q b.test.ts
expect "a test file deleted" 3 "removed  b.test.ts:1  moves house"
git rm -q t.test.ts
expect "a typed table test removed" 3 "removed  t.test.ts:1  counts %s"
echo 'def test_x(): pass' >test_x.py
expect "a Python test gone from its file" 3 "unread   test_x.py: 1 lines changed or removed, compare its tests by hand"
echo 'def test_z(): pass' >>test_x.py
expect "a Python test added to its file" 0 "no test removed or skipped"
git rm -q test_x.py
expect "a Python test file deleted" 3 "deleted  test_x.py"
bash "$here/removed-tests.sh" nope >/dev/null 2>&1
[ $? = 2 ] && echo "ok   a base git lacks" || { echo "FAIL a base git lacks"; failed=1; }

exit $failed
