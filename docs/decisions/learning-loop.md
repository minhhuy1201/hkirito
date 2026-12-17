# Decision log: learning loop

Spec: [docs/specs/learning-loop.md](../specs/learning-loop.md). The newest entry wins, then the spec.

## 2026-12-02 - retro runs automatically on a Stop hook

- **Decided by:** user
- **Decision:** An optional `Stop` hook (`hooks/retro-auto.sh`) runs the extractor on the transcript lines written since its last check. When those lines carry a Signal, it asks the session to dispatch one Sonnet subagent that runs the `retro` skill's Auto mode. Auto mode applies Accepted items directly and leaves them uncommitted. It never commits, pushes, or deletes a Raw note. Manual `/retro` and `/digest` keep the approval step.
- **Reason:** Retro never ran by hand, so no lesson became a rule. A Stop hook is the only event that can make the agent act: SessionEnd output goes to the user only.
- **Changes:** spec Out of Scope "Running retro or digest automatically (on a hook, schedule, or cron)", now allowed for retro; spec Solution "Every change waits for the user's approval" and user story 9, now true for manual runs only; spec Implementation Decisions "`kirito-mode` Finish" reminder line wording; spec Out of Scope "A hook that blocks a stop or injects context into Claude", now allowed for this one hook; spec Solution line "The reminder edge points to the user running `/retro`, not to an automatic run"; spec Rejected "This spec rejects that: the user runs `/retro` and `/digest` by hand", now true for `/digest` and manual `/retro` only.

## 2026-12-17 - Added rules come with proposed cuts

- **Decided by:** user
- **Decision:** When retro items add text to `CLAUDE-huykrito.md`, the run also proposes cuts of at least the same byte count from that file. Each cut is its own item to approve. Auto mode applies no cut and names each proposed one in its summary. The first cuts are the "Enforced rules" table and the repeated `reviewer` model line.
- **Reason:** The rules file loads in every session, and retro only ever added to it.
- **Changes:** spec presentation step for `/retro` and `/digest`, which now also lists cuts; the 2026-12-02 entry's "Auto mode applies Accepted items directly", now except cuts; `docs/specs/sync-upstream-2026-12-07.md` and its plan ticket `docs/plans/sync-upstream-2026-12-07/05-shrink-claude-rules.md`, whose "Enforced rules" table is removed (each rule still names its check inline).
