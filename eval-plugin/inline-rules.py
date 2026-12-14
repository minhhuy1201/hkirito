#!/usr/bin/env python3
"""Inline the repo rules file into the append_system_prompt (in case.yaml, since prompt.md frontmatter fails above about 15 KB) of every case tagged `rules`.

Eval runs load no CLAUDE.md, so the rules under test must arrive as a system prompt.
Usage: inline-rules.py [--check] [rules-file]   (default: ../CLAUDE-huykrito.md)
--check exits 1 when a tagged case is out of date.
"""
import json, pathlib, re, sys

here = pathlib.Path(__file__).resolve().parent
args = [a for a in sys.argv[1:] if a != "--check"]
check = "--check" in sys.argv[1:]
rules_path = pathlib.Path(args[0]) if args else here.parent / "CLAUDE-huykrito.md"
line = "append_system_prompt: " + json.dumps(rules_path.read_text(), ensure_ascii=False)

stale = []
for prompt in sorted((here / "evals").glob("*/prompt.md")):
    m = re.match(r"---\n(.*?)\n---\n", prompt.read_text(), re.S)
    if not m or not re.search(r"^tags:\s*\[(.*,\s*)?rules(\s*,.*)?\]", m.group(1), re.M):
        continue
    case = prompt.with_name("case.yaml")
    if not case.exists():
        sys.exit("missing " + str(case.relative_to(here)) + " for a case tagged rules")
    text = case.read_text()
    body = re.sub(r"^  append_system_prompt:.*\n", "", text, flags=re.M)
    if "execution:\n" in body:
        new = body.replace("execution:\n", "execution:\n  " + line + "\n", 1)
    else:
        new = body.rstrip("\n") + "\nexecution:\n  " + line + "\n"
    if new != text:
        stale.append(case)
        if not check:
            case.write_text(new)

for p in stale:
    print(("stale: " if check else "updated: ") + str(p.relative_to(here)))
sys.exit(1 if (check and stale) else 0)
