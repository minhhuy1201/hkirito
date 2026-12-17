# Decision log: kirito-mode

Spec: [docs/specs/kirito-mode.md](../specs/kirito-mode.md). The newest entry wins, then the spec.

## 2026-12-15 - add a ui route for existing app UI

- **Decided by:** user
- **Decision:** `/kirito-mode` has a seventh route, `ui`, for improving how existing app UI looks and feels with no new behaviour. It runs `interface-design` (direction, then build), `interface-design-review` (report only, when existing screens change), and `interface-design-deslop` on the diff, then the usual Finish. `interface-design-review` and `interface-design-deslop` are model-invocable so the route can run them. `small` keeps one known UI tweak.
- **Reason:** No route fit visual improvement of existing UI: `feature` is for new behaviour, `refactor` uses `codebase-design` and keeps tests unchanged, `small` is 1-2 files. A skill with `disable-model-invocation: true` cannot be run by the router, so the flag was dropped from both skills.
- **Changes:** spec Implementation decisions "Routes:" line, which now also includes `ui`; the route table in `docs/plans/kirito-mode.md` that the spec calls the contract (new `ui` row; `small` narrowed to one known UI tweak).

## 2026-12-17 - delegate mode is the feature route default, and tickets run without stops

- **Decided by:** user
- **Decision:** the `feature` route runs step 6 in delegate mode by default: one fresh `implementer` per ticket. `--inline` (or asking to implement inline) turns it off; `--delegate` is still accepted and changes nothing. Between tickets the main session goes on without stopping, asking, or suggesting `/clear`; it stops only for a conflict a hand-back raises, a blocked ticket, or a `CLAUDE.md` gate. The step 5 boundary message no longer names `--delegate`, and warns against `--inline` when a ticket is tagged `Model: opus`.
- **Reason:** a sweep of sessions since 2026-11-15 found many "tiếp đi" prompts and a project memory saying the user was annoyed when work stopped between tickets. Fresh implementers keep the main context small, so a stop for `/clear` buys nothing. The user approved it in a session: "làm 7 luôn", then overrode the plan-mode guardrail.
- **Changes:** `docs/specs/cheaper-review-loop.md` Implementation Decisions "Main session model" paragraph (`/kirito-mode [--delegate] feature <plan dir>`); `docs/specs/sync-upstream-2026-11.md` Problem Statement (delegate mode as `/kirito-mode --delegate`) and user story 9; plan ticket `docs/plans/cheaper-review-loop/10-opus-ticket-routing.md` acceptance line (boundary message "recommends `--delegate`"); `docs/specs/vendor-pstack-matt.md` user story 27 and its Implementation Decisions `feature` bullet, and plan ticket `docs/plans/vendor-pstack-matt/08-wayfinder-decision-log.md` acceptance line (each "`/clear` between tickets on long features"); `skills/kirito-mode/SKILL.md` section 2 delegate paragraph and argument hint; `routes/feature.md` step 5 boundary and step 6; `agents/implementer.md` description; `CLAUDE-huykrito.md` "Model routing"; README delegate section.

## 2026-12-17 - invoke caveman-commit by its bare name

- **Decided by:** user
- **Decision:** routes and skills invoke the commit skill as `caveman-commit`, never `caveman:caveman-commit`.
- **Reason:** the caveman skills are installed as user skills under `~/.claude/skills/`, not as a plugin, so `Skill(caveman:caveman-commit)` failed with "Unknown skill: caveman:caveman-commit" and the agent had to retry with the bare name.
- **Changes:** spec Solution paragraph (line 17) and plan lines 11 and 81 that name `caveman:caveman-commit` now mean `caveman-commit`, and the `caveman:*` name in `docs/specs/vendor-pstack-matt.md` (line 108) now means the bare `caveman-*` names; `skills/kirito-mode/SKILL.md`, `skills/tidy/SKILL.md`, `output-styles/caveman.md` Boundaries.
