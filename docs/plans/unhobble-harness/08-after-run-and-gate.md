# 08: After-run and the gate

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** one full measurement on the branch head after tickets 05-07, with the spec's flags and cap. Compare with the ticket 04 baseline. A case that fails, or whose verdict differs, reruns alone with `--runs 3`; failing 2 of 3 is a regression: restore or rewrite the rule in the ticket that cut it, then rerun that case. Gather the cut lists and word counts from 05-07 into one summary ready for the PR body.

**Blocked by:** 05, 06, 07.

**Model:** sonnet - reads and compares eval results, may rework rules.

**Status:** done (8 of 8 pass; see eval-plugin/after-run-2026-12-14.md)

- [ ] Every case that passed at baseline passes now (or passes 2 of 3 on rerun).
- [ ] Hook tests pass; the plain-hyphen and commit checks pass.
- [ ] The summary states that the evals cover a small set of behaviours and are not a full behaviour test.
- [ ] Any decision that changes the spec or plan is appended to the decision log with the author named.
