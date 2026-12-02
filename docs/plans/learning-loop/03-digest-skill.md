# 03: The /digest skill

Spec: [docs/specs/learning-loop.md](../../specs/learning-loop.md) (section "`digest` skill"; Testing "Seam 2"). Terms: [GLOSSARY.md](../../../GLOSSARY.md).

**What to build:** a new user-only skill `digest` (`disable-model-invocation: true`). `/digest [YYYY-MM-DD]` (default today, local time) first checks the date against `cleanupPeriodDays` from `~/.claude/settings.json` (default 30) and stops with a warning when the date is older. It runs the extractor script (ticket 01) over that day's sessions in every project, skipping subagent transcripts, its own session, and every session with no **Signal**. One Haiku subagent reads all remaining excerpts; only when they exceed its budget does the work split by session into more Haiku subagents in parallel. Each returns per session: goal, corrections, long searches, candidate **Lessons**, citing the session id, with real figures replaced by qualitative words and no secrets or personal data. The skill writes `~/.claude/digests/YYYY-MM-DD.md` (replacing an earlier file for that day), including one line per skipped session (project, session id, "no Signal"). It then counts **Repeats** across that day, the last 7 digests, each project's auto memory, and the Backlog file, and proposes **Promotions** using the shared routing rules file from the `retro` skill, with the same Accepted, Rejected, and Backlog contract and the same approval, Backlog, memory-deletion, installed-copy, and closing-line steps as `/retro`. Point to those steps in the `retro` skill instead of copying them.

Write the skill with the `writing-for-agents` skill.

**Blocked by:** 01 (extractor script), 02 (routing rules file and Backlog file)

**Model:** sonnet - new skill with subagent split rule and retention-window check

**Status:** built, manual dry run pending (last 2 criteria need a user-run `/digest`)

- [ ] Every behaviour in the spec's "`digest` skill" section appears in the skill.
- [ ] The skill reads the routing rules file from the `retro` skill and restates none of it.
- [ ] A date older than `cleanupPeriodDays` stops the run with a warning before any extraction.
- [ ] Manual dry run on a real recent day: the digest file appears, covers every project with Signal sessions that day, lists skipped sessions, and contains no real business figures.
- [ ] In the same dry run, rejecting every proposal adds the lines to the Backlog file.
