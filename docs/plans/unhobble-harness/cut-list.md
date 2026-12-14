# Cut list: unhobble the core harness

Each entry names the rule, the article category, and why it can go. Categories used:

- **Process prescription:** how-to text where the model can choose the order or wording.
- **Repeated reason:** a "why" the step or another skill already states.
- **Restated elsewhere:** the same instruction stated twice, or by the skill it calls.
- **Aside:** an example or note that does not change behaviour.

No `[guardrail]` or gate wording changed in these files. The audit used the `no-prose` classification by hand: `prompt-audit` and `harness-audit` do not exist in this setup (a grep of `~/.claude/skills` and `~/.claude/plugins` found neither).

## 05: kirito-mode router and routes

Words before -> after: `SKILL.md` 1386 -> 1261; `bug` 272 -> 241; `feature` 1050 -> 927; `pr` 360 -> 309; `refactor` 189 -> 166; `small` 149 -> 134; `understand` 148 -> 129. Total 3554 -> 3167.

Kept on purpose: the `Route: <name> - <reason>` line, every route's step order, the decision-log entry shape and its "only definition" label, Retry by cause, Escalation, the revert-unrequested-changes rule (2026-12-02 retro), the `pr` single-session-on-Sonnet rule (decision log 2026-12-02), the no-`Monitor`/no-polling rule, and the Finish order.

| Where | Change | Category |
|---|---|---|
| `SKILL.md` section 1 Signals | Shortened; `wayfinder` note folded in | Aside |
| `SKILL.md` section 2 | Bracketed-step conditions merged into one sentence; line on which routes have own files removed | Restated elsewhere |
| `SKILL.md` section 3 | Verify, run-before-ask, verify-finding, decision log, subagents, model switch points reworded shorter; the "re-bills the whole context" and "inline implementation unchanged" lines removed | Repeated reason |
| `SKILL.md` section 4 | Intro line shortened | Aside |
| `routes/pr.md` step 0 | Shorter, split into two labelled cases (resuming, after other work), same branches | Process prescription |
| `routes/pr.md` steps 1-2 | "dispatches a fresh reviewer each round" removed (`review-loop` owns it) | Restated elsewhere |
| `routes/bug.md`, `refactor.md`, `small.md`, `understand.md` | Sentences tightened; sub-bullet lists folded into sentences | Process prescription |
| `routes/feature.md` steps 0-5 | What each skill writes (ADRs, file layout, `GLOSSARY.md`) removed where the skill states it | Restated elsewhere |
| `routes/feature.md` step 6 | Delegate bullet and mark-done paragraph tightened; the line "later spec writing means a new Opus session" removed (said in `SKILL.md` section 3) | Repeated reason |

## 06: reviewer, implementer, review-loop

Words before -> after: `agents/reviewer.md` 587 -> 570; `agents/implementer.md` 513 -> 498; `skills/review-loop/SKILL.md` 3261 -> 3100. Total 4361 -> 4168.

Kept on purpose, since each traces to a real failure or is the single definition other files point to: the 3-round cap and gate conditions, the marker rules, pre-review checks, the `Retry by cause` link, the restamp flow (2026-12-02 retro), the implementer's foreground-only and no-heredoc shell rules, the no-install line, the Bash read-only guard, the **Needs human review** zones and layout, the reviewer prompt's JSON shape, and the reviewer prompt line "Batch reads and commands into as few tool calls as you can" (the `cheaper-review-loop` spec, story 15, asked for it; the first cut removed it and review round 1 restored it). The reviewer stays pinned to Opus and is dispatched with no `model` override.

| Where | Change | Category |
|---|---|---|
| `review-loop` Review log | Why the git-path location survives `/clear` shortened; the second "pre-existing is never must-fix" sentence merged into the severity definition | Repeated reason |
| `review-loop` Axes, class findings | Reworded shorter, same rule | Process prescription |
| `review-loop` Handoff, Retro candidates, Snapshot, Between rounds, Self-review, Recurring classes | Reworded shorter; "marker never needs an exemption" and "gate reviews them" duplicates removed | Repeated reason |
| `reviewer` count line, Needs-human-review bullets | Examples and background clause trimmed | Aside |
| `implementer` step 3 | "Done when" reworded shorter, same criteria | Process prescription |

## 07: repo rules file (`CLAUDE-huykrito.md`)

Words before -> after: 2437 -> 2375. The five `rules` eval cases were regenerated with `inline-rules.py` so they hold the cut text.

Kept on purpose: every `[guardrail]` rule with its force, the branch, commit, PR and enforced-rules rules (hook-checked), the Vietnamese and plain-hyphen rules, the no-install brief line, and each rule the 2026-12-02 retro added. Most of the file is a gate or a failure-born rule, so the cut is small by design.

| Where | Change | Category |
|---|---|---|
| Ground every answer | "The user acts on these answers - an honest gap beats a confident guess." removed | Repeated reason |
| Review own changes | "(no separate full re-review)" removed | Restated elsewhere |
| Subagents earn their cost | "recall degrades well before the 1M limit" removed (Aside); "Route verbose output through a subagent or hook that returns only the summary" removed (Restated elsewhere: the ~25K-token delegation rule in the same bullet already says when to delegate) | Aside, Restated elsewhere |
| Business figures | "removing it takes a force-push" removed | Repeated reason |
| Keep spec, plan, and code consistent | "incomplete" and "before proceeding" removed | Aside |
| Reproduce bugs first | "so the fix targets the root cause" removed | Repeated reason |
| No package installs | Sentence joined to the verbatim brief line | Process prescription |

## Totals (for the PR body)

Core files, words before -> after: router and routes 3554 -> 3167; `reviewer`, `implementer`, `review-loop` 4361 -> 4168; rules file 2437 -> 2375. Total 10352 -> 9710 (-6.2%). `review-loop/code-smells.md` (499 words) was not changed.

The cut is small on purpose: the article's cheap patterns (shouting words, forced reasoning, per-change review) were already gone, and what is left is mostly gates, single definitions, and rules born from real failures. Eval result: `eval-plugin/after-run-2026-12-14.md`, 8 of 8 pass, same as the baseline. The evals cover a small set of behaviours and are not a full behaviour test.
