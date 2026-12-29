#!/usr/bin/env bash
# Lists this repo's branches that are ready to land or half landed, for a /dev-ship started where there is nothing to land.
# Usage: waiting.sh   (run in any checkout of the repo)
# Prints "<kind>\t<branch>\t<checkout>" a line, "-" for a branch no checkout holds. Kinds:
#   verified  a checkout's dev-verify record names the branch's tip
#   docs      docs only, in a worktree of its own; /dev-verify writes no record for one
#   merged    either of those whose PR merged with that tip, so an earlier landing broke off before its end
# Exit 0: at least one listed. Exit 3: none. Exit 1: not in a git repo, or gh can't tell what is merged.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
list=$(git worktree list --porcelain 2>/dev/null) || { echo "waiting.sh: not inside a git repo" >&2; exit 1; }
target=$("$here/../../commit/scripts/base-branch.sh" 2>/dev/null)

# holder <branch>: the checkout it is checked out in, or -
holder() {
  printf '%s\n' "$list" | awk -v want="branch refs/heads/$1" '
    /^worktree / { path = substr($0, 10) }
    $0 == want { print path; found = 1; exit }
    END { if (!found) print "-" }'
}

seen=" " found=0
# consider <kind> <branch> <tip>
consider() {
  local kind=$1 branch=$2 tip=$3 base merged
  [[ $seen != *" $branch "* && $branch != "$target" ]] || return 0
  seen="$seen$branch "
  merged=$(gh pr list --head "$branch" --state merged --json headRefOid -q '.[].headRefOid') ||
    { echo "waiting.sh: gh can't list the merged PRs of $branch" >&2; exit 1; }
  if printf '%s\n' "$merged" | grep -qx "$tip"; then
    # A merge commit puts the tip on the base, so this comes before the test for a branch that adds nothing.
    kind=merged
  else
    # A branch that adds nothing to a base has nothing to land.
    for base in "origin/$target" origin/HEAD; do
      ! git merge-base --is-ancestor "$tip" "$base" 2>/dev/null || return 0
    done
  fi
  printf '%s\t%s\t%s\n' "$kind" "$branch" "$(holder "$branch")"
  found=1
}

main=""
while IFS= read -r checkout; do
  [ -n "$main" ] || main=$checkout
  dir=$(git -C "$checkout" rev-parse --absolute-git-dir 2>/dev/null) || continue
  named=$(sed -n 's/^HEAD: *\([0-9a-f]\{7,\}\).*/\1/p' "$dir/dev-verify.md" 2>/dev/null | head -1)
  if [ -n "$named" ] && tip=$(git rev-parse --verify -q "$named^{commit}"); then
    while IFS= read -r branch; do
      [ -z "$branch" ] || consider verified "$branch" "$tip"
    done < <(git for-each-ref --points-at "$tip" --format='%(refname:short)' refs/heads)
  fi
  branch=$(git -C "$checkout" branch --show-current)
  if [ "$checkout" != "$main" ] && [ -n "$branch" ] && (cd "$checkout" && "$here/docs-only.sh") >/dev/null 2>&1; then
    consider docs "$branch" "$(git rev-parse "refs/heads/$branch")"
  fi
done < <(printf '%s\n' "$list" | sed -n 's/^worktree //p')
[ $found = 1 ] || exit 3
