# Decision log: cheaper review loop

Spec: [docs/specs/cheaper-review-loop.md](../specs/cheaper-review-loop.md). The newest entry wins, then the spec.

## 2026-12-02 - The pr route stays in one session when the main session is on Sonnet 5.5

- **Decided by:** user
- **Decision:** `pr` route step 0 always writes the handoff into the review log. It stops with the `/clear`, `/model`, `/kirito-mode pr <log path>` message only when the main session is not on Sonnet 5.5. On Sonnet 5.5 the route goes on to step 1 in the same session.
- **Reason:** the stop exists to switch models at a cleared boundary, because the prompt cache is per model. On Sonnet 5.5 no switch is due, so the stop only costs a round trip. The user said so in a session: "làm ở đây luôn, không cần clear".
- **Changes:** spec Solution item 1 ("asks the user to `/clear` and resume"), the Implementation Decisions "Handoff step" paragraph ("stops with one message"), and the Implementation Decisions "Main session model" paragraph's closing clause ("the `pr` handoff message does the same with `pr <log path>`"), spec user story 4 ("one clear message telling me to `/clear`"), and plan ticket 05-fresh-context-handoff "What to build" ("write the handoff and stop with one message"): each now holds only when the main session is on another model.
