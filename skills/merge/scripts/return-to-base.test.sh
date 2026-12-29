#!/usr/bin/env bash
# Usage: bash return-to-base.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source "$here/gh-stub.sh" "$work"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com \
  GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
failed=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; failed=1; fi; }

# A clone on feat, a dev branch on origin, and GitHub's side of a squash merge: a new main commit, feat deleted.
setup() {
  rm -rf "$work/origin.git" "$work/repo" "$work/github" "$work/agent-b"
  git init -q --bare -b main "$work/origin.git"
  git clone -q "$work/origin.git" "$work/repo" 2>/dev/null
  cd "$work/repo"
  git commit -q --allow-empty -m init && git push -q origin HEAD:main
  git branch dev && git push -q origin dev
  git switch -q -c feat && git commit -q --allow-empty -m feat && git push -q -u origin feat
  git branch worktree-agent-a && git branch worktree-agent-b && git worktree add -q "$work/agent-b" worktree-agent-b
  git clone -q "$work/origin.git" "$work/github" 2>/dev/null
  git -C "$work/github" commit -q --allow-empty -m "feat (#7)"
  git -C "$work/github" push -q origin main && git -C "$work/github" push -q origin --delete feat
  merged=$(git -C "$work/github" rev-parse --short HEAD)
  feat=$(git rev-parse feat)
}
has() { git -C "$work/repo" show-ref --verify --quiet "refs/heads/$1"; }

setup
out=$(STUB_STATE="MERGED main feat $feat" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a merged PR exits 0" '[ $code = 0 ]'
check "it ends on the base at the merge commit" '[[ $out == *"on main at $merged"* ]]'
check "it is on the base" '[ "$(git -C "$work/repo" branch --show-current)" = main ]'
check "the head branch origin dropped is gone" '! has feat'
check "a worktree-agent branch no worktree holds is gone" '! has worktree-agent-a'
check "a worktree-agent branch a worktree holds stays" 'has worktree-agent-b && [[ $out == *"worktree-agent-b: a worktree holds it, kept"* ]]'

setup
git switch -q dev
out=$(STUB_STATE="MERGED main dev $(git rev-parse dev)" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a head origin still has stays" '[ $code = 0 ] && has dev && [[ $out == *"dev: still on origin, kept"* ]]'

setup
git commit -q --allow-empty -m "not pushed"
out=$(STUB_STATE="MERGED main feat $feat" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a head with commits past the merged head stays" '[ $code = 0 ] && has feat && [[ $out == *"feat: its tip $(git rev-parse --short feat) isn'"'"'t in the merged head ${feat:0:7}, kept"* ]]'

setup
git switch -q -c other feat && git commit -q --allow-empty -m "pushed by another hand" && ahead=$(git rev-parse HEAD)
git switch -q feat && git branch -q -D other
out=$(STUB_STATE="MERGED main feat $ahead" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a head behind the merged head is gone" '[ $code = 0 ] && ! has feat'

setup
out=$(STUB_STATE="MERGED main feat 0123456789abcdef0123456789abcdef01234567" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a local branch that only shares a fork head's name stays" '[ $code = 0 ] && has feat && [[ $out == *"isn'"'"'t in the merged head 0123456, kept"* ]]'

setup
out=$(STUB_STATE="OPEN main feat $feat" bash "$here/return-to-base.sh" 7 2>&1); code=$?
check "a PR that isn't MERGED changes nothing" '[ $code = 1 ] && [[ $out == *"reads OPEN, not MERGED"* ]] && has feat && [ "$(git branch --show-current)" = feat ]'

out=$(bash "$here/return-to-base.sh" 2>&1); code=$?
check "no argument is refused" '[ $code = 2 ] && [[ $out == *usage:* ]]'

exit $failed
