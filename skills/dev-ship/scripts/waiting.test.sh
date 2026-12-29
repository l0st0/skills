#!/usr/bin/env bash
# Usage: bash waiting.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$(mktemp -d "${TMPDIR:-/tmp}/waiting-test.XXXXXX")" && pwd -P)
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir "$work/bin"
printf '#!/usr/bin/env bash\n[ -z "${STUB_FAIL:-}" ] || exit 1\nprintf "%%s\\n" "${STUB_MERGED:-}"\n' >"$work/bin/gh"
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH"

# expect <label> <exit> <whole output>
expect() {
  local out code
  out=$(bash "$here/waiting.sh" 2>&1)
  code=$?
  if [ "$code" = "$2" ] && [ "$out" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: exit $code and '$out', want $2 and '$3'"; failed=1; fi
}
tab=$'\t'

git init -q --bare -b main "$work/origin.git"
git clone -q "$work/origin.git" "$work/repo" 2>/dev/null
cd "$work/repo" && git switch -q -c main 2>/dev/null
git commit -q --allow-empty -m init && git push -q origin main 2>/dev/null && git remote set-head origin main
expect "no record" 3 ""
echo "HEAD: $(git rev-parse HEAD)" >.git/dev-verify.md
expect "a record on the base's own tip has nothing to land" 3 ""

git worktree add -q -b feat/tree "$work/tree" 2>/dev/null
(cd "$work/tree" && echo x >a.ts && git add -A && git commit -q -m tree)
expect "a branch without a record isn't verified" 3 ""
record="$(git -C "$work/tree" rev-parse --absolute-git-dir)/dev-verify.md"
echo "HEAD: $(git -C "$work/tree" rev-parse HEAD)" >"$record"
expect "a verified worktree, seen from the main checkout" 0 "verified${tab}feat/tree$tab$work/tree"
STUB_MERGED=$(git -C "$work/tree" rev-parse HEAD) expect "a branch whose tip a PR merged is half landed" 0 "merged${tab}feat/tree$tab$work/tree"
STUB_FAIL=1 expect "gh down" 1 "waiting.sh: gh can't list the merged PRs of feat/tree"
git -C "$work/tree" push -q origin feat/tree 2>/dev/null
expect "a pushed branch still waits" 0 "verified${tab}feat/tree$tab$work/tree"
git -C "$work/tree" commit -q --allow-empty -m later
expect "a commit after the record" 3 ""
echo "HEAD: $(git -C "$work/tree" rev-parse HEAD)" >"$record"

git switch -q -c fix/here && git commit -q --allow-empty -m here && echo "HEAD: $(git rev-parse HEAD)" >.git/dev-verify.md && git switch -q main
expect "a second one no checkout holds" 0 "verified${tab}fix/here$tab-
verified${tab}feat/tree$tab$work/tree"
git push -q origin feat/tree:main 2>/dev/null
STUB_MERGED=$(git -C "$work/tree" rev-parse HEAD) expect "a tip a merge commit put on the base is half landed" 0 "verified${tab}fix/here$tab-
merged${tab}feat/tree$tab$work/tree"
expect "a tip already on the base with no merged PR has nothing to land" 0 "verified${tab}fix/here$tab-"
rm .git/dev-verify.md "$record"
git worktree add -q -b docs/words "$work/docs" 2>/dev/null
expect "a worktree with no change of its own" 3 ""
(cd "$work/docs" && echo x >a.md && git add -A && git commit -q -m docs)
expect "a docs-only worktree needs no record" 0 "docs${tab}docs/words$tab$work/docs"
echo "HEAD: $(git -C "$work/docs" rev-parse HEAD)" >"$(git -C "$work/docs" rev-parse --absolute-git-dir)/dev-verify.md"
expect "a docs-only worktree with a record is listed once" 0 "verified${tab}docs/words$tab$work/docs"
git worktree remove --force "$work/docs" && git switch -q docs/words
expect "a docs-only branch in the main checkout is only the user's current one" 3 ""
git switch -q main
cd "$work" && expect "outside a repo" 1 "waiting.sh: not inside a git repo"
exit $failed
