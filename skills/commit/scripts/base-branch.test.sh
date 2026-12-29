#!/usr/bin/env bash
# Usage: bash base-branch.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/base-branch.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

# A gh stub: prints $GH_DEFAULT as the default branch, or fails when it is empty.
mkdir -p "$work/bin"
printf '%s\n' '#!/usr/bin/env bash' '[ -n "${GH_DEFAULT:-}" ] || exit 1' 'echo "$GH_DEFAULT"' >"$work/bin/gh"
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH" GH_DEFAULT=""

git init -q --bare -b main "$work/origin.git"
git clone -q "$work/origin.git" "$work/seed" 2>/dev/null
(cd "$work/seed" && git commit -q --allow-empty -m init && git push -q origin main && git push -q origin main:dev && git push -q origin main:release)

# fresh <name>: a clone whose origin/HEAD points at main
fresh() {
  git clone -q "$work/origin.git" "$work/$1" 2>/dev/null
  cd "$work/$1"
}

# expect <label> <exit> <stdout> [args...]
expect() {
  local label="$1" want="$2" out_want="$3" out code
  shift 3
  out=$(bash "$here/base-branch.sh" "$@" 2>/dev/null)
  code=$?
  if [ "$code" = "$want" ] && [ "$out" = "$out_want" ]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code and '$out', want $want and '$out_want'"
    failed=1
  fi
}

fresh plain
expect "the default branch from origin/HEAD" 0 main
expect "--guard on the default branch, clean" 4 main --guard
echo x >new.txt
expect "--guard on the default branch, dirty" 3 main --guard
git switch -q -c feat/x
expect "--guard on a feature branch" 0 main --guard
expect "an unknown argument" 2 "" --nope

fresh no-head
git remote set-head origin -d
GH_DEFAULT=trunk expect "gh's default branch when origin/HEAD is unset" 0 trunk
expect "no default branch at all" 1 ""

fresh integration
echo 'PRs target the integration branch `dev`; `release` is protected.' >AGENTS.md
expect "the integration branch AGENTS.md names" 0 dev
git switch -q dev
rm AGENTS.md
expect "--guard on dev when no doc names it" 0 main --guard
echo 'PRs target the integration branch `dev`; `release` is protected.' >CONTRIBUTING.md
git add CONTRIBUTING.md && git commit -q -m docs
expect "--guard on the integration branch CONTRIBUTING names, clean" 4 dev --guard
git switch -q release
echo 'PRs target the integration branch `dev`; `release` is protected.' >CONTRIBUTING.md
expect "--guard on a branch CONTRIBUTING protects, dirty" 3 dev --guard

fresh claude
echo '- **Base branch**: `dev`' >CLAUDE.md
expect "the base branch a setup in CLAUDE.md names" 0 dev
git config dev-flow.base release
expect "git config wins over the docs" 0 release
git config dev-flow.base gone
expect "a configured branch origin lacks" 0 dev

fresh missing
echo 'Integrate on `staging`.' >AGENTS.md
expect "an integration branch origin lacks" 0 main

git init -q -b main "$work/local" && cd "$work/local"
expect "a repo with no remote and no commit yet" 0 main --guard
git commit -q --allow-empty -m init
echo x >new.txt
expect "--guard on main with no remote, dirty" 0 main --guard
git switch -q -c feat/x
expect "a branch in a repo with no remote" 0 main --guard
git branch -q -D main
expect "no remote and neither main nor master" 0 feat/x

exit $failed
