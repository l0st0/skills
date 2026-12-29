#!/usr/bin/env bash
# Tells /dev-ship whether the branch's change is docs only: every path it touches since origin/<base> is Markdown
# (*.md, *.mdx), which covers agent docs such as AGENTS.md and SKILL.md.
# Usage: docs-only.sh [base]   (run on the branch; base defaults to base-branch.sh's)
# Exit 0: docs only. Exit 3: it touches code, and each non-Markdown path prints. Exit 1: git or the base failed, or nothing is
# committed since the base, as in a checkout that isn't the one the change was built in.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
[ "${1:-}" = -- ] && shift
base=${1:-$("$here/../../commit/scripts/base-branch.sh")} || exit 1
changed=$(git diff --name-only "origin/$base...HEAD") || { echo "docs-only.sh: can't diff against origin/$base" >&2; exit 1; }
[ -n "$changed" ] || { echo "docs-only.sh: no change since origin/$base here: wrong checkout?" >&2; exit 1; }
code=$(printf '%s\n' "$changed" | grep -vE '\.mdx?$' | grep -v '^$')
if [ -z "$code" ]; then
  echo "docs only"
  exit 0
fi
printf '%s\n' "$code"
exit 3
