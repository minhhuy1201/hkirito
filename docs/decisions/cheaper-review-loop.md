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

## 2026-12-22 - The reviewer moves from Opus 5.5 to Opus 5.6

- **Decided by:** user
- **Decision:** `agents/reviewer.md` pins `claude-opus-5-6`, still at medium effort. Specs and plans stay on Opus 5.5, implementation stays on Sonnet 5.5.
- **Reason:** both models reviewed the pre-fix commit of 3 merged PRs, one run each, by reading only. Opus 5.6 found 7 of 8 defects that a later commit in the same PR fixed; Opus 5.5 found 4. Opus 5.6 cost 22% more in total. The sample is small, and the time difference is inconclusive.
- **Changes:** spec user story 9 ("Opus 5.5 stays for specs, plans, and the reviewer"): the reviewer now runs on Opus 5.6. `usage.mjs` prices Opus 5.6 cache reads at 0.05x, the multiplier on https://platform.claude.com/docs/en/about-claude/pricing.

## 2026-12-22 - Every Opus 5.5 and Sonnet 5.5 role moves to 5.6

- **Decided by:** user
- **Decision:** specs, plans, and the `reviewer` run on Opus 5.6. Implementation, the `implementer`, the `pr` route, delegated sweeps, and the eval cases run on Sonnet 5.6. Efforts stay the same. `haiku` tickets stay on Haiku 5.5, the current Haiku. This replaces the "stay on 5.5" part of the entry above.
- **Reason:** the user asked for it: "chỉnh hết từ 5.5 lên 5.6". Only the reviewer was compared side by side; the other roles were not measured.
- **Changes:** spec user stories 9 and 10 and the Implementation Decisions "Main session model" paragraph: read "Opus 5.5" as Opus 5.6 and "Sonnet 5.5" as Sonnet 5.6. The same holds for the 2026-12-02 entry. In `docs/specs/unhobble-harness.md`, "Measurement protocol", a measurement runs on Sonnet 5.6. Eval results dated 2026-12-14 ran on Sonnet 5.5, so they are no baseline for a Sonnet 5.6 run.

## 2026-12-22 - Cap self-checking for Opus 5.6

- **Decided by:** user
- **Decision:** `CLAUDE-huykrito.md` caps test runs: the tests covering the change once, the full suite once at the end, and no re-run of a green result until the code changes. It also tells the session to check other agents' claims against the code. `agents/reviewer.md` runs only the tests that prove or disprove a finding. The reviewer's model, effort, and 4-round cap stay the same.
- **Reason:** https://claude.dev/blog/getting-the-most-out-of-opus-5-6/ says "Opus 5.6 does more checks than Opus 5.5 and waits for them to finish, so some tasks take longer", and suggests a cap in `CLAUDE.md`. The effect on this harness is not measured.
- **Changes:** no spec line. Checks that a skill step names still run, including the `review-loop` pre-review checks before every snapshot.

## 2026-12-22 - Each check runs once per feature, not once per agent

- **Decided by:** user
- **Decision:** an `implementer` runs lint, typecheck, and the tests covering its ticket, never the full suite or a production build. The main session accepts the green output a hand-back quotes and re-runs a ticket's tests only when it changed the code, the output is missing, or the change is risky. It runs the full suite once after the last ticket, and the pre-review checks once per review snapshot, reusing a green result when nothing the command covers has changed. Tickets no longer list the full suite, lint, or the build as criteria. A command moved to the background after 3 minutes is waited for, not stopped and restarted.
- **Reason:** a trace of sessions from 2026-12-21 and 2026-12-22 showed the same full suite running up to 4 times within 9 minutes, with only formatting or comment edits before two of those runs. The self-check cap was loaded in that session, but the `feature` route, the ticket criteria, and the cap's own exemption asked for the re-runs. The 3-minute move is documented at https://code.claude.com/docs/en/tools-reference ("a background subagent's command can move after 3 minutes, before its timeout").
- **Changes:** the "Cap self-checking for Opus 5.6" entry above: its line "Checks that a skill step names still run" now covers only the pre-review checks and a performance baseline. Spec "Deterministic gate": the checks still have to be green before every snapshot, but an unchanged green result is reused. An error one ticket causes elsewhere can surface only after the last ticket; the user accepted that.

## 2026-12-22 - Small fixes after a review skip the extra round and the full suite

- **Decided by:** user
- **Decision:** after the gate passes, one batch of commits that only fix `nit` findings or edit docs gets a nit restamp: the main session reads the diff, runs the covering checks, and updates the marker and the `## Self-review` block without a reviewer round. An interface change, a risky change (migration, auth, data deletion), or an edit to a skill, agent, or rule file that fixes no logged `nit` still gets a round. After a round with no `must-fix`, a fix that changes no interface and is not risky runs lint, typecheck, and the covering tests; CI runs the full suite. A project whose CI runs no tests on a PR still runs it locally.
- **Reason:** in a traced PR, rounds 2 and 3 only covered small fixes and a docs change, yet each started a fresh Opus reviewer. The agent had also skipped the full suite after its nit fixes, against the rule as written. The cost: nobody independent reads those fixes, and an error elsewhere can surface only in CI.
- **Changes:** spec user story 10 (a post-gate nit commit re-reviewed on its own diff), "Post-gate commits" ("A commit after the gate invalidates the marker") and "Deterministic gate" (tests before every snapshot); the entry above, for its "pre-review checks once per review snapshot".
