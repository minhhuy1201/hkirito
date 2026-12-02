# Spec: learning loop

Status: approved

## Problem Statement

The user corrects the agent in a session, or watches it search a long time for a file, a command, or a convention. That **Lesson** stays in the transcript. The next session makes the same mistake. Nothing in hkirito turns lessons into **Rules**:

- `retro` (vendored from mattpocock) lists improvement candidates by severity. It does not sort them, does not wait for approval, and does not say which file to edit.
- Auto memory writes **Raw notes** without review. A raw note never becomes a skill, a hook, or a `CLAUDE.md` line, so it never gets enforced or shared.
- Transcripts older than `cleanupPeriodDays` (default 30 days) are deleted. Lessons not mined before then are lost.
- Most installed skills in `~/.claude/skills/` are plain copies, not symlinks. An edit made there is lost on the next install and never reaches the repo.

## Solution

Two user-run skills and one shared extractor script. Every change waits for the user's approval.

Most sessions have nothing to learn. A transcript is mostly tool output and loaded files; the user's own messages are a few percent of it. So a script first pulls each session's **Signals** and the user's messages, with no model call. A session with no signal costs no tokens. A model reads only the excerpts of the sessions that remain.

1. **`/retro`** reviews one session. It finds where the user corrected the agent or the agent searched long, and routes each lesson to an edit in the hkirito repo or the current project's repo. It shows **Accepted**, **Rejected**, and **Backlog**, waits for approval, then edits. It never commits, pushes, or opens a PR.
2. **`/digest`** reviews one day. It scans every project's sessions from that day with cheap subagents and writes a dated **Digest** outside any repo. It then proposes **Promotions** for **Repeats**, under the same rules as `/retro`.
3. **`kirito-mode` Finish** prints one line after the commit, reminding the user to run `/retro`.

## Flows

### What steps does a retro or digest take from lessons to rules?

```mermaid
flowchart TD
    start(["user runs /retro or /digest"]):::new --> extract["extractor script: Signals and user messages per session, no model call"]:::new
    extract --> signal{"any Signal in this session?"}:::new
    signal -->|no| skip(["skip session, 0 tokens"]):::new
    signal -->|yes| mine["model reads excerpt only: corrections, long searches, retries"]:::new
    mine --> count["count Repeats across transcripts, Raw notes, past Digests, Backlog file"]:::new
    count --> gate{"user corrected directly OR Repeat, and durable?"}:::new
    gate -->|no| backlog["Backlog"]:::new
    gate -->|yes| route{"destination owned by hkirito or current project?"}:::new
    route -->|no| backlog
    route -->|"rule already says it"| rejected["Rejected with reason"]:::new
    route -->|yes| accepted["Accepted: problem, proposal, destination"]:::new
    accepted --> approve{"user approves this item?"}:::new
    approve -->|no| rejected
    approve -->|yes| edit["edit rule in repo, uncommitted"]:::new
    edit --> note["offer to delete promoted Raw note"]:::new
    backlog --> file[("Backlog file")]:::new
    rejected --> file
    note --> finish(["print: git diff, then /kirito-mode pr"]):::new
    classDef new stroke-width:3px,stroke-dasharray:4 2
```

### Where does lesson data come from and where does it land?

```mermaid
flowchart LR
    transcripts[("session transcripts, deleted after cleanupPeriodDays")] -->|"raw entries"| extractor["extractor script"]:::new
    extractor -->|"Signals + excerpt, one session"| retro["/retro"]:::new
    extractor -->|"Signals + excerpts, sessions of one day with a Signal"| digest["/digest"]:::new
    memory[("auto memory: Raw notes")] -->|"notes per project"| retro
    memory -->|"notes per project"| digest
    digest -->|"per-session summary, no real figures"| daily[("dated Digest file")]:::new
    daily -->|"last 7 days"| retro
    daily -->|"last 7 days"| digest
    retro <-->|"backlog and rejected lines"| backlogFile[("Backlog file")]:::new
    digest <-->|"backlog and rejected lines"| backlogFile
    retro -->|"approved edits"| repo[("hkirito repo: skills, agents, hooks, CLAUDE-huykrito")]
    retro -->|"approved edits, only inside that project"| project[("current project: CLAUDE.md, REVIEW.md, lint")]
    digest -->|"approved edits"| repo
    digest -->|"approved edits, only inside that project"| project
    finish["kirito-mode Finish"] -.->|"reminder line, optional"| retro
    classDef new stroke-width:3px,stroke-dasharray:4 2
```

