# 01: Extractor script for Signals

Spec: [docs/specs/learning-loop.md](../../specs/learning-loop.md) (section "Extractor script", Testing "Seam 1b"). Terms: [GLOSSARY.md](../../../GLOSSARY.md).

**What to build:** a zero-dependency Node script, shipped inside the `retro` skill, that turns raw Claude Code transcripts into a small per-session report without any model call. Given one transcript path, or a local date plus the projects root, it prints for each main-session transcript: project, session id, count of user-typed messages, interrupt count, tool error count, correction-keyword count, whether the session has a **Signal**, and an excerpt. The excerpt holds each user-typed message (not tool results, not injected skill or system text) plus a short tail of the agent text just before it, each with its transcript line number. With a date, only messages whose timestamp falls on that local day count; file mtime is only a pre-filter, and subagent transcripts are skipped. A non-empty transcript with no recognised entries stops the run with the error "transcript format changed". Follow the style of the token usage script in the `review-loop` skill, which already reads transcripts.

Signal rule: at least one user interrupt, or at least one user message matching a correction keyword (English and Vietnamese, for example "wrong", "don't", "stop", "sai", "không phải", "đừng", "sửa lại"), or tool errors at or above a small threshold. Keep the keyword list and threshold as named constants at the top of the script.

**Blocked by:** None (can start immediately)

**Model:** sonnet - new logic (Signal rule, day filter, fail-loud check)

**Status:** done

- [ ] Single-path mode and date mode both print a per-session report with the fields above.
- [ ] A Node test (beside the token usage script's test pattern) runs the script on small synthetic fixtures and passes: correction keyword, interrupt, and tool-error-threshold sessions have a Signal; a plain session has none.
- [ ] Tool results and injected skill text never appear in the excerpt (fixture-tested).
- [ ] Messages outside the requested day are dropped, including one session that spans midnight (fixture-tested).
- [ ] A non-empty file with no recognised entries fails with "transcript format changed" and a non-zero exit (fixture-tested).
- [ ] Fixtures are synthetic; nothing is copied from a real session.
- [ ] Running it on the last day of real transcripts finishes, and its output is far smaller than the input (check sizes only; do not paste content).
