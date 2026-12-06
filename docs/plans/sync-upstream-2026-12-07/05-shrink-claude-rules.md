Spec: [sync-upstream-2026-12-07](../../specs/sync-upstream-2026-12-07.md)

# 05: Shrink the four enforced rules in CLAUDE-huykrito.md

**What to build:** run `/no-prose` steps 1, 2, and 4 on the four rules ticket 04 enforces: plain hyphen (`CLAUDE-huykrito.md:14`), Protected branches (`:69`), Branch names (`:70`), and Commit subjects (`:71`). Each rule keeps one line, because the hooks are optional. A new short "Enforced rules" table pairs each rule with its check, as `skills/correct` asks. Protected branches stays a gate.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 03, 04

**Model:** sonnet - prose edit with a byte count

**Status:** done

- [ ] Each of the four rules is one line and names its check. The reasons move into the table or are cut where the check's error message carries them
- [ ] "Enforced rules" table: rule, check file, and when it runs (`CLAUDECODE=1` git hook or Claude PreToolUse hook)
- [ ] Bytes before and after are recorded for the PR body
- [ ] No other rule changes