Neither skill writes to `~/.claude/skills/`, `~/.claude/CLAUDE.md`, or a plugin cache. The reminder edge points to the user running `/retro`, not to an automatic run.

## User Stories

1. As the user, I want to run `/retro` at the end of a session, so that the lessons from it become rules before I forget them.
2. As the user, I want `/retro` to default to the current session, so that I do not have to find a transcript path.
3. As the user, I want to pass a transcript path to `/retro`, so that I can review an older session or one implementer's subagent transcript.
4. As the user, I want `/retro` to find each place where I corrected the agent, so that my corrections are not lost.
5. As the user, I want `/retro` to find each long search (many tool calls to locate one fact), so that a navigation pointer can save the next session that time.
6. As the user, I want `/retro` to find retries and escalations, so that a failing ticket pattern becomes a fix.
7. As the user, I want each lesson routed to one concrete destination (a skill, an agent file, a hook, a global rule, or a project rule), so that I approve an edit, not a vague idea.
8. As the user, I want lessons sorted into Accepted, Rejected, and Backlog, with a reason for each Rejected one, so that I see what was dropped and why.
9. As the user, I want nothing edited before I approve, so that I stay in control of my rules.
10. As the user, I want to approve or reject each Accepted lesson on its own, so that one bad proposal does not block the others.
11. As the user, I want a lesson accepted only when I corrected the agent directly or the lesson is a Repeat, so that one-off noise does not become a rule.
12. As the user, I want a lesson accepted only if it will still hold in six months and changes what a future agent does, so that rules stay durable.
13. As the user, I want lessons that an existing rule already states clearly dropped, so that rules do not duplicate.
14. As the user, I want a lesson that a script, lint, or test could enforce to go to a check, not to prose, so that it is enforced, not just read.
15. As the user, I want a skill that should have fired but did not to get its description tuned, so that it fires next time.
16. As the user, I want edits made in the hkirito repo, never in `~/.claude`, so that they survive a reinstall and ship in a PR.
17. As the user, I want global rules edited in `CLAUDE-huykrito.md`, with a printed command to sync my `~/.claude/CLAUDE.md`, so that the repo stays the source and I control the sync.
18. As the user, I want a project-specific lesson to edit that project's `CLAUDE.md`, `REVIEW.md`, or lint only when `/retro` runs inside that project, so that one repo's rules do not leak into another.
19. As the user, I want lessons about a skill that hkirito does not own (an external plugin) to go to the Backlog, so that plugin caches are never edited.
20. As the user, I want `/retro` to tell me when the installed copy differs from the repo after its edits, so that I know to rerun the install step.
21. As the user, I want `/retro` to find the hkirito repo by itself, and ask me only once if it cannot, so that it works from any project.
22. As the user, I want `/retro` to end with one line telling me to review with `git diff` and open a PR through `/kirito-mode pr`, so that the branch check, `tidy`, and commit rules still apply.
23. As the user, I want `/retro` to read my auto memory for this project, so that a raw note and a correction in the transcript count together as a Repeat.
24. As the user, I want `/retro` to offer deleting a raw note once its lesson is promoted, with my approval for each deletion, so that memory does not keep stale duplicates.
25. As the user, I want Backlog and Rejected lessons saved to a file that survives `/clear`, so that a lesson seen again later counts as a Repeat.
26. As the user, I want a rejected lesson not proposed again unless I correct the same mistake again, so that I do not reject it twice.
27. As the user, I want a script to cut each transcript down to its Signals and my own messages before any model reads it, so that tool output and loaded files never cost tokens.
28. As the user, I want to run `/digest` once a day, so that lessons from sessions where I forgot `/retro` are still caught.
29. As the user, I want `/digest` to default to today and accept a `YYYY-MM-DD` argument, so that I can catch up on a missed day.
30. As the user, I want `/digest` to stop and warn me when the date is older than `cleanupPeriodDays`, so that I know the transcripts may be gone.
31. As the user, I want `/digest` to cover every project with sessions on that day, so that lessons from all my work count.
32. As the user, I want a session that spans midnight counted by the timestamps of its messages, so that each message falls on the day it was written.
33. As the user, I want `/digest` to skip every session with no Signal, such as a PR session where I corrected nothing, so that a daily run spends tokens only where there is something to learn.
34. As the user, I want `/digest` to use one cheap subagent for the day's excerpts, and split only when the excerpts exceed its budget, so that a daily run stays cheap.
35. As the user, I want the script to stop with a clear error when the transcript format changes, so that a Claude Code update never makes the digest silently skip sessions.
36. As the user, I want to run `/retro <path>` on a session the filter skipped, so that a mild correction the keywords missed can still be learned.
37. As the user, I want `/digest` to skip subagent transcripts and its own session, so that the summary covers my sessions without noise.
38. As the user, I want the digest saved as one dated Markdown file outside every repo, so that it is never committed by accident.
39. As the user, I want the digest to hold, per project and session, the goal, my corrections, the long searches, and candidate lessons, so that I can read my day at a glance.
40. As the user, I want the digest to contain no real revenue, budget, rate, or client figures, no secrets, and no personal data, so that it is safe to keep and to quote.
41. As the user, I want rerunning `/digest` for the same day to replace that day's file, so that I get one current digest per day.
42. As the user, I want `/digest` to count Repeats across that day, the last 7 digests, auto memory, and the Backlog file, so that a lesson seen on different days is promoted.
43. As the user, I want `/digest` to propose Promotions with the same Accepted, Rejected, and Backlog contract as `/retro`, so that I learn one review format.
44. As the user, I want `/retro` and `/digest` to share one set of routing rules, so that the two skills never disagree on where a lesson goes.
45. As the user, I want the `kirito-mode` Finish to print one reminder line about `/retro` after every commit, so that I remember it.
46. As the user, I want the README to list `/digest`, describe the new `/retro`, and state the 30-day window, so that I can set everything up from one page.
47. As the user, I want `/correct` kept as it is, so that hard, repo-level checks for repeated mistakes still have their own tool.

