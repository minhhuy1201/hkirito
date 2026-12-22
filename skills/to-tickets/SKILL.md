---
name: to-tickets
description: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, written as one file per ticket under docs/plans/<feature>/.
---
<!-- vendored from mattpocock/skills@49dd158 (MIT), adapted, see THIRD_PARTY.md -->

# To Tickets

Break a plan, spec, or conversation into a set of **tickets**: tracer-bullet vertical slices, each declaring the tickets that **block** it.

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path or ticket path) as an argument, fetch it and read its full body. Also read the feature's decision log (`docs/decisions/<feature>.md`) when it exists: its entries override the spec lines they change.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges**: the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket; green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **Model**: `haiku`, `sonnet`, or `opus`, with its one-line reason (see "Choose the model" below)
- **What it delivers**: the end-to-end behaviour this ticket makes work

Ask the user:

- Is each ticket's Model right? The user can change any of them here.
- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct: does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 5. Write the tickets

Write the approved tickets as one file per ticket under `docs/plans/<feature-slug>/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Create the directory if missing. Each file's "Blocked by" lists the numbers/titles it depends on. One ticket per file, never a single combined file. If a spec exists, link it at the top of each ticket.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

### Choose the model

Every ticket gets a `**Model:**` line placed after `Blocked by`, naming the model that implements it in delegate mode. Check in this order; the first match wins.

A ticket is `opus` when either holds, because a clear spec does not make these changes easy:

- it migrates a schema, stored data, or a wire format that existing data or other callers depend on;
- one of its acceptance criteria is a measured performance target.

A ticket is `haiku` only when all three hold:

- it touches at most 2 files;
- it follows a pattern that already exists in the repo, and the ticket NAMES that pattern;
- it adds no business logic, branching rule, or interface change.

Anything else is `sonnet`. The reason is one line saying which condition decided it. Opus costs twice Sonnet per token, so an `opus` reason names the migration or the performance target. The user's edit at step 4 overrides your choice.

<ticket-template>

# <NN>: <Ticket title>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None (can start immediately)".

**Model:** haiku|sonnet|opus - <one-line reason>

**Status:** todo

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

</ticket-template>

Acceptance criteria name behaviour and the tests that prove it. Leave out "the full suite passes", "lint passes", and "the build passes": whoever implements the ticket already runs lint, typecheck, and the covering tests, and the main session runs the full suite and any build once after the last ticket. When the feature needs a production build check, say so in the last ticket's "What to build".

Avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
