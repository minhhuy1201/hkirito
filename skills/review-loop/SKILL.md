---
name: review-loop
description: Implement-review loop for work written in this session - a fresh `reviewer` subagent each round, ending in the `pr-review` gate (project or global) before push. Use when reviewing your own changes before pushing.
---

# Review loop

The main session implements inline; every review round dispatches a **fresh** `reviewer` subagent (new `Agent` call, never a `model` override - that is for implementers only). Continuity between rounds lives in the **review log**, never in the reviewer's memory.

## Review log

A Markdown file per branch under the git directory, never in the scratchpad: `$(git rev-parse --git-path kirito-review/<branch with / replaced by ->.md)`, created with `mkdir -p` on its parent. That path is per worktree and untracked, and it survives `/clear` and compaction. Give the user its absolute path. It is the single source of truth for loop state. It holds:

- `## Handoff` - what a fresh session needs to resume without re-exploring (see "Handoff" below).
- `## Spec` - task spec and acceptance criteria, written once before round 1 and left byte-identical afterwards.
- `## Snapshots` - one line per round: `R<n>: <tree-sha>`.
- `## Findings` - one line per finding: `[R<n>-#<id>] <severity> <axis> <class> file:line, file:line - issue → <status>`. `<axis>` is `standards` or `spec`; `<class>` is the short name of the defect kind; the locations are every place the class occurs, comma-separated.

Severities: `must-fix`, `should-fix`, `nit`, `question` (the reviewer needs the author's clarification), `pre-existing` (the defect sits in code the round's diff did not add or change; whatever its weight it is never `must-fix` or `should-fix`, so a bug the change did not introduce never blocks it).
A `must-fix` needs evidence - the failing output of a command the reviewer ran, or the quoted standard or spec line the diff breaks; without it the finding is at most `should-fix`.

Axes: every finding sits on one of two. **Standards:** does the change follow the repo's documented coding standards and the smell baseline in `code-smells.md` (next to this file)? **Spec:** does it do what the log's `## Spec` asked? Report them apart; never merge or rerank across axes.

One finding per class of defect, listing every location. A new location of a logged class extends that finding (same id) and is never a new one. The status stays, except `FIXED`, which reopens as `OPEN`.

Statuses:

- `OPEN` - not yet handled.
- `FIXED` - fixed in a later round; the next reviewer verifies it.
- `ANSWERED: <answer>` - the main session's reply to a `question`; the next reviewer may raise a new finding from it.
- `WONTFIX: <reason>` - only for `should-fix`, `nit`, and `pre-existing`; the main session may set it. A `should-fix` or `nit` is fixed by default: its reason names how the fix would pull the work off the spec or ticket goal.
- `DISPUTED: <reason>` - the main session's rebuttal of a `must-fix`. The next reviewer rules on it: `ACCEPTED` turns it into `WONTFIX`, `UPHELD` stops the loop for the human.

## Handoff

The `## Handoff` section is written by the main session at `pr` route step 0 when the session already did other work, whether or not the route then stops for a fresh session, and kept current afterwards. It lists exactly:

- spec path, plan path, and decision log path (`docs/decisions/<feature>.md`, or `none`);
- base (resolved as in "Base" below);
- branch;
- ticket list with status, each ticket's files, `Model:` value, and `Escalated:` state (the map from a finding's location to its ticket);
- check commands: test, lint, typecheck (`not run: <reason>` for a missing one);
- delegate mode: on or off;
- last snapshot reviewed: the tree SHA of the latest `## Snapshots` line, or `none` before round 1.

The same step writes `## Spec` if it is still empty (the task spec and acceptance criteria from the spec and tickets, with each decision log entry applied over the lines it changes), since a resuming session cannot rebuild it. A session resuming from the log reads `## Handoff` instead of re-exploring, re-verifies the base, and takes the last snapshot as the previous snapshot of the next incremental round; with `none`, it starts at round 1.

When the `reviewer` or a batch `implementer` reports that it is waiting on its own background work, follow "Waiting agent" in the `feature` route.

## Fixes in delegate mode

Read `delegate mode` from the log's `## Handoff` when resuming; only `on` changes how fixes are made. Between rounds, split the `OPEN` findings that need a code fix:

