#!/usr/bin/env bash
# Lists the working tree's paths for /commit, one per line as "<tag> <path>", read from git NUL-separated, so a
# leading space or a quoted name survives:
#   stage    changed, deleted or untracked: it goes in a commit group
#   partial  staged and changed again since (MM): partly staged on purpose, so ask before resetting it
#   secret   untracked and shaped like a secret (.env*, .dev.vars*, *.pem, *.key, *credentials*, *secret*), unless it
#            ends in .example: it stays out until the user names it
# A path holding a control character prints bash-quoted, as $'...'. After the list, a "# note" line says what to do
# with each partial or secret path.
# Usage: stageable.sh [--reset]   (run inside the repo)
# --reset first unstages every path but the partial ones, so earlier staging (a git rm, a git mv) can't ride along
# into the wrong commit.
# Exit 2: an unknown argument. Exit 1: not inside a git repo, or a git command failed, named in one line.
set -uo pipefail
case "${1:-}" in
  "" | --reset) ;;
  *) echo "stageable.sh: unknown argument $1; usage: stageable.sh [--reset]" >&2; exit 2 ;;
esac
git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "stageable.sh: not inside a git repo" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)" || exit 1

exec python3 -I - "${1:-}" <<'PY'
import fnmatch, os, subprocess, sys
sys.stdout.reconfigure(errors="surrogateescape")

def git(*args):
    run = subprocess.run(["git", *args], capture_output=True)
    if run.returncode:
        why = run.stderr.decode(errors="replace").strip().splitlines() or [f"exit {run.returncode}"]
        print(f"stageable.sh: git {args[0]} failed: {why[0].removeprefix('fatal: ')}", file=sys.stderr)
        sys.exit(1)
    return run.stdout

def paths(*args):
    return [p.decode("utf-8", "surrogateescape") for p in git(*args).split(b"\0") if p]

staged = set(paths("diff", "--cached", "--name-only", "--no-renames", "-z"))
unstaged = set(paths("diff", "--name-only", "--no-renames", "-z"))
partial = staged & unstaged
if sys.argv[1] == "--reset" and staged - partial:
    git("reset", "-q", "--", *sorted(staged - partial))
untracked = set(paths("ls-files", "--others", "--exclude-standard", "-z"))

SECRET = (".env*", ".dev.vars*", "*.pem", "*.key", "*credentials*", "*secret*")
secret = {p for p in untracked if not p.lower().endswith(".example")
          and any(fnmatch.fnmatch(os.path.basename(p).lower(), g) for g in SECRET)}
stage = (staged | unstaged | untracked) - partial - secret

def show(path):
    if all(ord(c) >= 32 and c != "\x7f" for c in path):
        return path
    return "$'" + "".join(c if ord(c) >= 32 and c not in "'\\\x7f" else "\\x%02x" % ord(c) for c in path) + "'"

for tag, group in (("stage", stage), ("partial", partial), ("secret", secret)):
    for path in sorted(group):
        print(tag, show(path))
if partial:
    print("# note partial: ask before unstaging it (git reset -q -- <path>). Where you can't ask, keep its staging, leave it out"
          " of every group, stage only each group's untracked paths with git add -- <paths>, and commit with git commit -- <paths>.")
if secret:
    print("# note secret: it stays out until the user's AskUserQuestion answer, naming the path, says to stage it.")
PY
