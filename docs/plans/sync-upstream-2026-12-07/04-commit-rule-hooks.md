Spec: [sync-upstream-2026-12-07](../../specs/sync-upstream-2026-12-07.md)

# 04: Commit-rule hooks

**What to build:** Claude's commits are blocked on a protected branch, on a badly named branch, with a malformed subject, or with an added em dash outside vendored trees. People's commits pass.

Extend `githooks/pre-commit` and `hooks/commit-gate.sh`, and add `githooks/commit-msg`. Follow the existing `CLAUDECODE=1` guard and the test style of `hooks/tests/subagent-rules.test.sh`.

Regexes:
- Branch: `^(feat|fix|refactor|chore|docs|test|perf|build|ci)/[a-z0-9]+(-[a-z0-9]+)*$`
- Subject: `^(feat|fix|refactor|chore|docs|test|perf|build|ci|style|revert)(\((api|ui|auth|db|config|deps|core|infra)\))?!?: [a-z0-9]`, at most 72 chars, no trailing period. Subjects starting `Merge `, `Revert "`, `fixup!`, or `squash!` pass.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** None (can start immediately)

**Model:** sonnet - new hook logic with branching

**Status:** done

- [ ] `githooks/pre-commit` (only when `CLAUDECODE=1`) blocks `main|master|develop|dev`, blocks a bad branch name, and blocks an em dash in added staged lines of files without the `kirito-vendored` attribute. The tidy check stays. Each error names the fix
- [ ] `githooks/commit-msg` (only when `CLAUDECODE=1`) blocks a bad subject and an em dash anywhere in the message, and ignores comment lines
- [ ] `hooks/commit-gate.sh` blocks protected branches and bad branch names (exit 2) before the tidy check
- [ ] `.gitattributes` sets `kirito-vendored` on `skills/archify/**` and `skills/design-taste-frontend/**`
- [ ] `hooks/tests/commit-rules.test.sh` covers every case in the spec's Testing Decisions and passes, and the other `hooks/tests/*.test.sh` still pass
- [ ] The README "Git hook" row names `commit-msg` and the attribute
