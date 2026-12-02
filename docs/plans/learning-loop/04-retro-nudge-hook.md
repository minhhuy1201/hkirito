# 04: Optional Stop hook retro-nudge

Spec: [docs/specs/learning-loop.md](../../specs/learning-loop.md) (section "Optional Stop hook"; Testing "Seam 1" and "Seam 3"). Terms: [GLOSSARY.md](../../../GLOSSARY.md).

**What to build:** first, settle the open risk. Wire a throwaway Stop hook that always prints a `systemMessage` in a real Claude Code session and check whether the user sees it. If it does not show, mark this ticket `Status: dropped (systemMessage not shown on Stop)`, remove the hook from the spec's Solution, Flows, and Implementation Decisions, and stop.

If it shows, build the hook following the existing `subagent-rules` hook pattern (shell script plus `python3`, a settings snippet with `/ABSOLUTE/PATH/TO/hkirito`, and a shell test under the hooks tests folder). The hook counts its own Stop calls per `session_id` in a small state file and never reads the transcript. At 15 stops it prints `systemMessage` "Long session - consider /retro" once for that session. It never returns `decision: block`, never sets `additionalContext`, always exits 0, and prints nothing on a malformed payload. Add a `<details>` section to the README beside the other optional hooks, with setup steps and the test command.

**Blocked by:** None (can start immediately)

**Model:** sonnet - touches four files (script, snippet, test, README)

**Status:** dropped (systemMessage not shown on Stop)

**Probe result (2026-12-02):** a throwaway Stop hook printing `{"systemMessage": "PROBE: ..."}` was wired in `~/.claude/settings.json` and run in a fresh real session. The user saw no message. The spec's Solution, Flows, user stories, Implementation Decisions, Testing Decisions, and Docs no longer mention the hook. Nothing else ships from this ticket.

- [ ] The probe result (shown or not) is written in this ticket.
- [ ] If not shown: ticket marked dropped and the spec updated; nothing else ships.
- [ ] If shown: the shell test passes: no output below 15 stops, exactly one `systemMessage` at 15, nothing after it for the same session, separate counts per session, never `block` or `additionalContext`, exit 0 and no output on a malformed payload.
- [ ] If shown: the README section and settings snippet match the `subagent-rules` hook's format.
