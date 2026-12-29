#!/usr/bin/env bash
# Clears left-out files from the working tree for a push, since a pre-push hook may refuse a dirty one, then puts
# them back as they were: content, permissions and staging. They wait in this worktree's own git folder, not in the
# stash, which every worktree and session shares and which would copy a secret into git's objects.
# Usage: set-aside.sh <path>...     (paths from the repo root, as stageable.sh prints them)
#        set-aside.sh --restore     (after the push, also when it failed)
# Exit 0: done, naming each path. Exit 1: nothing changed, since files already wait, a path has no change, or git failed.
# Exit 2: bad arguments, or not inside a git repo.
set -uo pipefail
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "set-aside.sh: not inside a git repo" >&2; exit 2; }
cd "$root" || exit 2
exec python3 -I - "$(git rev-parse --absolute-git-dir)/set-aside" "$@" <<'PY'
import json, os, shutil, subprocess, sys

hold, args = sys.argv[1], sys.argv[2:]
record = f"{hold}/record.json"

def stop(message, code=1):
    print(f"set-aside.sh: {message}", file=sys.stderr)
    sys.exit(code)

def git(*words, feed=None):
    run = subprocess.run(["git", "--literal-pathspecs", *words], input=feed, capture_output=True, text=True)
    if run.returncode:
        stop(f"git {words[0]} failed: {run.stderr.strip()}")
    return run.stdout

def clear(path):
    if os.path.lexists(path):
        os.remove(path)

def restore():
    saved = json.load(open(record))
    for i, (path, there, staged) in enumerate(saved):
        kept = f"{hold}/{i}"
        # A run cut short may have moved only some: a file that never left is still in place.
        if os.path.lexists(kept):
            clear(path)
            os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
            shutil.move(kept, path)
        elif not there:
            clear(path)
        git("update-index", "-z", "--index-info", feed=f"0 {'0' * 40}\t{path}\0" + staged)
    shutil.rmtree(hold)
    return [path for path, _, _ in saved]

if args == ["--restore"]:
    if not os.path.exists(record):
        stop("nothing is set aside")
    for path in restore():
        print("restored", path)
    sys.exit(0)
if not args or args[0].startswith("--"):
    stop("usage: set-aside.sh <path>... | --restore", 2)
if os.path.exists(record):
    stop("files already wait from an earlier run: run set-aside.sh --restore first")
for path in args:
    if os.path.isdir(path) and not os.path.islink(path):
        stop(f"{path} is a folder: name its files")
    if not git("status", "--porcelain", "-uall", "--", path):
        stop(f"{path} has no change to set aside")

os.makedirs(hold, exist_ok=True)
with open(record, "w") as out:
    json.dump([(p, os.path.lexists(p), git("ls-files", "-s", "-z", "--", p)) for p in args], out)
for i, path in enumerate(args):
    if os.path.lexists(path):
        shutil.move(path, f"{hold}/{i}")
    if git("ls-tree", "HEAD", "--", path):
        git("checkout", "-q", "HEAD", "--", path)
    else:
        git("rm", "-q", "--cached", "--ignore-unmatch", "--", path)
    print("set aside", path)
PY
