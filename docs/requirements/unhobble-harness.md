# Requirement: unhobble the hkirito harness

Source: "Unhobbling agent harnesses", Lance Martin, claude.dev blog, 2026-12-08.
<https://claude.dev/blog/unhobbling-agent-harnesses/>

This file is a summary in our own words, not a copy of the article. Read the article for its full text and figures.

## Request

The author asked (2026-12-14) to apply part 1 of the article to hkirito. Part 1 is the harness guidance. Part 2 of that conversation (a team-level PR approval policy) is out of scope.

## What the article asks a harness to do

The article argues that structure added to patch an older model's weaknesses often costs tokens and capability on a newer model. It sorts that structure into three groups and gives guidance for each.

1. **Patches for gaps the model no longer has.**
   - Verification rituals ("double-check your work") with no clear completion criteria.
   - Review steps at every intermediate stage instead of one check at the end.
   - Reasoning scaffolds: forced visible reasoning, think tags, think tools.
2. **Telling the model how to solve the problem.**
   - Fixed step-by-step process guidance where the order does not matter.
   - Narrow single-purpose tools where a general tool (shell, SQL) works.
   - Mandatory delegation to fixed sub-agent roles.
3. **Hidden or distorted resource signals.**
   - Token budgets that are too small, or shown but not real.
   - No sense of elapsed time.
   - Boosters (IMPORTANT, MUST, CRITICAL) used as an effort signal.

## Guidance to apply

- Give the goal, the reason, and the completion criteria. Prescribe steps only when order or completeness matters.
- Remove outdated rules. For each rule that stays, say when and why it applies.
- Keep structure that enforces a boundary (safety, approvals) or that tests show is useful.
- Run checks against clear completion criteria. Avoid redundant intermediate review.
- Use the effort control, not boosters or scripted reasoning.
- Measure each change with evals before and after, on score and cost. The article says its guidance "may not apply to every harness".
