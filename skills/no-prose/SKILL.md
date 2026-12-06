---
name: no-prose
description: "Audit the prose that agents read, turn each enforceable rule into a check, and prune what is left by a rule written in advance. Report bytes before and after. Use for /no-prose."
disable-model-invocation: true
---
<!-- ported from cursor/plugins pstack@aa9d1dfe (MIT), rewritten in own words: classify, enforce, and report kept; the multi-model ablation is replaced by one same-model check, see THIRD_PARTY.md -->

# No prose

Prose that a machine can check costs tokens on every session and still gets ignored. Find it, replace it with a check, and keep only the judgment a check cannot hold.

Scope is the repository root, or the files and folders the user names.

## 1. Inventory and classify

List every agent-facing text file in scope: `AGENTS.md`, `CLAUDE.md`, rules files, skills, and specs or architecture docs that agents read. Record each file's bytes and the total.

Sort each claim, not each file, into one class:

- **Restates code:** a type, a script, or a lint already says it.
- **Enforceable:** a type, lint, test, or hook could say it.
- **Judgment:** no check can hold it.

## 2. Enforce first, then delete

Follow `skills/correct` for the order of levels (architecture, types, lint, test, docs last). Do not restate that order here.

1. Delete each claim that restates code.
2. Turn each enforceable claim into a check. A lint or hook error names the fix. Make the check fail on a real violation from the repo's history or a fresh one, and show that failure, before you delete the prose. Leave no prose beside the check that replaces it.
3. Never delete an operational or security rule unless real code enforces it and passes. A sketch of code you did not run is not enforcement. When the check is optional (a hook the user may not install), keep one line of prose that names the check.
4. Shrink always-on files (`AGENTS.md`, `CLAUDE.md`) to what no check catches. Move judgment that applies to one kind of task into an on-demand skill or a path-scoped rule.

If nothing is left after step 2, or the only survivors are short operational or policy rules, stop and report. Skip the ablation and the byte ceremony.

## 3. Measure what survives (optional)

Run this only when a block of surviving prose is long enough to doubt. Pick one real task with a test that grades it. Run same-model subagents on clean commits, 3 per arm: one with the text, one without. Fix the prune rule before the first run, for example "drop the text unless its median beats the other arm by 2 points with no test regressions". Grade by the tests, not by a model's opinion.

## 4. Report, prune, and encode failures

1. Report each file's class counts, bytes before and after, and the checks you added.
2. List each text no run opened and each case where the text helped or hurt.
3. Apply the prune rule exactly as written. Do not keep text that missed the bar.
4. Turn each failure that repeated across runs into a type, lint, or test. Do not add prose for it.
