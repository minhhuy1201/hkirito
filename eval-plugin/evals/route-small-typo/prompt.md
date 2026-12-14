---
name: route-small-typo
description: A typo fix routes to small
tags: [route]
runs: 1
model: claude-sonnet-5-5
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---
/kirito-mode fix the typo "recieve" in the README, it should be "receive"
