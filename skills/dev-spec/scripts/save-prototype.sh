#!/usr/bin/env bash
# Pushes a prototype folder to origin as the branch prototype/<name>, which holds only that folder, so a spec can name it
# by commit and /dev-ship can delete it. Run again, it adds a commit with the folder as it is now. The checkout stays as it is.
# Usage: save-prototype.sh <name> <folder>   (run inside the repo; name in lowercase, digits and dashes)
# Leaves out node_modules, .git and .DS_Store. The repo's git hooks don't run: the branch has none and is never merged.
# Last line: "prototype/<name> <commit>", then its URL when gh knows the repo.
# Exit 0: pushed, or already up to date. Exit 1: git failed. Exit 2: bad arguments. Exit 3: the folder holds env or key files, listed.
set -euo pipefail
usage="usage: save-prototype.sh <name> <folder>"
[ $# -eq 2 ] && [[ $1 =~ ^[a-z0-9][a-z0-9-]*$ ]] && [ -d "$2" ] || { echo "save-prototype.sh: $usage" >&2; exit 2; }
git rev-parse --git-dir >/dev/null || exit 2
branch=prototype/$1
folder=$(cd "$2" && pwd -P)
files=$(find "$folder" -name node_modules -prune -o -name .git -prune -o -type f ! -name .DS_Store -print)
[ -n "$files" ] || { echo "save-prototype.sh: $folder holds no files; $usage" >&2; exit 2; }
secrets=$(printf '%s\n' "$files" | grep -E '/(\.env[^/]*|\.dev\.vars[^/]*|[^/]*\.(pem|key|p8|p12))$' || true)
if [ -n "$secrets" ]; then
  printf 'save-prototype.sh: these may hold secrets, so nothing was pushed. Move them out of the folder:\n%s\n' "$secrets" >&2
  exit 3
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/prototype.XXXXXX")
trap 'git worktree remove --force "$tmp/tree" 2>/dev/null || true; rm -rf -- "$tmp"' EXIT
found=0
git ls-remote --exit-code --heads origin "refs/heads/$branch" >/dev/null || found=$?
case $found in
  0)
    git fetch -q origin "refs/heads/$branch"
    start=$(git rev-parse FETCH_HEAD)
    ;;
  2) start=$(git commit-tree "$(git mktree </dev/null)" -m "chore: start $branch [skip ci]") ;;
  *) echo "save-prototype.sh: can't read origin" >&2; exit 1 ;;
esac
git worktree add -q --detach "$tmp/tree" "$start"
rsync -a --delete --exclude .git --exclude node_modules --exclude .DS_Store "$folder/" "$tmp/tree/"
git -C "$tmp/tree" add -A -f
if git -C "$tmp/tree" diff --cached --quiet; then
  echo "$branch already holds this folder"
else
  git -C "$tmp/tree" commit -q -m "chore: save the $1 prototype [skip ci]"
  git -C "$tmp/tree" push -q origin "HEAD:refs/heads/$branch"
fi
commit=$(git -C "$tmp/tree" rev-parse HEAD)
url=$(gh repo view --json url -q .url 2>/dev/null) || url=""
echo "$branch $commit${url:+ $url/tree/$commit}"
