# Spec: sync archify v3.3.5, port light `/no-prose`, encode commit rules as hooks

Status: approved

## Problem Statement

hkirito vendors archify at v3.3.2 (`d6b0f71f2`). Upstream is at v3.3.5 (`fb0725dfe`). The new version brings the following:

- a layout rework for all ten diagram types (#1588);
- verified one-turn repair edits in diagnostics;
- a faster Architecture renderer;
- a fix for a macOS Chrome disk leak in `visual-check` (#1625);
- a Thai locale;
- `validate --with-layout`.

v3.3.4 also changed the Explainer default from `proactive` to `offer` (suggest a page once per conversation). hkirito's rule is on-demand only.

pstack `aa9d1dfe` added `/no-prose`. It audits agent-facing prose, turns enforceable rules into checks, and prunes the rest. Its pruning step needs a multi-model `arena` skill that hkirito does not have.

`CLAUDE-huykrito.md` states four rules in prose that a machine can check:

- no commit on a protected branch;
- branch names `<type>/<kebab>`;
- the Conventional Commits subject format, at most 72 chars;
- a plain hyphen instead of an em dash.

Today only the tidy marker is enforced at commit time (`githooks/pre-commit`, `hooks/commit-gate.sh`).

## Solution

One PR that does the following:

1. Re-vendors archify at v3.3.5 without `modules/` and `pr/`, and re-applies hkirito's local patches.
2. Keeps the Explainer on-demand and the footer opt-in.
3. Adds a light `/no-prose` skill: classify, enforce, prune. It drops the multi-model ablation.
4. Adds commit-rule checks to the git hooks and the Claude commit gate, with tests.
5. Shrinks the four rules in `CLAUDE-huykrito.md` to one line each, plus a table that pairs each rule with its check.

## User Stories

1. As the author, I want the vendored archify on v3.3.5, so that diagrams get the new layout, repair hints, and the Chrome leak fix.
2. As the author, I want the vendored archify still to have no code-analysis or PR module, so that it starts no server and calls no GitHub API.
3. As the author, I want the update check, update notice, and remote brand capture to stay off, so that archify makes no network calls of its own.
4. As the author, I want Explainer pages only when I ask, with no offers, so that replies stay text unless I request a page.
5. As the author, I want no Star or Feedback footer by default, so that my pages carry no upstream branding.
6. As the author, I want a `/no-prose` command that sorts each rule in an agent file into "restates code", "enforceable", or "judgment", so that I see what can become a check.
7. As the author, I want `/no-prose` to convert enforceable rules with `correct`'s level order and prove each check fails on a real violation, so that no rule is deleted without enforcement.
8. As the author, I want `/no-prose` to report bytes before and after, so that I see what the always-on files cost.
9. As the author, I want a commit by Claude on `main`, `master`, `develop`, or `dev` blocked, so that the protected-branch gate holds even when the agent forgets.
10. As the author, I want a commit by Claude on a branch not named `<type>/<kebab>` blocked, so that branch names stay consistent.
11. As the author, I want a commit message by Claude with a bad subject (type, scope, case, length, trailing period) blocked, so that history stays parseable.
12. As the author, I want an em dash in lines Claude adds blocked, except in vendored trees, so that the plain-hyphen rule holds without breaking upstream syncs.
13. As the author, I want commits made by people to pass every new check, so that the hooks only constrain the agent.
14. As the author, I want each enforced rule in `CLAUDE-huykrito.md` to shrink to one line with its check named, so that the always-on file is shorter and still tells me what holds.
15. As the author, I want `THIRD_PARTY.md` to name the new upstream commits, so that the next sync starts from the right base.

## Implementation Decisions

- **archify re-vendor.** Copy upstream `fb0725dfe` `archify/`. Remove `modules/`, `pr/`, `references/pr-review.md`, `references/update-awareness.md`, and rendered example HTML. Then re-apply the local patch set, which is the diff between upstream `d6b0f71f2` and the current `skills/archify`. Upstream split `bin/archify.mjs` into `bin/cli/*.mjs`, so remove the `start`, `code-analysis`, and `pr` commands, the finalize Diagnosis offer, and `brands capture` from the new files. `story/` stays.
- **archify defaults.** The Explainer modes block in `SKILL.md` and `references/explainer-authoring.md` describes on-demand only: no `offer` sentence and no automatic modes. Any code default is on-demand. The footer is shown only when `meta.feedback_links` is `true`. The update-notice code stays inert.
- **`/no-prose`** is ported, not copied. It keeps steps 1, 2, and 4. Step 3 becomes one paragraph about a same-model with/without check graded by tests. It is user-invoked only (`disable-model-invocation: true`). Step 2 defers to `skills/correct`'s level order instead of restating it.
- **Commit rules** live where they can be checked reliably:
  - `githooks/pre-commit`: protected branch, branch name, em dash in added lines, tidy marker.
  - `githooks/commit-msg` (new): subject format and em dash in the message.
  - `hooks/commit-gate.sh`: protected branch and branch name only, because a PreToolUse hook sees the Bash command, not the final message.
  - All new checks run only when `CLAUDECODE=1`, like the existing tidy check.
  - Merge, revert, and `fixup!`/`squash!` subjects pass the message check.
  - The em-dash check skips files with the git attribute `kirito-vendored`. A new `.gitattributes` sets it on `skills/archify/**` and `skills/design-taste-frontend/**`.
  - Every error message names the fix.
- **`CLAUDE-huykrito.md`.** Hooks are optional, so no rule is deleted. Each of the four rules keeps one line, and the reasons move into a short "Enforced rules" table naming the check. Protected branches stays a gate.
- **Local apply** is handed to the user as commands, because it changes files outside the repo: copy `skills/no-prose`, copy the git hooks per repo, and edit `~/.claude/CLAUDE.md` by hand.

## Testing Decisions

A test checks what the author sees: a commit is blocked or passes, and archify renders offline.

- **Commit hooks.** `hooks/tests/commit-rules.test.sh` builds a temp git repo and installs both git hooks. With `CLAUDECODE=1` it checks the cases below. With `CLAUDECODE` unset, every case passes.
  - A commit on `main` is blocked.
  - A bad branch name is blocked; `docs/x-y` passes.
  - An em dash added to an owned file is blocked; one in a `kirito-vendored` file passes.
  - A wrong type, a bad scope, an uppercase first letter, more than 72 chars, a trailing period, or an em dash in the message are each blocked; a good subject passes. Merge and fixup subjects pass.
  - PreToolUse payloads piped into `commit-gate.sh` show that `main` and bad branch names give exit 2, and a good branch with a tidy marker gives exit 0.
- **archify.**
  - Render one example of each type with the vendored CLI and run `check` on each; all pass.
  - `doctor` passes.
  - `export-svg` runs on one diagram when a local Chrome exists, otherwise it is noted as skipped.
  - Static checks: no import of `modules/` or `pr/`, `updatesDisabled()` is true, brand capture is unavailable, the Explainer default is on-demand.
- **Repo structure.** Every `SKILL.md` `name` equals its folder name. Changed provenance comments match `THIRD_PARTY.md`. All `hooks/tests/*.test.sh` pass.
