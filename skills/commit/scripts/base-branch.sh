#!/usr/bin/env bash
# Prints the branch a PR from this checkout targets: the one git config dev-flow.base names, else the integration branch the
# repo's AGENTS.md, CLAUDE.md or CONTRIBUTING names (a backticked branch on origin, on a line saying "integrat…" or "base branch"), else the default branch
# (origin/HEAD, else gh's defaultBranchRef). A repo with no remote has no PRs: it prints the local main or master, else the
# current branch, and --guard protects nothing there.
# Usage: base-branch.sh [--guard]   (run inside the repo)
# --guard also checks the current branch against the protected ones: the default branch, that integration branch,
# and each backticked branch on a line of those docs saying "protect…".
# Exit 0: not on a protected branch (or no --guard). Exit 3: on one, with uncommitted changes. Exit 4: on one, with
# a clean tree. Exit 1: no default branch found. Exit 2: an unknown argument.
set -uo pipefail
guard=0
case "${1:-}" in
  "") ;;
  --guard) guard=1 ;;
  *) echo "base-branch.sh: unknown argument $1; usage: base-branch.sh [--guard]" >&2; exit 2 ;;
esac

root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "base-branch.sh: not inside a git repo" >&2; exit 1; }
docs=()
for f in AGENTS.md CLAUDE.md CONTRIBUTING.md .github/CONTRIBUTING.md docs/CONTRIBUTING.md; do
  [ -f "$root/$f" ] && docs+=("$root/$f")
done

# The backticked words on the docs' lines matching an extended regex, one per line.
named() {
  [ ${#docs[@]} -gt 0 ] || return 0
  grep -hiE "$1" "${docs[@]}" | grep -oE '`[^` ]+`' | tr -d '`'
}

if [ -z "$(git remote)" ]; then
  for name in main master "$(git symbolic-ref --short -q HEAD)"; do
    if [ -n "$name" ] && { git show-ref --verify --quiet "refs/heads/$name" || [ "$name" = "$(git symbolic-ref --short -q HEAD)" ]; }; then
      echo "$name"
      exit 0
    fi
  done
fi

default=$(git symbolic-ref --short -q refs/remotes/origin/HEAD 2>/dev/null)
default=${default#origin/}
[ -n "$default" ] || default=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null)
[ -n "$default" ] || { echo "base-branch.sh: no default branch: origin/HEAD is unset and gh can't read the repo" >&2; exit 1; }

base=$default
for name in $(git config --get dev-flow.base) $(named 'integrat|base branch'); do
  if git show-ref --verify --quiet "refs/remotes/origin/$name"; then base=$name; break; fi
done
echo "$base"
[ $guard = 1 ] || exit 0

current=$(git symbolic-ref --short -q HEAD) || exit 0
for name in "$default" "$base" $(named 'protect'); do
  [ "$name" = "$current" ] || continue
  if [ -n "$(git status --porcelain)" ]; then
    echo "on protected branch $current, with uncommitted changes: move them to a new branch" >&2
    exit 3
  fi
  echo "on protected branch $current, with a clean tree: nothing to open a PR from" >&2
  exit 4
done
exit 0