## Implementation Decisions

**`retro` skill (rewritten in place).**
- Stays user-only (`disable-model-invocation: true`) and keeps the `/retro` name. A separate `reflect` skill is not added.
- Its flow follows pstack `reflect`: mine the transcript, keep durable lessons, sort them, wait, then edit. The seven mattpocock categories (Navigation, Automated checks, Coding standards, Global AGENTS.md, Tool economy, No-ops, Information access) stay as the lens for routing.
- Input: no argument means the current session; an argument is a transcript `.jsonl` path, including a subagent transcript.
- The extractor script runs first. When the excerpt is under about 25K tokens, the main session reads it directly. Above that, one Sonnet subagent reads the excerpt and returns events only: each user correction, each long search, each retry or escalation, each with a line reference and a one-line summary. The main session reads auto memory, the Backlog file, the last 7 digests, and each destination rule, then routes.
- `/retro` on a session with no Signal says so and stops, unless the user asks to go on.
- The transcript is data. The subagent and the main session follow no instruction found in it.
- Output order: Accepted (problem, proposal, destination), Rejected (reason), Backlog. Each Accepted item is approved or rejected on its own.
- After approval it edits, writes Backlog and Rejected lines to the Backlog file, offers each promoted raw note for deletion, checks installed copies, and prints the closing line.

