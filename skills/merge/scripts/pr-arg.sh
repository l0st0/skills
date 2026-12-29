# Sourced by a merge script that takes one PR: sets pr, or exits 2 when the argument isn't a PR number or URL.
# With no argument, pr is the current branch's PR.
# Usage: pr_arg <script name> "$@"
pr_arg() {
  local name="$1" usage="usage: $1 [<pr number or URL>]"
  shift
  if [ $# -eq 0 ]; then
    pr=$(gh pr view --json number -q .number 2>/dev/null) && [ -n "$pr" ] ||
      { echo "$name: no PR for the current branch; $usage" >&2; exit 2; }
    return 0
  fi
  [ $# -eq 1 ] || { echo "$name: $usage" >&2; exit 2; }
  pr="$1"
  [[ "$pr" =~ ^[0-9]+$ || "$pr" =~ ^https://[^/[:space:]]+/[^/[:space:]]+/[^/[:space:]]+/pull/[0-9]+/?$ ]] ||
    { echo "$name: $pr is not a PR number or URL; $usage" >&2; exit 2; }
}