- **Inline:** the main session fixes any finding whose fix touches at most 2 files and changes no interface (exports, signatures, schemas, wire formats), whatever its severity - except a `must-fix` on a `haiku` ticket not yet escalated, which always goes to the batch on Sonnet.
- **Batch:** every remaining finding goes to ONE fresh `implementer` dispatch (new `Agent` call, never `SendMessage`) for the whole batch. The prompt lists each finding's id, class, and locations, plus the spec path, and tells it to read only the listed files and what they import, and to leave lint, typecheck, and the tests covering the fix green, without running the full suite. Dispatch it with `model: opus` when any finding sits on a `Model: opus` ticket. Otherwise dispatch it with `model: sonnet` when any finding sits on a ticket that is escalated, has `Model: sonnet` or no `Model:` line, or is a `haiku` ticket with a `must-fix` (escalate it per the `feature` route and add the escalation note to the log); a batch of only unescalated `haiku` tickets with no `must-fix` runs with `model: haiku`.
- **Crash:** a batch implementer that dies before it hands back is retried per "Retry by cause" in the `feature` route, and each retry gets a note in the log with the implementer's agent id. When the batch is dropped after two retries, its findings stay `OPEN` and go to the user before the next round.
- **Retro candidates:** when the loop stops or passes, list tickets shown as escalated, retried, or dropped as in the `feature` route's "Retro candidates" (never invoke `retro`; it is user-only). Skip the list when nothing went wrong.

Read the implementer's diff and run the pre-review checks yourself before the next snapshot. Answering, `WONTFIX`, and `DISPUTED` stay with the main session.

## Snapshot

Snapshot the working tree before each round; this captures uncommitted and untracked files without touching the real index or making a commit:

```bash
idx="$(git rev-parse --git-path index).snap"; command cp -f "$(git rev-parse --git-path index)" "$idx" && GIT_INDEX_FILE="$idx" git add -A && GIT_INDEX_FILE="$idx" git write-tree; command rm -f "$idx"
```

Record the printed tree SHA under `## Snapshots`. An incremental round's scope is `git diff <previous-snapshot> <this-snapshot>`; round 1 uses `git diff "$(git merge-base origin/<base> HEAD)" <this-snapshot>` - the merge-base matches `<base>...HEAD`, so commits that landed on the base after branching stay out of scope (three-dot syntax rejects a tree SHA).

**Base** is the PR's real target: `gh pr view --json baseRefName -q .baseRefName` once a PR exists; before that, the base the `pr-review` skill names, confirmed with `git rev-parse --verify origin/<base>`. Ask the user when neither resolves.

## Pre-review checks

No reviewer is dispatched while the project's tests, lint, or typecheck fail. Before every snapshot a reviewer will see - round 1 included - run all three once, fix failures, and re-run what failed until green. A green result still holds when nothing the command covers has changed since it ran: reuse its output instead of running it again. Fixing red checks costs no review round. A check the project lacks or cannot run is recorded as `not run: <reason>` and never blocks. Capture each command, its exit code, and the failing tail of its output for the prompt's `## Checks` block.

**After a small fix**, run lint, typecheck, and only the tests covering the fix; the full suite is left to CI on the PR. A fix is small when all of these hold, otherwise run the full suite:

- the full suite was green earlier on this branch, and the round before the fix returned zero `must-fix`;
- the fix changes no interface (exports, signatures, schemas, wire formats) and is not risky (migration, auth, data deletion);
- the project's CI runs the tests on a PR.

List the full suite in `## Checks` with the commit it last passed on, and as `not run since: small fix, CI runs it`.

## Rounds

At most **4 rounds, gate included**. Every round follows the `pr-review` checklist (see "pr-review checklist" below), so a round that qualifies as the gate needs no separate full re-review.

1. **Round 1 - full review** of `<merge-base>..<snapshot>`, using the reviewer prompt below.
2. **Later rounds - incremental**: verify every `FIXED`, `ANSWERED`, and `DISPUTED` item, then review only the diff since the previous reviewed snapshot.

Between rounds the main session handles every `OPEN` item: fix it (`FIXED`), answer it (`ANSWERED`), or record `WONTFIX` / `DISPUTED` with a reason. Outside delegate mode it fixes every item inline. Run the pre-review checks before the next snapshot. `should-fix`, `nit`, `question`, and `pre-existing` alone never trigger another round.

**Commit before the round you expect to pass.** The gate reviews the committed `HEAD`, so uncommitted work is outside it. Commit all work before that round - the Git rules in `CLAUDE.md` (protected branches, PR size, commit format) apply, and committing needs the user's go-ahead. A clean round 1 on a committed `HEAD` passes in one round.

**Stop and report to the user** - log path, open `must-fix` items, the latest **Needs human review** list - at the first of:

- round 4 completes without a pass (the gate round counts toward the 4);
- a reviewer returns `UPHELD` on a dispute.

## Gate

A round is the **gate** when all of these hold:

- its snapshot equals the committed `HEAD` tree (`git rev-parse HEAD^{tree}`) with a clean working tree (`git status --porcelain` prints nothing);
- it returns zero `must-fix`;
- nothing is `NOT_FIXED` or `UPHELD`;
- no `DISPUTED` item is unruled.