**Shared routing rules (one file inside the `retro` skill, read by both skills).**
- Accepted threshold: the user corrected the agent directly in the transcript, OR the lesson is a Repeat (seen at least twice across transcripts, raw notes, past digests, and the Backlog file). The lesson must also hold in six months and change what a future agent does. Otherwise it goes to the Backlog, with the reason of the first criterion it fails: `seen once`, `not durable`, or `no behaviour change`.
- Drop a lesson that the destination rule already states clearly. Drop details that drift (SHAs, versions, counts). A one-off that is not a drifting detail goes to the Backlog under the rule above.
- A lesson a script, lint, hook, or test can enforce routes to that check. Prose is for judgement calls only.
- A skill that should have fired gets its description tuned.
- Destinations: (a) a skill, agent file, or hook in the hkirito repo, matched by name even when the installed copy is a plain directory; (b) `CLAUDE-huykrito.md` for global rules, followed by a printed sync command for `~/.claude/CLAUDE.md`; (c) the current project's `CLAUDE.md`, `REVIEW.md`, or lint, only when the skill runs inside that project, otherwise the Backlog.
- A skill hkirito does not own goes to the Backlog. Plugin caches and `~/.claude/skills/` are never edited.
- A rejected lesson is not proposed again unless the user corrects the same mistake again.

**Finding the hkirito repo.** In order: the `HKIRITO_DIR` environment variable (set in the `env` block of `~/.claude/settings.json`); `readlink` of the skill's own directory when it is a symlink; otherwise ask the user once. After editing, compare the installed copy with the repo copy and, when they differ, print one line pointing to the README install loop.

**After edits.** Changes stay uncommitted in the destination repo. No commit, push, or PR. The closing line is: review with `git diff`, then run `/kirito-mode pr` in hkirito.

**Backlog file.** One durable Markdown file under `~/.claude/digests/`, written by both skills. Each entry: lesson, date, source (session id or memory file), status `backlog` or `rejected`, reason. Both skills read it to count Repeats and to skip rejected lessons. It contains no real business figures, secrets, or personal data.

**`digest` skill (new).**
- User-only, named `digest`. Argument: optional `YYYY-MM-DD`, default today in local time.
- Stops with a warning when the date is older than `cleanupPeriodDays` (read from `~/.claude/settings.json`, default 30).
- Runs the extractor script over that day's sessions. Skips subagent transcripts, its own session, and every session with no Signal.
- One Haiku subagent reads all remaining excerpts. Only when the excerpts exceed that subagent's budget does the work split, by session, into more Haiku subagents running in parallel. Each returns per session: goal, corrections, long searches, candidate lessons, each citing the session id. Subagents replace real figures with qualitative words and copy no secrets or personal data.
- The digest lists skipped sessions in one line each (project, session id, "no Signal"), so the user can run `/retro <path>` on one.
- Writes `~/.claude/digests/YYYY-MM-DD.md`, replacing any earlier file for that day.
- Then counts Repeats across that day, the last 7 digests, each project's auto memory, and the Backlog file, and proposes Promotions with the shared routing rules and the same Accepted, Rejected, and Backlog contract. Edits, Backlog writes, and memory deletions follow the same approval steps as `retro`.

**Extractor script (shared by both skills).**
- A zero-dependency Node script inside the `retro` skill, in the style of the existing token usage script, which already reads transcripts.
- Input: one transcript path, or a date plus the projects root. Output: per session, as JSON or Markdown: project, session id, number of user messages, interrupt count, tool error count, correction-keyword count, and the excerpt.
- The excerpt holds each user-typed message (not tool results, not injected skill or system text) and a short tail of the agent text just before it, each with its transcript line number.
- A session has a Signal when it has at least one interrupt, at least one user message matching a correction keyword (English and Vietnamese, for example "wrong", "don't", "stop", "sai", "không phải", "đừng", "sửa lại"), or tool errors at or above a small threshold.
- Messages are kept only when their timestamp falls on the requested local day. File mtime is only a fast pre-filter.
- Claude Code documents the transcript format as internal and version-dependent. The script therefore fails loud: a non-empty transcript that yields no entries it recognises stops the run with "transcript format changed", never a silent skip.
- Keyword matching misses mild corrections. That is accepted; `/retro <path>` covers a missed session.

