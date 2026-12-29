#!/usr/bin/env bash
# Usage: bash save-prototype.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf -- "$work"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com \
  GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
mkdir -p "$work/bin"
printf '#!/usr/bin/env bash\necho https://github.com/o/r\n' >"$work/bin/gh"
chmod +x "$work/bin/gh"
export PATH="$work/bin:$PATH"
failed=0
ok() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1; output: $out"; failed=1; fi; }
save() { out=$(cd "$work/repo" && bash "$here/save-prototype.sh" "$@" 2>&1); code=$?; }
held() { git -C "$work/origin" ls-tree -r --name-only prototype/landing | paste -sd' ' -; }

git init -q --bare "$work/origin"
git init -q -b main "$work/repo"
cd "$work/repo"
echo code >app.ts
# A pre-push hook that refuses everything, by a relative path as vite-plus sets it.
mkdir -p .hooks && printf '#!/usr/bin/env bash\nexit 1\n' >.hooks/pre-push && chmod +x .hooks/pre-push
echo .hooks >.gitignore
git config core.hooksPath .hooks
git add -A && git commit -q -m one
git remote add origin "$work/origin"
proto="$work/repo/.scratch/landing"
mkdir -p "$proto/references" "$proto/node_modules/x"
echo page >"$proto/index.html"; echo pic >"$proto/references/a.png"; echo dep >"$proto/node_modules/x/i.js"
echo '*.png' >"$proto/.gitignore"

save landing "$proto"
ok "a new prototype is pushed" '[ $code = 0 ] && [[ $out == "prototype/landing "*" https://github.com/o/r/tree/"* ]]'
ok "the branch holds the folder alone, ignored files included" '[ "$(held)" = ".gitignore index.html references/a.png" ]'
ok "it shares no history with main" '! git -C "$work/repo" merge-base main "$(git -C "$work/origin" rev-parse prototype/landing)" >/dev/null 2>&1'
ok "the checkout stays on main with no extra worktree" '[ "$(git branch --show-current)" = main ] && [ "$(git worktree list | wc -l | tr -d " ")" = 1 ]'
first=$(git -C "$work/origin" rev-parse prototype/landing)
save landing "$proto"
ok "the same folder again adds no commit" '[ $code = 0 ] && [[ $out == *"already holds"* ]] && [ "$(git -C "$work/origin" rev-parse prototype/landing)" = "$first" ]'
rm "$proto/index.html"; echo two >"$proto/two.html"
save landing "$proto"
ok "a changed folder adds a commit on the last" '[ $code = 0 ] && [ "$(held)" = ".gitignore references/a.png two.html" ] && [ "$(git -C "$work/origin" rev-parse prototype/landing^)" = "$first" ]'
last=$(git -C "$work/origin" rev-parse prototype/landing)
echo KEY=1 >"$proto/.env.local"
save landing "$proto"
ok "an env file stops it" '[ $code = 3 ] && [[ $out == *".env.local"* ]] && [ "$(git -C "$work/origin" rev-parse prototype/landing)" = "$last" ]'
rm "$proto/.env.local"
save "Bad Name" "$proto"; ok "a bad name" '[ $code = 2 ]'
save landing "$work/none"; ok "no such folder" '[ $code = 2 ]'
mkdir "$work/empty"; save landing "$work/empty"; ok "an empty folder" '[ $code = 2 ]'
git remote set-url origin "$work/gone"
save landing "$proto"; ok "an origin git can't read" '[ $code = 1 ]'
exit $failed