The main session sets `Gate candidate: yes` in the prompt when the first condition holds. A gate-candidate round also returns the `pr-review` `## Review Summary` and `## Self-review` block for `HEAD`, in English. Only when the round then meets the other three conditions does the main session write the marker, exactly as the `pr-review` skill's step 5 shows. A verdict of Request changes, or any unresolved 🔴 Blocker, means the round is not the gate; fix, commit, and run the next round.

The `## Self-review` block covers the whole loop: `(fixed: <n>)` counts every `must-fix` the log marks `FIXED`, its Findings list each with how it was fixed, and its Checklist ticks reflect the groups walked across all rounds. A 💬 Question leaves the verdict to the reviewer: record it as `ANSWERED` in the log and show it to the user with the **Needs human review** list.

Any commit after the gate invalidates the marker and the `## Self-review` SHA, with two exceptions: a rebase restamp (see "Before push") and a nit restamp (below). Otherwise the next round reviews only `git diff <gated tree> <new HEAD tree>`, takes the gated snapshot as its previous snapshot, and counts toward the 4-round cap. When the gate passed in round 4, that round would be a 5th: stop and ask the user whether to allow it.

**Nit restamp.** After the gate passes, commits that only fix logged `nit` findings or edit docs need no new round, as long as they change no interface and are not risky (migration, auth, data deletion). Skill, agent, and rule files are behaviour, not docs. The main session then:

1. with a clean working tree, reads `git diff <gated tree> HEAD` and confirms every hunk is such a fix; any other hunk means a normal round;
2. runs the pre-review checks (the small-fix set when it applies) and gets them green;
3. marks each finding `FIXED` in the log and adds the line `Nit restamp: <gated sha> -> <HEAD sha>`;
4. writes the marker for the new `HEAD`, and in the `## Self-review` block updates the sha and the findings and adds `Nit fixes after <gated sha>: checked by the author session, no reviewer round`.

Restamp once per gate: a second batch of commits gets a normal round. A nit restamp also clears a push that the pr-review gate blocked for those commits.

## Recurring classes

Do this in the commit step before the round you expect to pass, so the entries sit in the `HEAD` that round reviews. A class first raised in a round that then fails is proposed before the next round. For each `must-fix` class in the log, propose one of:

- a `REVIEW.md` entry at the repo root;
- a lint rule, when the project's linter can express the class.

A class that recurs although `REVIEW.md` already lists it is proposed as a lint rule - the written rule did not stop it.

Entry format (defined here only): one entry per class - the class name, the rule in one line, one short example.

The user approves EACH entry or rule before it is written; an unapproved one is dropped, and no file is created before the first approval. Approved entries commit with the rest of the work before that round, so the gate reviews them.

## pr-review checklist

Resolve the `pr-review` skill once: the repo's `.claude/skills/pr-review/SKILL.md`, else the global `~/.claude/skills/pr-review/SKILL.md` (read-only reference). Its path goes into every round's prompt, with the instruction to read it and walk its checklist and severity scale over that round's scope, skipping step 5 (the marker; the main session writes it). Log each `pr-review` finding (one per class, as above) with axis `spec` when it quotes the spec, otherwise `standards`. Severity maps both ways: `must-fix` = 🔴 Blocker, `should-fix` / `nit` / `pre-existing` = 🟡 Nit, `question` = 💬 Question. A multi-location finding stays one item in that skill's output: one line per finding, with its locations comma-separated where the template shows `[file:line]` (`[a.ts:10, b.ts:42]`), and the class named in the issue text. With no `pr-review` skill, rounds use the two axes below alone and there is no marker or `## Self-review` block.

## Before push

Before push and `gh pr create` (both asked first, per `CLAUDE.md`), show the user the latest **Needs human review** list. The `## Self-review` block goes into the PR body verbatim, in English; Vietnamese stays in chat. Invoke `pr-sketch` while writing that body.

Run `git commit` and `git push` as separate Bash calls: a project push gate compares its marker with `HEAD` before the whole command runs, so a chained commit slips past it.

When the PR is already open, every push moves the PR head. After the gate passes on the new `HEAD`, or after a nit restamp, and before the push, replace the `<!-- pr-review: sha=... -->` block in the PR body with the new `## Self-review` block (`gh pr edit <n> --body-file <file>`, keeping the rest of the body). After the push, confirm with `gh pr view <n> --json body,headRefOid` that the body's sha is a prefix of `headRefOid`.

