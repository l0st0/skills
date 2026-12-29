#!/usr/bin/env bash
# Usage: bash check-body.test.sh   (prints one line per case, exits 1 when one fails)
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

# The fields every case starts from; a case swaps one to plant its mistake.
tickets=$'Closes #12\nCloses o/other#3\nRefs #13\nSpec: #10'
summary=$'## Summary\n\n```text\n## not a heading inside a fence\non(save)\n```'
evidence=$'## Evidence\n\n- **Before:** saveDraft writes twice\n  **After:** saves.test.ts passes'
review=$'## Review\n\n- **Fixed:** a second save no longer writes twice, `src/save.ts:14`\n- **Open:** anyone can flood the save queue, `src/save.ts:20`'
danger=$'## Merge Danger\n\n**Door:** two-way\n\n**Blast Radius:** saving drafts'

body() { printf '%s\n\n' "$tickets" "$summary" "$evidence" "$review" "$danger" >"$work/body.md"; }

# expect <label> <exit> <needle> [check-body args after the body file]
expect() {
  local label="$1" want="$2" needle="$3" out code
  shift 3
  out=$(bash "$here/check-body.sh" "$work/body.md" "$@" 2>&1)
  code=$?
  if [ "$code" = "$want" ] && [[ $out == *"$needle"* ]]; then
    echo "ok   $label"
  else
    echo "FAIL $label: exit $code, want $want and '$needle'; output:"
    printf '%s\n' "$out" | sed 's/^/     /'
    failed=1
  fi
}

body
expect "the template's shape is clean" 0 "check-body: clean"

( tickets="" review="" body )
expect "no tickets and no Review is clean" 0 "check-body: clean"

( danger=$'## Merge Danger\n\n**Blast Radius:** x' body )
expect "a missing Door" 1 "no '**Door:** one-way'"

( danger=$'## Merge Danger\n\n**Door:** reversible\n\n**Blast Radius:** x' body )
expect "a Door that isn't one-way or two-way" 1 "reads 'reversible'"

( danger="" body )
expect "a missing section" 1 "no '## Merge Danger' section"

( tickets=$'Fixes #12' body )
expect "a ticket line in another form" 1 "is not a 'Closes #N'"

( tickets=$'Closes #12, #13' body )
expect "a ticket line naming two refs" 1 "is not a 'Closes #N'"

( tickets=$'Refs #5 and more' body )
expect "a ticket line with trailing text" 1 "is not a 'Closes #N'"

( danger=$'## Merge Danger\n\n```\n**Door:** maybe\n```\n\n**Door:** two-way' body )
expect "a Door line inside a fence is not the Door" 0 "check-body: clean"

( tickets=$'Closes https://github.com/o/r/issues/5\nRefs o/other#3\nSpec: https://github.com/o/r/issues/2' body )
expect "ticket lines naming issue URLs" 0 "check-body: clean"

( summary=$'## Summary\n\nRefs to the old API are removed.\nCloses the gap in saves.' body )
expect "prose starting Refs or Closes under a section" 0 "check-body: clean"

( tickets=$'Spec: #10\nCloses #12' body )
expect "a Closes line after the Spec: line" 1 "comes after the Spec: line"

( evidence=$'## Evidence\n\nCloses #4' body )
expect "a Closes line below the ticket lines" 1 "belongs with the ticket lines"

( summary=$'## Notes\n\nx' body )
expect "a section the template lacks" 1 "'## Notes' is not a section"

( printf '%s\n\n' "$evidence" "$summary" "$danger" >"$work/body.md" )
expect "sections out of order" 1 "'## Summary' comes after '## Evidence'"

( review=$'## Review\n\nAny shape of bullets and prose.\n\n- **Risks:** none' body )
expect "a Review in its own words" 0 "check-body: clean"

( review=$'## Review\n\n' body )
expect "an empty Review" 1 "'## Review' is empty; leave it out"

hint=$'hint: if you need to wait for this pull request to be reviewed, merged, or closed before continuing, use this instead of polling:\n    gh event listen --resource https://github.com/o/r/pull/1 --event com.github.pull_request.state.changed.v1'
( danger="$danger"$'\n'"$hint" body )
expect "gh's hint below the body" 1 "gh's own hint"
( summary=$'## Summary\n\nThe hint: if you need to wait for a PR, gh prints it.\n\n```text\n'"$hint"$'\n```' body )
expect "a body about gh's hint" 0 "check-body: clean"

printf '<!-- thanks! -->\nRead CONTRIBUTING first.\n\n## What changed\n\n## How to test\n' >"$work/template.md"
own=$'## What changed\n\nSaves once.'
steps=$'## How to test\n\nSave a draft.'
( summary=$'Read CONTRIBUTING first.\n\n'"$own" evidence="$steps" body )
expect "a repo's own template" 0 "check-body: clean" --template "$work/template.md"
expect "its headings without --template" 1 "'## What changed' is not a section"
( summary="$steps" evidence="$own" danger="" body )
expect "its own template still needs Merge Danger" 1 "no '## Merge Danger' section" --template "$work/template.md"
( tickets="$hint"$'\n'"$tickets" summary="$own" evidence="$steps" body )
expect "gh's hint above a repo's own template" 1 "gh's own hint" --template "$work/template.md"
( summary=$'## Notes\n\nx' evidence="$own" body )
expect "a heading neither template has" 1 "'## Notes' is not a section" --template "$work/template.md"
( tickets=$'Closes #12, #13' summary="$own" evidence="$steps" body )
expect "its ticket lines are still checked" 1 "is not a 'Closes #N'" --template "$work/template.md"
expect "a template it can't read" 2 "can't read" --template "$work/nope.md"
expect "--template without a file" 2 "--template takes a file" --template

out=$(bash "$here/check-body.sh" 2>&1); code=$?
if [ "$code" = 2 ] && [[ $out == *usage:* ]]; then echo "ok   no arguments"; else echo "FAIL no arguments: exit $code: $out"; failed=1; fi
out=$(bash "$here/check-body.sh" "$work/missing.md" 2>&1); code=$?
if [ "$code" = 2 ] && [[ $out == *"can't read"* ]]; then echo "ok   an unreadable body"; else echo "FAIL an unreadable body: exit $code: $out"; failed=1; fi
expect "a second argument" 2 "takes one body file" extra

exit $failed
