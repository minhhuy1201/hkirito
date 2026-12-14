# 06: Cut the reviewer and implementer agents and review-loop

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** the reviewer agent, the implementer agent, and the review-loop skill, cut by the article's guidance as the spec's "How to cut" section sets out. Keep the order of steps and every safety gate. Inside each step, replace how-to text with the goal, the reason, and the completion criteria; keep a detailed procedure only where order or completeness matters or other skills point to it as the single definition. Keep a rule born from a real failure (decision log or retro lesson) unless an eval case shows it is not needed. Audit with the repo's `no-prose` skill, and with the `claude-api` skill's `prompt-audit`/`harness-audit` if they exist (check; say if not).

**Blocked by:** 04.

**Model:** sonnet - needs judgment on which rules stay.

**Status:** done (cut list: docs/plans/unhobble-harness/cut-list.md)

- [ ] A cut list: each removed or rewritten rule, with its article category and why it can go (or the eval case that shows it).
- [ ] Word counts before and after for each file changed.
- [ ] No `[guardrail]` or `(gate)` loses force; wording changes only.
- [ ] Nothing outside these files changes.
- [ ] Hook tests pass. No eval run here: ticket 08 measures once for 05-07. The cases most tied to these files are case 5.
