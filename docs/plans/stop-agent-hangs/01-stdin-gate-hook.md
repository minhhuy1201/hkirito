# 01: Block a `cat` that has no input

**What to build:** agents sometimes add a stray `cat > /dev/null` to a Bash command. The Bash tool's stdin stays open, so `cat` waits forever and nothing after it runs. In the week of 2026-12-21 this hung 15 subagent commands. An optional `PreToolUse` hook refuses such a command before it starts and tells the agent to remove the `cat`.

**Blocked by:** None (can start immediately)

**Model:** sonnet - adds parsing logic, so not `haiku`

**Status:** done

- [x] A top-level `cat` with no file, no input redirect, and no pipe into it is blocked with exit 2 and a message that names the fix
- [x] `cat file`, `... | cat`, `cat < file`, a heredoc, a here-string, `$(cat)`, and `cat` inside a function, loop, or group pass
- [x] A malformed payload or an unparsable command passes with exit 0
- [x] A replay over past transcripts blocks the known hangs, and every other blocked command is read and explained
- [x] The README describes the setup, and a settings snippet ships with the hook

