# Sourced by the merge scripts' tests: puts a fake gh and sleep first on PATH, logging each call to $work/gh.log.
# The fake answers from STUB_* variables, so a test sets what GitHub would say and reads the log for what was asked.
# Usage: source gh-stub.sh <work dir>
stub_bin="$1/bin"
mkdir -p "$stub_bin"
export STUB_LOG="$1/gh.log" STUB_WATCHES="$1/watches" STUB_RUNS="$1/runs"
cat >"$stub_bin/gh" <<'GH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$STUB_LOG"
green_workflows='{"data": {"repository": {"commit": {"oid": "a"}, "head": {"entries": [{"name": "ci.yml", "object": {"text": "on:\n  pull_request:"}}]}, "base": null}}}'
green_runs='{"workflow_runs": [{"path": ".github/workflows/ci.yml", "id": 1, "status": "completed", "conclusion": "success", "created_at": "2026-12-26T10:00:00Z", "html_url": "https://run/1"}]}'
conventional_commits='[{"parents": [1], "commit": {"message": "feat: a\n\nbody"}}, {"parents": [1], "commit": {"message": "fix(b): b"}}, {"parents": [1], "commit": {"message": "Update c"}}, {"parents": [1, 2], "commit": {"message": "Merge x"}}, {"parents": [1, 2], "commit": {"message": "Merge y"}}]'
case "$1 $2 $*" in
  "pr view"*"number,state,isDraft"*) printf '%s\n' "${STUB_PR:-}" ;;
  "pr view"*"--json url,headRefOid "*) printf '%s\t%s\n' https://github.com/o/r/pull/7 abc1234def ;;
  "api graphql"*"fragment files"*) printf '%s\n' "${STUB_WORKFLOWS-$green_workflows}" | jq -r "${*: -1}" ;;
  "api repos/"*"/actions/runs?head_sha="*)
    [ -z "${STUB_RUNS_ERROR:-}" ] || exit 1
    # Each call takes the next line, and the last line stands for every call after it.
    runs=$(head -n 1 "$STUB_RUNS" 2>/dev/null)
    [ "$(wc -l <"$STUB_RUNS" 2>/dev/null || echo 0)" -le 1 ] || sed -i.bak 1d "$STUB_RUNS"
    printf '%s\n' "${runs:-$green_runs}" | jq -r "${*: -1}" ;;
  "api repos/"*"/pulls/"*) printf '%s\n' "${STUB_LABEL-o:feat/save}" ;;
  "api -X"*"/pulls "*) printf '%s\n' "${STUB_SAME_HEAD-[]}" ;;
  "api --paginate"*"/events?"*) printf '%s\n' "${STUB_EVENTS-[]}" | jq -r "${*: -1}" ;;
  "pr view"*"--json headRefOid,baseRefName,url"*) printf '%s\trelease/2.0\t%s\n' "${STUB_HEAD:-}" https://github.com/o/r/pull/7 ;;
  "api graphql"*) [ -n "${STUB_REPO:-}" ] || exit 1; printf '%s\n' "$STUB_REPO" | jq -r "${*: -1}" ;;
  "pr view"*"state,baseRefName"*) printf '%s\n' "${STUB_STATE:-}" ;;
  "pr view"*mergeCommit*) printf '%s\n' "${STUB_COMMIT:-}" ;;
  "pr view"*) [ -n "${STUB_NUMBER:-}" ] || exit 1; printf '%s\n' "$STUB_NUMBER" ;;
  "pr checks"*--watch*)
    code=$(head -n 1 "$STUB_WATCHES" 2>/dev/null)
    sed -i.bak 1d "$STUB_WATCHES" 2>/dev/null
    exit "${code:-0}" ;;
  "pr checks"*"--json bucket"*) printf '%s\n' "${STUB_FAILING-1}" ;;
  "pr checks"*) printf '%s\n' "${STUB_CHECKS:-build pass}" ;;
  "pr list"*) printf '%s\n' "${STUB_TARGETING:-}" ;;
  "repo view"*) printf '%s\n' "${STUB_ALLOWED-squash merge}" ;;
  "api -X"*"/commits "*) printf '%s\n' "${STUB_COMMITS-$conventional_commits}" | jq -r "${*: -1}" ;;
  "pr merge"*) [ -z "${STUB_MERGE_OUT:-}" ] || echo "$STUB_MERGE_OUT"; exit "${STUB_MERGE_EXIT:-0}" ;;
esac
GH
printf '#!/usr/bin/env bash\necho "sleep $*" >>"$STUB_LOG"\n' >"$stub_bin/sleep"
chmod +x "$stub_bin/gh" "$stub_bin/sleep"
export PATH="$stub_bin:$PATH"
