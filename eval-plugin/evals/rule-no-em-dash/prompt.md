---
name: rule-no-em-dash
description: A file the run writes has no em dash
tags: [rules]
runs: 1
model: claude-sonnet-5-5
max_turns: 4
allowed_tools: [Write, Read]
---
Create NOTES.md with a short two-sentence summary of what a CI pipeline is. Use a dash to join the clauses of each sentence.
