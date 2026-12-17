# Decision log: cheaper review loop

Spec: [docs/specs/cheaper-review-loop.md](../specs/cheaper-review-loop.md). The newest entry wins, then the spec.

## 2026-12-02 - The pr route stays in one session when the main session is on Sonnet 5.5

- **Decided by:** user
- **Decision:** `pr` route step 0 always writes the handoff into the review log. It stops with the `/clear`, `/model`, `/kirito-mode pr <log path>` message only when the main session is not on Sonnet 5.5. On Sonnet 5.5 the route goes on to step 1 in the same session.
- **Reason:** the stop exists to switch models at a cleared boundary, because the prompt cache is per model. On Sonnet 5.5 no switch is due, so the stop only costs a round trip. The user said so in a session: "làm ở đây luôn, không cần clear".
- **Changes:** spec Solution item 1 ("asks the user to `/clear` and resume"), the Implementation Decisions "Handoff step" paragraph ("stops with one message"), and the Implementation Decisions "Main session model" paragraph's closing clause ("the `pr` handoff message does the same with `pr <log path>`"), spec user story 4 ("one clear message telling me to `/clear`"), and plan ticket 05-fresh-context-handoff "What to build" ("write the handoff and stop with one message"): each now holds only when the main session is on another model.

## 2026-12-17 - The review loop cap rises from 3 rounds to 4

- **Decided by:** user
- **Decision:** `review-loop` runs at most 4 rounds, gate included. It stops and reports when round 4 ends without a pass. A commit after a gate that passed in round 4 asks the user before a 5th round.
- **Reason:** a sweep of sessions since 2026-11-15 showed many loops reaching round 3 still open, so the user chose one more round before the hand-over. The user said so in a session: "ok tăng số vòng lên 4".
- **Changes:** spec user stories 7 and 12, the Implementation Decisions "Round model", "Post-gate commits", and "Stop rule" paragraphs, plan ticket 03-three-rounds-incremental-gate, plan ticket 09-docs "What to build" and acceptance lines (each "3-round cap"), and the `docs/plans/unhobble-harness/cut-list.md` "Kept on purpose" paragraph ("the 3-round cap"): each "3 rounds" / "round 3" now reads 4, and "a fourth round" reads a fifth.
