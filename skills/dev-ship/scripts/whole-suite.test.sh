#!/usr/bin/env bash
# Usage: bash whole-suite.test.sh   (prints one line per case, exits 1 when one fails)
# A stub command stands in for the suite.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/whole-suite.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
failed=0
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
export HOME="$work/home" PATH="$work/bin:$PATH" CALLS="$work/calls"
mkdir -p "$work/bin" "$work/repo/sub" "$HOME"
printf '%s\n' '#!/usr/bin/env bash' 'echo "$(basename "$PWD"): $*" >>"$CALLS"' 'exit "${SUITE_EXIT:-0}"' >"$work/bin/suite"
chmod +x "$work/bin/suite"
cd "$work/repo" && git init -q -b main && git commit -q --allow-empty -m init

# expect <label> <exit> <calls> [command...]
expect() {
  local label="$1" want="$2" ran="$3" code calls
  shift 3
  : >"$CALLS"
  bash "$here/whole-suite.sh" "$@" >/dev/null 2>&1
  code=$?
  calls=$(cat "$CALLS")
  if [ "$code" = "$want" ] && [ "$calls" = "$ran" ]; then echo "ok   $label"; else echo "FAIL $label: exit $code and '$calls', want $want and '$ran'"; failed=1; fi
}

expect "no command never passes" 2 ""
expect "a blank command never passes" 2 "" " "
expect "a command cut into words never passes" 2 "" cd sub
expect "a command that doesn't exist never passes" 1 "" nosuchsuite
expect "a passing suite" 0 "repo: run --all" "suite run --all"
expect "a command with a folder and a variable" 0 "sub: run 1" 'cd sub && N=1 && suite run $N'
expect "a command whose first half fails" 1 "" "cd gone && suite run"
: >"$CALLS"
(cd sub && bash "$here/whole-suite.sh" "suite here" >/dev/null 2>&1)
if grep -qx "repo: here" "$CALLS"; then echo "ok   it runs from the root"; else echo "FAIL it runs from the root: $(cat "$CALLS")"; failed=1; fi
SUITE_EXIT=3 expect "a failing suite" 1 "repo: run" "suite run"
SUITE_EXIT=75 expect "a suite that fails with the lock's own code" 1 "repo: run" "suite run"
touch new.txt
expect "a tree with changes" 2 "" "suite run"
rm new.txt
if command -v lockf >/dev/null; then hold=(lockf -k); else hold=(flock); fi
"${hold[@]}" "$HOME/.cache/dev-flow/whole-suite.lock" sleep 5 &
sleep 0.5
WHOLE_SUITE_WAIT=1 expect "another landing holds the lock" 75 "" "suite run"
wait

exit $failed
