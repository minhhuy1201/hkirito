# Routing rules

Shared by `retro` and `digest`. Apply them to every **Lesson**, in this order. Each lesson ends in exactly one of Accepted, Rejected, or Backlog.

## Counting Repeats

A **Repeat** is a lesson seen at least twice across: the transcripts in scope, auto memory (**Raw notes**) for the project, the last 7 **Digests** in `~/.claude/digests/`, and the **Backlog file** (`~/.claude/digests/backlog.md`). Match by meaning, not wording.

## Accepted threshold

A lesson is Accepted when all three hold:

1. The user corrected the agent directly in the transcript, OR the lesson is a Repeat.
2. It holds in six months.
3. It changes what a future agent does.

A lesson that fails any of the three goes to Backlog with status `backlog`. The reason is the first criterion it fails: `seen once` for 1, `not durable` for 2, `no behaviour change` for 3.

## Drop

Reject a lesson when:

- The destination rule already states it clearly. Read the destination rule before deciding.
- It is a detail that drifts: SHAs, versions, counts, paths that move.
- It is in the Backlog file as `rejected` and the user has not corrected the same mistake again since. A fresh correction in this transcript makes it eligible again.

## Check over prose

A lesson a script, lint rule, hook, or test can enforce routes to that check. Prose in a rule file is for judgement calls only. When the check belongs in a project that needs a new guardrail, point the proposal at `/correct`.

A skill that should have fired but did not routes to a tuned `description` for that skill, not to new body text.

## Categories

Pick the lens that fits, then pick the destination:

- **Navigation**: a pointer saves the next long search.
- **Automated checks**: a check could have caught the mistake.
- **Coding standards**: the reviewer agent needs a rule, or a rule needs removing or clarifying.
- **Global AGENTS.md**: a steering line belongs in coding standards or a check instead.
- **Tool economy**: an expensive tool call could be streamlined.
- **No-ops**: a steering line changes no behaviour.
- **Information access**: a crucial fact was out of the agent's reach.

## Destinations

Name one concrete file for each Accepted lesson.

| Destination | When | After the edit |
|---|---|---|
| A skill, agent file, or hook in the hkirito repo | The thing is owned by hkirito. Match by name in the repo, even when the installed copy is a plain directory. | Compare installed and repo copies (see `SKILL.md`). |
| `CLAUDE-huykrito.md` in the hkirito repo | A global rule | Print a command that syncs `~/.claude/CLAUDE.md` from it. Do not run it. |
| The current project's `CLAUDE.md`, `REVIEW.md`, or lint config | The skill runs inside that project and the lesson is specific to it | None |

Anything else goes to Backlog with reason `not owned`: a skill or plugin hkirito does not have in its repo, or a project lesson when the skill runs outside that project.

Never edit `~/.claude/skills/`, `~/.claude/CLAUDE.md`, or a plugin cache.

## Backlog file entries

One entry per lesson, appended to `~/.claude/digests/backlog.md` (create the folder and file when missing):

```
- lesson: <one line>
  date: YYYY-MM-DD
  source: <session id or memory file>
  status: backlog | rejected
  reason: <one line>
```

Write no real revenue, budget, rate, or client figures, no secrets, and no personal data. Use qualitative words.
