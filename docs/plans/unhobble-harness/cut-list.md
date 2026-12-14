# Cut list: unhobble the core harness

Each entry names the rule, the article category, and why it can go. Categories used:

- **Process prescription:** how-to text where the model can choose the order or wording.
- **Repeated reason:** a "why" the step or another skill already states.
- **Restated elsewhere:** the same instruction stated twice, or by the skill it calls.
- **Aside:** an example or note that does not change behaviour.

No `[guardrail]` or gate wording changed in these files. The audit used the `no-prose` classification by hand: `prompt-audit` and `harness-audit` do not exist in this setup (a grep of `~/.claude/skills` and `~/.claude/plugins` found neither).

## 05: kirito-mode router and routes

Words before -> after: `SKILL.md` 1386 -> 1257; `bug` 272 -> 241; `feature` 1050 -> 927; `pr` 360 -> 304; `refactor` 189 -> 166; `small` 149 -> 134; `understand` 148 -> 129. Total 3554 -> 3158.

Kept on purpose: the `Route: <name> - <reason>` line, every route's step order, the decision-log entry shape and its "only definition" label, Retry by cause, Escalation, the revert-unrequested-changes rule (2026-12-02 retro), the `pr` single-session-on-Sonnet rule (decision log 2026-12-02), the no-`Monitor`/no-polling rule, and the Finish order.

| Where | Change | Category |
|---|---|---|
| `SKILL.md` section 1 Signals | Shortened; `wayfinder` note folded in | Aside |
| `SKILL.md` section 2 | Bracketed-step conditions merged into one sentence; line on which routes have own files removed | Restated elsewhere |
| `SKILL.md` section 3 | Verify, run-before-ask, verify-finding, decision log, subagents, model switch points reworded shorter; the "re-bills the whole context" and "inline implementation unchanged" lines removed | Repeated reason |
| `SKILL.md` section 4 | Intro line shortened | Aside |
| `routes/pr.md` step 0 | One shorter paragraph, same branches | Process prescription |
| `routes/pr.md` steps 1-2 | "dispatches a fresh reviewer each round" removed (`review-loop` owns it) | Restated elsewhere |
| `routes/bug.md`, `refactor.md`, `small.md`, `understand.md` | Sentences tightened; sub-bullet lists folded into sentences | Process prescription |
| `routes/feature.md` steps 0-5 | What each skill writes (ADRs, file layout, `GLOSSARY.md`) removed where the skill states it | Restated elsewhere |
| `routes/feature.md` step 6 | Delegate bullet and mark-done paragraph tightened; the line "later spec writing means a new Opus session" removed (said in `SKILL.md` section 3) | Repeated reason |
