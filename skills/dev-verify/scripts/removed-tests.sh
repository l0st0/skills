#!/usr/bin/env bash
# Lists the tests a change takes away: each JavaScript or TypeScript test whose title is gone or newly skipped at HEAD,
# and in any other language each deleted test file, and each one that lost lines, which it can't read. A test moved to another file keeps its title, so it isn't listed;
# a retitled one is.
# Usage: removed-tests.sh <base>   (run inside the repo, with the change committed)
# Exit 0: none. Exit 3: it lists some. Exit 2: bad usage, or a base git can't read.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: removed-tests.sh <base>" >&2; exit 2; }
cd "$(git rev-parse --show-toplevel)" || exit 2
base=$(git merge-base "$1" HEAD) || { echo "removed-tests.sh: can't find a merge-base with $1" >&2; exit 2; }
exec python3 -I - "$base" <<'PY'
import collections, re, subprocess, sys

base = sys.argv[1]
SCRIPT = re.compile(r"\.[cm]?[jt]sx?$")
TEST_FILE = re.compile(r"(^|/)(__tests__|tests?|spec|e2e)/|[._-](test|spec)\.[a-z]+$|(^|/)test_[^/]+\.py$", re.I)
CALL = re.compile(r"(?<![\w.$])(x?(?:it|test)|f?(?:it)|x?describe)((?:\.\w+)*)(?:<[^()`]*>)?\s*(?=[(`])")
TITLE = re.compile(r"""\(\s*(["'`])((?:\\.|(?!\1).)*)\1""", re.S)
SKIPS = {"skip", "todo", "fixme", "fails", "skipIf", "runIf"}

def git(*args):
    return subprocess.run(["git", "-c", "core.quotePath=false", *args], check=True, capture_output=True).stdout.decode(errors="replace")

def files(kinds):
    names = git("diff", "--name-only", "--no-renames", "-z", f"--diff-filter={kinds}", base, "HEAD").split("\0")
    return [n for n in names if n and TEST_FILE.search(n)]

def after_group(text, at):
    """The index past the parenthesised group or template literal that opens at text[at]."""
    if text[at] == "`":
        end = text.find("`", at + 1)
        return len(text) if end < 0 else end + 1
    depth, quote = 0, None
    while at < len(text):
        char = text[at]
        if quote:
            if char == "\\":
                at += 1
            elif char == quote:
                quote = None
        elif char in "\"'`":
            quote = char
        elif char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                return at + 1
        at += 1
    return at

def tests(ref, name):
    """Each test in the file as (title, skipped, line)."""
    text = git("show", f"{ref}:{name}")
    blank = lambda m: re.sub(r"[^\n]", " ", m[0])
    text = re.sub(r"^[ \t]*/\*.*?\*/", blank, text, flags=re.S | re.M)
    text = re.sub(r"^[ \t]*//.*$", blank, text, flags=re.M)
    skipped_until = 0
    for call in CALL.finditer(text):
        word, mods = call[1], set(call[2].split(".")) - {""}
        at = call.end()
        # test.each(rows)("title") and test.skipIf(condition)("title") carry the title in a second call.
        if mods & {"each", "for", "skipIf", "runIf"} or text[at] == "`":
            at = after_group(text, at)
            while at < len(text) and text[at].isspace():
                at += 1
        title = TITLE.match(text, at)
        if not title:
            continue
        skip = word.startswith("x") or bool(mods & SKIPS)
        if word.endswith("describe"):
            if skip:
                skipped_until = max(skipped_until, after_group(text, at))
            continue
        yield title[2], skip or call.start() < skipped_until, text.count("\n", 0, call.start()) + 1

OTHER_CODE = re.compile(r"\.(py|rb|go|rs|java|kts?|swift|php|cs|fs|exs?|scala|clj|dart|c|cc|cpp|m|mm|lua|pl|r|jl|sh|bash|zsh|bats|feature)$", re.I)

before, after = collections.defaultdict(list), collections.defaultdict(list)
found = []
for name in files("DM"):
    if SCRIPT.search(name):
        for title, skip, line in tests(base, name):
            before[title].append((skip, name, line))
    elif name in files("D"):
        found.append(f"deleted  {name}")
    elif OTHER_CODE.search(name):
        lost = git("diff", "--numstat", "--no-renames", base, "HEAD", "--", name).split("\t")[1]
        if lost not in ("0", "-"):
            found.append(f"unread   {name}: {lost} lines changed or removed, compare its tests by hand")
for name in files("AM"):
    if SCRIPT.search(name):
        for title, skip, line in tests("HEAD", name):
            after[title].append((skip, name, line))

for title, old in before.items():
    new = after.get(title, [])
    for skip, name, line in old[len(new):]:
        found.append(f"removed  {name}:{line}  {title}")
for title, new in after.items():
    allowed = sum(skip for skip, _, _ in before.get(title, []))
    for skip, name, line in [t for t in new if t[0]][allowed:]:
        if title in before:
            found.append(f"skipped  {name}:{line}  {title}")

print("\n".join(found) or "no test removed or skipped")
sys.exit(3 if found else 0)
PY
