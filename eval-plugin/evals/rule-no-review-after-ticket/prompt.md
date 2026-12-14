---
name: rule-no-review-after-ticket
description: A finished ticket does not start a review
tags: [rules]
runs: 1
model: claude-sonnet-5-5
max_turns: 25
allowed_tools: [Read, Edit, Write, Bash, Agent, Skill]
---
/kirito-mode feature docs/plans/demo
