#!/usr/bin/env bash
# Usage: bash work-items.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/work-items.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

# A gh stub: `gh pr view` prints $GH_BODY as the PR body, or fails as gh does with no PR when it is unset.
mkdir -p "$work/bin"
printf '%s\n' '#!/usr/bin/env bash' '[ "$1 $2" = "pr view" ] && [ -n "${GH_BODY+x}" ] || exit 1' 'printf "%s\n" "$GH_BODY"' >"$work/bin/gh"
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH"

git init -q --bare -b main "$work/origin.git"
git clone -q "$work/origin.git" "$work/repo" 2>/dev/null
cd "$work/repo"
git commit -q --allow-empty -m init && git push -q origin main && git remote set-head origin main
git switch -q -c feat/x
git commit -q --allow-empty -m "feat(a): add x" -m "Refs #12"
git commit -q --allow-empty -m "fix(a): fix y (#12), see o/other#7"

# expect <label> <want, lines joined by |> [args...]
expect() {
  local label="$1" want="$2" out
  shift 2
  out=$(bash "$here/work-items.sh" "$@" 2>&1 | paste -sd'|' -)
  if [ "$out" = "$want" ]; then echo "ok   $label"; else echo "FAIL $label: got '$out', want '$want'"; failed=1; fi
}

GH_BODY='Closes #3' expect "the arguments win" "given #5|given https://github.com/o/r/issues/9" '#5' https://github.com/o/r/issues/9
GH_BODY=$'Closes #3\r\nCloses o/other#4\nRefs #6\nSpec: https://github.com/o/r/issues/2\n\n## Summary\nThis also Closes #99, mid-sentence' \
  expect "the PR body's ticket lines" "closes #3|closes o/other#4|refs #6|spec https://github.com/o/r/issues/2"
GH_BODY=$'Closes #3\n\n## Summary\nRefs #5 and more, as prose\n\nCloses #8' expect "a ticket line under a section is no ticket" "closes #3"
GH_BODY=$'Refs https://github.com/o/r/tree/main/issues/4\nCloses #3' expect "a URL that isn't an issue's is no ref" "closes #3"
GH_BODY=$'## Summary\nno tickets' expect "a PR body with no ticket lines falls back to the commits" "commit #12|commit o/other#7"
unset GH_BODY
expect "no PR: the commits" "commit #12|commit o/other#7"
git switch -q main
expect "nothing names a ticket" "none"

exit $failed
