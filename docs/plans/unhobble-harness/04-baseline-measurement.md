# 04: Baseline measurement

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** one full measurement (all 8 cases, once each) on the commit before any cut, from its own working tree, with the spec's flags and the $3 list-price cap. The author checks `/usage` before and after. The result is the reference that ticket 08 compares against.

**Blocked by:** 03.

**Model:** sonnet - coordinates author steps (trust prompt, /usage) and records results.

**Status:** done (8 of 8 pass; /usage difference still for the author to record, see eval-plugin/baseline-2026-12-14.md)

- [ ] (/usage difference not recorded: the session cannot read it; the author fills it in) Per-case verdict, total list-price estimate, and the author's /usage difference are recorded in the eval folder as a dated baseline result (no business figures; plan-usage percentages are fine).
- [x] Baseline failures are listed as pre-existing gaps; they do not enter the later "still passes" check.
- [x] If the run stops at the cap (partial), stop and report to the author before any cut.
