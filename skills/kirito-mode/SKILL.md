---
name: kirito-mode
description: "Spec-driven router. Use for /kirito-mode <task>: classify the task (feature, small change, UI polish, bug, question, refactor, PR) and run the matching flow of skills, ending in tidy and a commit."
disable-model-invocation: true
argument-hint: "[--inline] <task or request>"
---

# Kirito mode

Route the task, then follow that route's file. Skills do the work; this file only decides which skills run, in what order, and when the work counts as done.

## 1. Classify

Pick one route from the task text and a quick look at the code. Print one line first: `Route: <name> - <reason>`. The user can override it in the next message.

Then state in your own words the user's goal, the problem they are solving, and, if the task ships a change, the smallest change you expect to meet it. Do not wait for confirmation. If the evidence rules out the change the user asked for, show it and stop. Skip the statement after a fully specified one-line edit.

| Route | Pick it when | Flow (details in `routes/`) |
|---|---|---|
| `feature` | New behaviour or a design change that spans modules or needs decisions | [how] -> `grill-with-docs` -> `to-spec` + `flow-map` -> [`architect` + `interrogate`] -> `to-tickets` -> `tdd` per ticket -> `tidy` -> commit |
| `small` | Short, contained change (one known UI tweak, copy, config, one function) | 1-2 files: `tdd` or a run-the-app check -> `tidy` -> commit. Several files or an interface change: `to-tickets` first |
| `ui` | Improve existing app UI (look, hierarchy, consistency, polish) with no new behaviour | [`interface-design` direction] -> [`interface-design-review`] -> `interface-design` build -> `interface-design-deslop` -> `tidy` -> commit |
| `bug` | Something is broken, throwing, failing, or slow | `diagnosing-bugs` (ends in a regression test) -> `tidy` -> commit |
| `understand` | The user wants to know how or why, and nothing should change | `how` / `why` / `explain` / `research` / `flow-map` |
| `refactor` | Restructure with no behaviour change | `codebase-design` [+ `improve-codebase-architecture`] -> `tdd` -> `tidy` -> commit |
| `pr` | The user asks to open or update a PR | [handoff] -> [`blast-radius`] -> checks green -> `review-loop` -> `pr-sketch` -> `gh pr create` |

Signals: files touched, a changed interface, schema, or public API, new behaviour versus wrong behaviour. A task too big and foggy for one session (greenfield project, whole subsystem) is `feature` run in slices: suggest the user run `/wayfinder` first (user-only; do not invoke it), then run each resolved slice through `feature`. If two routes fit equally, or the acceptance criteria are unclear, ask one question before routing. Write no code while the task is unclear.

## 2. Run the route

Read `routes/<route>.md` and follow it.

A bracketed step runs only when its condition holds: `[how]` when the area is unfamiliar, `[architect]` when the tickets cross a module seam, `[interrogate]` when the design is contested, `[blast-radius]` when the diff touches something other code depends on, `[interface-design direction]` when `.interface-design/system.md` is missing or the direction is unclear, `[interface-design-review]` when existing screens change.

`pr <log path>` (a review log path after `pr`) routes straight to `pr` and resumes from that log.

`feature <plan dir>` (a plan directory after `feature`) routes straight to `feature` step 6: read the spec and the tickets in that directory instead of re-exploring, then implement.

Delegate mode is on by default for the `feature` route (step 6), the only route that uses it: each ticket goes to a fresh `implementer`, so the main session's context stays small and the run goes from ticket to ticket without a `/clear`. `--inline` (also accepted before the resume entry: `--inline feature <plan dir>`), or the user asking to implement inline, turns it off. `--delegate` is still accepted and changes nothing. On any other route, say delegate mode does not apply and work inline.

## 3. Rules for every route

- **Verify before claiming done.** Read the output of the project's test, typecheck, and lint commands before you write "done", "fixed", or "passing". If a check cannot run, say which and why.
- **Run it before you ask.** When running something can settle a question about behaviour, timing, layout, or output, use a throwaway `prototype`. Ask the user only about intent and preference.
- **Verify each review finding** against the code before acting on it.
- **Decisions go to the decision log** (the only definition; other skills point here). An approved spec or plan is a dated snapshot: never rewrite its scope or decisions. A spec is approved when its `Status:` line says so; a plan, when the user approves the ticket breakdown. Ticket bookkeeping (`Status:`, `Retried:`, `Escalated:` lines) is not a decision. Append each later decision as one entry to `docs/decisions/<feature>.md`, in this shape:

  ```markdown
  ## <YYYY-MM-DD> - <decision in a few words>

  - **Decided by:** <user, or the name the user gives>
  - **Decision:** <what now holds>
  - **Reason:** <why, or "not recorded">
  - **Changes:** <the requirement, spec, or plan lines this overrides>
  ```

  Never edit or delete an old entry; a later entry overrides it. When the files disagree, the newest entry wins, then the spec, then the source requirement. Hand the decision log path on wherever a spec path goes (implementer brief, review log, ticket breakdown). Read the log before checking work against a requirement: a difference an entry explains is a decision, not a gap. Dropping or narrowing something the requirement or an earlier spec asked for needs the user's say-so and an entry naming them.
- **Carry the goal.** Open each subagent brief, the PR's What & Why, and the final report with the goal statement from step 1, when step 1 made one.
- **Files, not tracker.** Specs go to `docs/specs/<feature>.md`, plans to `docs/plans/<feature>/NN-<slug>.md`, decision logs to `docs/decisions/<feature>.md`. They ship in the PR.
- **Subagents sparingly.** Work inline. Use a subagent only for output that would flood the context (a codebase sweep, a full test log) or for `implementer` in delegate mode. `tidy` never uses one.
- **Model switch points.** The prompt cache is per model and the main session cannot change its own model, so switch only at a cleared phase boundary: write the handoff, STOP, and tell the user to run `/clear`, `/model <x>`, then a resume command. Opus 5.6 runs `grill-with-docs`, `to-spec`, `to-tickets`, and `architect` work; a session that starts on another model asks for the switch before its first line. Sonnet 5.6 runs implementation: the `feature` route stops after the breakdown is approved (`feature <plan dir>`), and the `pr` route stops at the handoff (`pr <log path>`) only when the main session is not already on Sonnet 5.6. Later spec work means a new Opus session. The `reviewer` stays pinned to Opus and is dispatched with no `model` override.
- **Review only at the PR.** Do not run `review-loop` after each change. It belongs to the `pr` route.

## 4. Finish (routes that change code)

In this order; a missing hook is no reason to skip a step:

1. Checks green: tests, typecheck, lint.
2. Code matches the spec and plan as amended by the decision log (`docs/decisions/<feature>.md`), and every decision that changed the spec or plan during the work has an entry there.
3. Stage the change, then run `tidy`. It prints `done`, plus any offers to encode a constraint comment. Relay the offers to the user; they do not block the commit.
4. Check the branch with `git rev-parse --abbrev-ref HEAD`. On `main`, `master`, `develop`, or `dev`, propose a branch name `<type>/<kebab-description>` and switch before committing.
5. Commit with the `caveman-commit` skill (invoke it by that bare name, no `caveman:` prefix) when available, otherwise a Conventional Commits message: `<type>(<scope>): <description>`, lowercase, imperative, at most 72 characters.
6. After the commit, print this line every time, with no condition: "Retro runs by itself from the auto retro hook when it is wired; otherwise run `/retro` if the user corrected you or you searched long this session."

A commit gate may also block step 5 when `tidy` has not run on the staged diff (see `README.md`). The steps above work without it.