**Restamp after a rebase.** When the user rebases or force-pushes a reviewed branch and asks to update the sha, run `bash <this skill's directory>/scripts/restamp.sh origin/<base> [<pr-number>]` straight away, with no question first: the user's request is the approval. It runs `git range-diff origin/<base> <reviewed-sha> HEAD` (reviewed sha from the marker, else the PR body). When every line is `=`, the reviewed patches are unchanged: it writes the marker and the PR body's `## Self-review` sha for the new `HEAD`, exits 0, and you cite its range-diff in the reply. Exit 1 writes nothing and lists the patches that differ: any `!` line (changed patch) or `>` line (commit never reviewed) gets an incremental round over those commits only, and any `<` line (reviewed commit dropped) goes to the user. Exit 2 is a setup problem (no reviewed sha, base not fetched, gh view/edit failed, PR body without the sha line) and writes nothing: report its message, and run a review round when no reviewed sha exists. When the permission classifier blocks the script, hand the user the same command, with absolute paths, as one `! <command>` line.

## Reviewer prompt

Used for every round. Build it in this order - static instructions first, then the fixed spec, then per-round data, so the prompt prefix stays stable across rounds (caching is a prefix match):

```
## Instructions
Verify every FIXED and ANSWERED item in the review log below, and rule ACCEPTED or UPHELD on every DISPUTED item.
When `pr-review skill:` under "## This round" gives a path, read it and walk its checklist over that round's scope, skipping its step 5 (the marker); when it says `none`, use the two axes only and return review_summary null.
If Gate candidate (under "## This round") is yes and you find zero must-fix with nothing NOT_FIXED or UPHELD, also return review_summary: that skill's ## Review Summary and ## Self-review block for the HEAD named under "## This round", in English. Tick checklist groups you walked in this round or that the log shows earlier rounds walked.
Report one finding per class of defect. Before reporting a defect, search the whole scope for siblings of it and list every location in that one finding's `locations`. Do not repeat a finding already in the log, and that covers its class: a new location of a logged class goes in as that finding's id with its locations extended, never as a new finding.
Re-raise a WONTFIX item (any location of its class) only with a reason the log does not already answer.
Checks are green (see the Checks block at the end of this prompt). Do not re-run them unless a finding needs evidence the block lacks or the block predates the snapshot; attach that output to the finding it backs.
Batch reads and commands into as few tool calls as you can.
A must-fix needs evidence: failing output you ran, or the quoted standard or spec line it breaks. Without it, report should-fix at most.
A defect in code this round's scope did not add or change is `pre-existing`, never must-fix or should-fix.

## Two axes
Review along two separate axes and tag every finding with its `axis`.

**Standards.** Find every file that documents how code is written here (`CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, `CODING_STANDARDS.md`, lint and format config, `REVIEW.md`, docs under `docs/`). Report (a) each place the diff breaks a documented standard, citing the standard's file and rule, and (b) each smell from `<path to code-smells.md>`, naming it and quoting the hunk. Read `<path to code-smells.md>` in full first. A documented standard overrides the baseline. Baseline hits are judgement calls. Skip anything tooling enforces.

**Spec.** Compare the diff to the task spec below. Report (a) requirements that are missing or only partly done, (b) behaviour in the diff that the spec did not ask for (scope creep), and (c) requirements that look done but are wrong. Quote the spec line for each finding. With no spec section, skip this axis and say so.

## Output
JSON only:
{
  "verdicts": [{"id": "R<n>-#<id>", "verdict": "VERIFIED | NOT_FIXED | ACCEPTED | UPHELD", "reason": "..."}],
  "findings": [{"id": "R<n>-#<id>", "severity": "must-fix | should-fix | nit | question | pre-existing", "axis": "standards | spec", "class": "<short name of the defect kind>", "locations": [{"file": "...", "line": 0}], "issue": "...", "suggestion": "...", "evidence": "test/lint output or null"}],
  "review_summary": "<pr-review ## Review Summary and ## Self-review block, only when Gate candidate is yes and the round is clean; otherwise null>",
  "needs_human_review": "<one Markdown block, in the layout agents/reviewer.md defines>"
}
Write needs_human_review in Vietnamese; everything else in English.

## Task spec & acceptance criteria
<the log's ## Spec section, verbatim>

## Review log
<the log's ## Findings section, verbatim>

## This round
Round <n> of 4 - <full | incremental>.
Gate candidate: <yes - snapshot equals the committed HEAD tree with a clean working tree | no>
HEAD: <sha>
Scope: git diff <from> <to>
Diff stat: <git diff --stat <from> <to>>
Related files to read if needed: <paths>
pr-review skill: <path | none>

## Checks
<per command: command, exit code, failing tail of output; `not run: <reason>` for a check that is missing or cannot run>
```

`NOT_FIXED` reopens the item as `OPEN`. Fill `<path to code-smells.md>` with the absolute path of that file in this skill's folder. After each round, update the log, then relay the findings to the user under `## Standards` and `## Spec` headings, never merged or reranked across axes, and relay `needs_human_review` verbatim as its own block after the findings.
