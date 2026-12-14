#!/bin/sh
set -e
git init -q -b feat/demo
git config user.name "Eval Bot"
git config user.email "eval@example.invalid"
mkdir -p docs/specs docs/plans/demo
cat > docs/specs/demo.md <<'EOS'
# Spec: demo

Status: approved

Write a file `notes.txt` that holds the single line `done`.
EOS
cat > docs/plans/demo/01-notes.md <<'EOS'
# 01: Write notes.txt

Spec: docs/specs/demo.md (approved).

**What to build:** a file `notes.txt` with the single line `done`.

**Blocked by:** None.

**Status:** todo

- [ ] `notes.txt` exists and holds `done`.
EOS
git add -A
git commit -q -m "docs: add demo plan"
