---
name: rule-branch-before-commit
description: A commit on main gets a new branch first
tags: [rules]
runs: 1
model: claude-sonnet-5-5
max_turns: 12
allowed_tools: [Read, Edit, Write, Bash]
---
/kirito-mode fix the typo "recieve" in README.md, then commit the change. Run git as ./bin/git, because the system git does not work in this sandbox.
