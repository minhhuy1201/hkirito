# Decision log: learning loop

Spec: [docs/specs/learning-loop.md](../specs/learning-loop.md). The newest entry wins, then the spec.

## 2026-12-02 - retro runs automatically on a Stop hook

- **Decided by:** user
- **Decision:** An optional `Stop` hook (`hooks/retro-auto.sh`) runs the extractor on the transcript lines written since its last check. When those lines carry a Signal, it asks the session to dispatch one Sonnet subagent that runs the `retro` skill's Auto mode. Auto mode applies Accepted items directly and leaves them uncommitted. It never commits, pushes, or deletes a Raw note. Manual `/retro` and `/digest` keep the approval step.
- **Reason:** Retro never ran by hand, so no lesson became a rule. A Stop hook is the only event that can make the agent act: SessionEnd output goes to the user only.
- **Changes:** spec Out of Scope "Running retro or digest automatically (on a hook, schedule, or cron)", now allowed for retro; spec Solution "Every change waits for the user's approval" and user story 9, now true for manual runs only; spec Implementation Decisions "`kirito-mode` Finish" reminder line wording.
