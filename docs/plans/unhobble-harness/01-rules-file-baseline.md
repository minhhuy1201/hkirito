# 01: Copy the live rules file into the repo as the baseline

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** the repo copy of the always-on rules file matches the author's live global rules file (the CLAUDE.md in the author's home Claude config) exactly, in one commit with no other change. Every later cut then diffs against what actually runs.

**Blocked by:** None (can start immediately).

**Model:** haiku - one file, no logic; follows the README's stated pattern that the repo file is "a copy of those rules".

**Status:** done

- [x] Before copying, the live file is checked for personal data (email, names other than the author's handle) and real business figures; anything found is reported to the author and not committed.
- [x] The repo copy is byte-identical to the live file.
- [x] The commit contains only this file (plus this spec, requirement, and plan folder if not yet committed).
- [x] Plain-hyphen pre-commit check passes; if the live file holds em dashes, report them instead of silently editing.
