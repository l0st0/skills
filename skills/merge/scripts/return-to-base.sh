#!/usr/bin/env bash
# After a merge: switches to the PR's base, pulls with prune, deletes the local head branch once origin no longer has
# it and its tip is the merged head or behind it (a long-lived head, unpushed commits or a branch that only shares a
# fork head's name stay), and deletes each worktree-agent-* branch no worktree holds.
# Usage: return-to-base.sh <pr number or URL>   (run from the main worktree)
# Exit 1 when the PR doesn't read MERGED, before anything changes. Exit 2 when the argument isn't a PR.
set -euo pipefail
source "$(dirname "$0")/pr-arg.sh"
[ $# -eq 1 ] || { echo "return-to-base.sh: usage: return-to-base.sh <pr number or URL>" >&2; exit 2; }
pr_arg return-to-base.sh "$@"
read -r state base head oid < <(gh pr view "$pr" --json state,baseRefName,headRefName,headRefOid \
  --jq '"\(.state) \(.baseRefName) \(.headRefName) \(.headRefOid)"' 2>/dev/null) || true
[ "${state:-}" = MERGED ] || { echo "PR $pr reads ${state:-nothing}, not MERGED: nothing changed"; exit 1; }
git switch --quiet "$base"
git pull --quiet --prune
git worktree prune
if git show-ref --verify --quiet "refs/remotes/origin/$head"; then
  echo "branch $head: still on origin, kept"
elif git show-ref --verify --quiet "refs/heads/$head"; then
  if git merge-base --is-ancestor "refs/heads/$head" "${oid:-}" 2>/dev/null; then
    git branch -D "$head"
  else
    echo "branch $head: its tip $(git rev-parse --short "refs/heads/$head") isn't in the merged head ${oid:0:7}, kept"
  fi
else
  echo "branch $head: already gone"
fi
for agent in $(git for-each-ref --format='%(refname:short)' 'refs/heads/worktree-agent-*'); do
  git branch -D "$agent" 2>/dev/null || echo "branch $agent: a worktree holds it, kept"
done
echo "on $base at $(git rev-parse --short HEAD)"
