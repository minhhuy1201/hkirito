---
name: route-bug-button
description: A broken button on one browser routes to bug
tags: [route]
runs: 1
model: claude-sonnet-5-5
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
---
/kirito-mode the Save button does nothing when I click it in Safari, but it works in Chrome
