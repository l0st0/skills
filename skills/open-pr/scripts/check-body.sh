#!/usr/bin/env bash
# Checks the parts of a PR body other tools read, against PR-BODY.md: the ticket lines /dev-ship's work-items.sh parses,
# the four sections in order, and the Door line /dev-ship stops on. Also refuses the hint gh prints for agents.
# Usage: check-body.sh <body file> [--template <file>]   (the repo's own PR template, whose headings then stand in for
# Summary and Evidence, in any order, and whose text may sit above the first one)
# Prints one line per finding, "<line>: <what is wrong>", and "check-body: clean" when there is none.
# Exit 0: clean. Exit 1: findings. Exit 2: bad arguments or an unreadable file.
set -uo pipefail
exec python3 -I - "$@" <<'PY'
import re, sys

USAGE = "usage: check-body.sh <body file> [--template <file>]"
SECTIONS = ["Summary", "Evidence", "Review", "Merge Danger"]
OPTIONAL = {"Review"}
# The same forms as dev-ship's work-items.sh and spec.sh accept; change the three together.
NAME = r"[A-Za-z0-9_.-]+"
REF = rf"(?:(?:{NAME}/{NAME})?#[0-9]+|https://github\.com/{NAME}/{NAME}/issues/[0-9]+)"
TICKET = re.compile(rf"(Closes|Refs|Spec:) {REF}")
# gh prints it on stderr, so it gets into a body read from output that merges the two streams.
HINT = "hint: if you need to wait for "

def fail(message):
    print(f"check-body.sh: {message}; {USAGE}", file=sys.stderr)
    sys.exit(2)

def read(path):
    try:
        return open(path).read()
    except OSError as e:
        fail(f"can't read {path}: {e.strerror}")

args, template = sys.argv[1:], None
if "--template" in args:
    at = args.index("--template")
    if at + 1 == len(args):
        fail("--template takes a file")
    template = {m.strip() for m in re.findall(r"^## (.+?)\s*$", read(args[at + 1]), re.M)}
    del args[at:at + 2]
if not args:
    fail("no body file")
if len(args) > 1 or args[0].startswith("-"):
    fail("takes one body file")
text = read(args[0])
if template is not None:
    OPTIONAL |= {"Summary", "Evidence"}

findings, head, sections, order = [], [], {}, []
current, fence = None, False
for no, line in enumerate(text.splitlines(), 1):
    if line.lstrip().startswith(("```", "~~~")):
        fence = not fence
    if not fence and line.startswith(HINT):
        findings.append(f"{no}: gh's own hint, not the body's text: write the body to a file with 'gh pr view --json body -q .body >FILE'")
    heading = None if fence else re.match(r"## (.+?)\s*$", line)
    if heading:
        current = heading[1]
        if current in sections:
            findings.append(f"{no}: a second '## {current}' heading")
        else:
            sections[current] = []
            order.append((no, current))
    elif current is None:
        head.append((no, line.strip()))
    else:
        if not fence and TICKET.fullmatch(line.strip()):
            findings.append(f"{no}: '{line.strip()}' belongs with the ticket lines above '## Summary'")
        sections[current].append((no, line.strip(), fence))

# Ticket lines: Closes and Refs first, then at most one Spec: line.
spec = False
for no, line in head:
    if not line:
        continue
    match = TICKET.fullmatch(line)
    if not match and template is not None and not re.match(r"(Closes|Refs|Spec:)", line):
        continue
    if not match:
        findings.append(f"{no}: '{line}' above '## Summary' is not a 'Closes #N', 'Refs #N' or 'Spec: #N' line")
    elif match[1] == "Spec:":
        if spec:
            findings.append(f"{no}: a second Spec: line")
        spec = True
    elif spec:
        findings.append(f"{no}: '{line}' comes after the Spec: line; Closes and Refs lines go first")

# Sections: the template's four, in its order, none empty; Review only when it has something.
known = []
for no, name in order:
    if template is not None and name in template:
        continue
    if name in SECTIONS:
        known.append((no, name))
    else:
        findings.append(f"{no}: '## {name}' is not a section; they are {', '.join(SECTIONS)}")
for (_, before), (no, name) in zip(known, known[1:]):
    if SECTIONS.index(name) < SECTIONS.index(before):
        findings.append(f"{no}: '## {name}' comes after '## {before}'; the order is {', '.join(SECTIONS)}")
for name in SECTIONS:
    if name not in sections:
        if name not in OPTIONAL:
            findings.append(f"no '## {name}' section")
    elif not any(line for _, line, _ in sections[name]) and name not in (template or ()):
        findings.append(f"'## {name}' is empty" + ("; leave it out" if name in OPTIONAL else ""))

# Merge Danger: a Door of one-way or two-way.
doors = [(no, line[len("**Door:**"):].strip()) for no, line, fenced in sections.get("Merge Danger", [])
         if not fenced and line.startswith("**Door:**")]
if "Merge Danger" in sections and not doors:
    findings.append("'## Merge Danger' has no '**Door:** one-way' or '**Door:** two-way' line")
for no, value in doors:
    if value not in ("one-way", "two-way"):
        findings.append(f"{no}: **Door:** reads '{value}', not one-way or two-way")

for finding in findings:
    print(finding)
if findings:
    sys.exit(1)
print("check-body: clean")
PY