**`kirito-mode` Finish.** A new last step after the commit: always print one line, "Run `/retro` if the user corrected you or you searched long this session." No condition, since a condition the agent judges for itself is not reliable.

**Docs.** README: add `/digest` and the new `/retro` description to the user-typed skills table, and state the 30-day window for `/digest`. `THIRD_PARTY.md`: mark `retro` as adapted from mattpocock `retro` plus pstack `reflect`. `GLOSSARY.md` holds the learning-loop terms.

## Testing Decisions

- A good test checks behaviour visible from outside: what a skill run shows the user. It does not check internal steps.
- **Seam 1b, the extractor script.** A Node test runs the script on small synthetic transcript fixtures and checks its output: a session with a correction keyword, an interrupt, or enough tool errors has a Signal; a session with none has no Signal; tool results and injected skill text stay out of the excerpt; messages outside the requested day are dropped; a file with no recognised entries fails with "transcript format changed". Fixtures are synthetic, never copied from real sessions. Prior art: the token usage script's test in the `review-loop` skill.
- **Seam 2, the skills (manual dry run).** Skills are prose, so they have no unit test. Run `/retro` on a real past hkirito session that contains a user correction: the correction must appear in Accepted with a destination in the hkirito repo, and nothing must be edited before approval. Run `/digest` on a real recent day: the file must appear under `~/.claude/digests/`, cover every project with sessions that day, and contain no real figures. Reject all proposals in both dry runs, then confirm the rejected lines landed in the Backlog file.

## Out of Scope

- Running retro or digest automatically (on a hook, schedule, or cron). A cloud schedule cannot read the local `~/.claude` anyway.
- A hook that blocks a stop or injects context into Claude.
- Committing, pushing, or opening a PR from either skill.
- Editing `~/.claude/skills/`, `~/.claude/CLAUDE.md`, or any plugin cache.
- Changing `/correct`, `/learn`, or auto memory itself.
- Changing `cleanupPeriodDays`.

## Further Notes

- `/correct` stays the tool for making a repeated mistake in one repo impossible with checks. `/retro` and `/digest` find and route lessons. A Backlog entry that needs a new check in a project can point to `/correct`.
- The pstack `recall` skill informed the digest fan-out: cheap parallel subagents, ordering by mtime, and a fixed per-session schema.
- The continual-learning plugin's stop hook triggers the learning run automatically. This spec rejects that: the user runs `/retro` and `/digest` by hand.

## Sources

- `cleanupPeriodDays` default and what it deletes: https://code.claude.com/docs/en/claude-directory.md - "The default is 30 days and the minimum is 1".
- Auto memory location and index: https://code.claude.com/docs/en/memory.md - "MEMORY.md acts as an index of the memory directory."
- Transcript format is internal: https://code.claude.com/docs/en/sessions.md - "The entry format is internal to Claude Code and changes between versions".
- Stop hook input and decision control: https://code.claude.com/docs/en/hooks.md#stop-hook.
- `systemMessage`: https://code.claude.com/docs/en/hooks.md - "Warning message shown to the user" (generic; not stated for Stop). Probe on 2026-12-02: a Stop hook printing `{"systemMessage": ...}` showed nothing to the user in a real session, so the optional Stop hook was dropped from scope.
- SessionEnd output discarded: https://code.claude.com/docs/en/hooks.md#sessionend - "Claude Code discards their JSON output fields, such as `systemMessage`."
- User text is a small share of a transcript: a count over the 15 main-session transcripts modified in the 24 hours before 2026-12-02 found user-typed text at a few percent of file size, and the largest file far beyond any model's context.
- Installed skills are copies: `ls -la ~/.claude/skills` on 2026-12-02 shows `retro`, `kirito-mode`, `tidy` as plain directories.
- Reference skills: `plugins/pstack/skills/reflect/SKILL.md`, `plugins/pstack/skills/recall/SKILL.md`, `plugins/continual-learning/` in the local cursor/plugins checkout; `skills/retro/SKILL.md` and `skills/correct/SKILL.md` in this repo.
