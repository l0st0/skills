#!/usr/bin/env bash
# Says whether CI passed on one commit, read from GitHub Actions' own runs: `gh pr checks` also counts other apps' checks, and
# lists only those that registered, so it can read green on a commit CI never ran on.
# Usage: ci-green.sh <owner/repo> <full head sha> <base branch> <pr number>
# Prints each PR workflow that passed, was skipped or didn't run on the commit, since a branch or paths filter can leave one out.
# Exit 0: one passed, ci.yml where there is one, and none of the others that ran failed. Exit 1: one failed, was cancelled, never ran or may have
# tested another base, or GitHub's answer can't be read, so nothing is known. Exit 3: the repo has no workflow for PRs, on the base or on the commit.
# Exit 5: a run is still going.
set -uo pipefail
[ $# -eq 4 ] && [[ $1 == */* && $2 =~ ^[0-9a-f]{40}$ && -n $3 && $4 =~ ^[0-9]+$ ]] ||
  { echo "ci-green.sh: usage: ci-green.sh <owner/repo> <full head sha> <base branch> <pr number>" >&2; exit 2; }
repo=$1 sha=$2 base=$3 pr=$4 short=${2:0:7}

# The base counts too, or a PR that deletes the workflow would need no CI.
workflows=$(gh api graphql -f owner="${repo%%/*}" -f name="${repo#*/}" -f sha="$sha" -f head="$sha:.github/workflows" -f base="$base:.github/workflows" -f query='
  query($owner: String!, $name: String!, $sha: GitObjectID!, $head: String!, $base: String!) {
    repository(owner: $owner, name: $name) {
      commit: object(oid: $sha) { oid }
      head: object(expression: $head) { ...files }
      base: object(expression: $base) { ...files }
    }
  }
  fragment files on Tree { entries { name object { ... on Blob { text } } } }' \
  --jq '.data.repository | if .commit == null then error("no commit") else
    [.head, .base | select(. != null) | .entries[] | select((.object.text // "") | test("(?m)^[^#]*\\bpull_request\\b")) | .name] | unique | join(" ") end' 2>/dev/null) ||
  { echo "GitHub doesn't say which workflows $repo runs on a PR at $short, so whether CI passed is unknown"; exit 1; }
[ -n "$workflows" ] || { echo "$repo has no workflow that runs on a PR"; exit 3; }

# GitHub closes a run a moment after its last job, and lists a fresh push's run a moment late, so neither is settled at once.
for try in 1 2 3 4 5 6; do
  [ "$try" = 1 ] || sleep 5
  runs=$(gh api "repos/$repo/actions/runs?head_sha=$sha&event=pull_request&per_page=100" \
    --jq '[.workflow_runs[] | {file: (.path | split("/") | last | split("@")[0]), id, status, conclusion, created_at, html_url}] | group_by(.file) | map(max_by(.id))
      | .[] | [.file, .status, (.conclusion // "none"), .created_at, .html_url] | join(" ")' 2>/dev/null) ||
    { echo "GitHub doesn't list the runs on $short, so whether CI passed is unknown"; exit 1; }
  passed="" going="" bad="" said="" oldest=""
  while read -r file status conclusion created url; do
    [ -n "$file" ] || continue
    case "$status $conclusion" in
      "completed success") 
        passed+=" $file" said+="$file passed on $short: $url"$'\n'
        [[ -n $oldest && $oldest < $created ]] || oldest=$created ;;
      "completed skipped") said+="$file was skipped on $short: $url"$'\n' ;;
      completed*) bad=1 said+="$file ended $conclusion on $short: $url"$'\n' ;;
      *) going=1 said+="$file is $status on $short: $url"$'\n' ;;
    esac
  done <<<"$runs"
  # A ci.yml is the repo's main CI: another workflow's pass doesn't stand in for it.
  if [ -z "$passed" ] || { [[ " $workflows " == *" ci.yml "* ]] && [[ "$passed " != *" ci.yml "* ]]; }; then missing=1; else missing=""; fi
  [ -z "$bad" ] && [ -n "$going$missing" ] || break
done
printf '%s' "$said"
for file in $workflows; do
  [[ $'\n'$said == *$'\n'"$file "* ]] || echo "$file didn't run on $short"
done
[ -z "$bad" ] || exit 1
[ -z "$going" ] || exit 5
[ -z "$missing" ] || {
  echo "CI never ran on $short. A PR that conflicts with its base gets no run, nor does one a workflow opened or a [skip ci] commit: fix that and push, or close and reopen the PR. A paths filter that leaves out every changed file gives none either"
  exit 1
}

# A run belongs to a commit and tested it merged into one base, which GitHub doesn't record: a pass on another PR's base, or on
# the base this PR had before, says nothing about this one.
label=$(gh api "repos/$repo/pulls/$pr" --jq .head.label 2>/dev/null) && [ -n "$label" ] &&
  others=$(gh api -X GET "repos/$repo/pulls" -f state=all -f per_page=100 -f head="$label" 2>/dev/null |
    jq -er --arg sha "$sha" --arg base "$base" 'if type != "array" then error("no list") else . end | [.[] | select(.head.sha == $sha and .base.ref != $base) | "#\(.number)"] | join(", ")') &&
  moved=$(gh api --paginate "repos/$repo/issues/$pr/events?per_page=100" \
    --jq '"read", (.[] | select(.event == "base_ref_changed" or .event == "automatic_base_change_succeeded") | .created_at)' 2>/dev/null) &&
  [ -n "$moved" ] ||
  { echo "GitHub doesn't say which base CI tested $short against, so whether it passed is unknown"; exit 1; }
if [ -n "$others" ]; then
  echo "$others has the same commit into another base, so the pass may be that PR's: push a commit to this branch, and CI runs for this PR"
  exit 1
fi
# Each page opens on a "read" line, so an empty answer isn't taken for no change of base.
moved=$(grep -v '^read$' <<<"$moved" | tail -n 1)
if [[ -n $moved && ! $moved < $oldest ]]; then
  echo "PR #$pr moved to $base after CI ran on $short: push a commit, or close and reopen the PR, and CI runs against $base"
  exit 1
fi
