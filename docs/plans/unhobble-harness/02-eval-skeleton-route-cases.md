# 02: Eval suite skeleton and the three route cases

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** a runnable `claude plugin eval` suite inside the repo, in its own eval plugin folder (a plugin manifest plus links to the repo's skills and agents, so the repo root does not become a plugin). It holds spec cases 1-3: typo fix routes to `small`, broken button on one browser routes to `bug`, "how does review-loop work" routes to `understand` with no Edit or Write call. A short README in the folder says how to run a measurement with the spec's flags.

**Blocked by:** None (can start immediately).

**Model:** sonnet - new eval folder with no existing pattern in the repo.

**Status:** built; route cases pass (see eval-plugin/README.md); rule-removal check and a rerun with --allow-tools pending

- [ ] Route graders match `Route: <name> - ` (with the trailing " - "), never the bare `Route: <name>`, because the route files contain that heading.
- [ ] No grader uses `tool_used: Skill`; a typed slash command loads the skill without a Skill call.
- [ ] Graders are deterministic (`regex`, `tool_used` with min 0 max 0); no `llm` grader in these cases.
- [ ] The README gives the exact command: `--runs 1 --ablation none --no-publish --max-cost-usd 3`, model Sonnet 5.5, and says a new folder needs a one-time trust prompt in an interactive terminal run by the author. The session never passes `--trust-plugin`.
- [ ] The author runs the three cases once (the session cannot pass the trust prompt) and all three pass on the current harness, or a failure is recorded as a pre-existing gap.
- [ ] Each case is shown to fail when its rule is removed from a scratch copy of the router (one run each); a case that still passes is reported, since it marks a rule the cut may drop.
