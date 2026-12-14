# 09: Apply the cut rules file to the live config

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** show the author the diff between the live global rules file and the cut repo copy. Write the live file only after the author approves that diff in their own words. If the live file changed since ticket 01, show that too and let the author choose.

**Blocked by:** 08.

**Model:** haiku - one file, no logic; follows the pattern of the 2026-11-27 sync's local-apply ticket.

**Status:** done (author approved the diff; live file written and verified identical with cmp)

- [ ] The diff is shown before any write.
- [ ] The live file is written only on the author's approval; otherwise it stays unchanged and that is reported.
- [ ] After writing, the live file is byte-identical to the repo copy.
