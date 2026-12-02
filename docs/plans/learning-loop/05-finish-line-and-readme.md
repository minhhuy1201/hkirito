# 05: Finish reminder line and README

Spec: [docs/specs/learning-loop.md](../../specs/learning-loop.md) (sections "`kirito-mode` Finish" and "Docs"). Terms: [GLOSSARY.md](../../../GLOSSARY.md).

**What to build:** after every commit, the `kirito-mode` Finish prints one line, "Run `/retro` if the user corrected you or you searched long this session.", with no condition. Add it as a new last step in the numbered Finish list of the router skill, matching the existing steps' style. In the README, update the "Skills you type yourself" table: add a `/digest` row and describe the new `/retro` (review one session, route lessons, wait for approval), and state that `/digest` must run within `cleanupPeriodDays` (30 days by default) because older transcripts are deleted.

**Blocked by:** 02 (retro), 03 (digest)

**Model:** haiku - two files, follows the existing Finish step list and README skills table, no logic

**Status:** done

- [ ] The Finish section has the new last step with the exact line above.
- [ ] The README table lists `/digest` and the new `/retro` description.
- [ ] The README states the 30-day window for `/digest`.
