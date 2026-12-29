#!/usr/bin/env bash
# Usage: bash docs-only.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/docs-only.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

git init -q --bare -b main "$work/origin.git"
git clone -q "$work/origin.git" "$work/repo" 2>/dev/null
cd "$work/repo"
git commit -q --allow-empty -m init && git push -q origin main && git remote set-head origin main

# expect <label> <exit> <stdout> [args...]
expect() {
  local label="$1" want="$2" out_want="$3" out code
  shift 3
  out=$(bash "$here/docs-only.sh" "$@" 2>/dev/null)
  code=$?
  if [ "$code" = "$want" ] && [ "$out" = "$out_want" ]; then echo "ok   $label"; else echo "FAIL $label: exit $code and '$out', want $want and '$out_want'"; failed=1; fi
}

git switch -q -c docs
expect "nothing committed since the base" 1 ""
mkdir -p .agents/skills/x docs && echo a >AGENTS.md && echo b >.agents/skills/x/SKILL.md && echo c >docs/page.mdx
git add -A && git commit -q -m docs
expect "Markdown and agent docs only" 0 "docs only"
expect "the base given" 0 "docs only" main
mkdir -p .agents/skills/x/scripts && echo d >.agents/skills/x/scripts/run.sh && echo e >src.ts
git add -A && git commit -q -m code
expect "a skill script and a source file" 3 ".agents/skills/x/scripts/run.sh
src.ts"
expect "a base origin lacks" 1 "" nope

exit $failed
