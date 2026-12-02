---
name: to-spec
description: "Turn the current conversation into a spec file in docs/specs/: no interview, just synthesis of what you've already discussed."
---
<!-- vendored from mattpocock/skills@49dd158 (MIT), adapted, see THIRD_PARTY.md -->

This skill takes the current conversation context and codebase understanding and produces a spec. Do NOT interview the user; just synthesize what you already know.

## Process

1. Explore the repo to understand the current state of the codebase, if you haven't already. Use the project's domain glossary vocabulary throughout the spec, and respect any ADRs in the area you're touching.

2. Sketch out the seams at which you're going to test the feature. Existing seams should be preferred to new ones. Use the highest seam possible. If new seams are needed, propose them at the highest point you can. The fewer seams across the codebase, the better - the ideal number is one.

Check with the user that these seams match their expectations.

3. Read the source. When the work starts from a requirement document outside the repo, copy it to `docs/requirements/<feature-slug>.md` and cite it, so a later reader can check the spec against it. Replace real business figures and personal data in the copy with qualitative wording or synthetic values, per the business figures rule, and ask the user when unsure. Read any earlier spec and decision log for the same requirement: the new spec must not drop or narrow what they settled without the user's say-so.

4. Write the spec using the template below to `docs/specs/<feature-slug>.md`, with a `Status: draft` line under the title and, below it, `Decisions after approval: docs/decisions/<feature-slug>.md`. Create `docs/specs/` if missing. Tell the user the path; the user flips the status to `approved`. Once approved, the spec is a dated snapshot: later decisions are appended to the decision log, not written back into the spec (entry shape: the `kirito-mode` skill, section 3).

<spec-template>

## Problem Statement

The problem that the user is facing, from the user's perspective.

## Solution

The solution to the problem, from the user's perspective.

## User Stories

A LONG, numbered list of user stories. Each user story should be in the format of:

1. As an <actor>, I want a <feature>, so that <benefit>

<user-story-example>
1. As a mobile bank customer, I want to see balance on my accounts, so that I can make better informed decisions about my spending
</user-story-example>

This list of user stories should be extremely extensive and cover all aspects of the feature.

## Implementation Decisions

A list of implementation decisions that were made. This can include:

- The modules that will be built/modified
- The interfaces of those modules that will be modified
- Technical clarifications from the developer
- Architectural decisions
- Schema changes
- API contracts
- Specific interactions

Do NOT include specific file paths or code snippets. They may end up being outdated very quickly.

Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it within the relevant decision and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.

## Testing Decisions

A list of testing decisions that were made. Include:

- A description of what makes a good test (only test external behavior, not implementation details)
- Which modules will be tested
- Prior art for the tests (i.e. similar types of tests in the codebase)

## Out of Scope

A description of the things that are out of scope for this spec. For each item the source requirement or an earlier spec asked for, say who decided to leave it out and why.

## Further Notes

Any further notes about the feature.

</spec-template>
