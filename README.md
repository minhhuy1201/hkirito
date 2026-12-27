# hkirito

**One command for Claude Code that picks the right workflow for any task.**

You type `/kirito-mode <task>`. It decides whether the task is a feature, a small change, a bug, a question, a refactor, or a PR, then runs the matching chain of skills. You don't have to remember which skill comes next.

```text
you    > /kirito-mode the login button does nothing on Safari
claude > Route: bug - something is broken on one browser
         Goal: make the login button work on Safari; smallest change: fix the broken handler
```

The router prints its choice first. If it guessed wrong, say so in your next message and it switches route.

---

## The seven routes

| Route | Use it for | What runs |
|---|---|---|
| **feature** | New behaviour that spans modules or needs decisions | interview -> spec with `flow-map` diagrams -> tickets -> test-first per ticket -> commit |
| **small** | A copy fix, config change, one function | test (or run the app and look) -> commit |
| **ui** | Make existing app UI look designed: hierarchy, tokens, states, polish, no new behaviour | agree a direction -> design review -> build and look -> deslop -> commit |
| **bug** | Something broken, throwing, failing, or slow | reproduce -> regression test -> fix -> commit |
| **understand** | "How does X work?", "Why is it like this?", "Show me the flow" | `how` / `why` / `explain` / `research` / `flow-map`, no code edits |
| **refactor** | Restructure without changing behaviour | design the module -> subtract -> tests stay green -> commit |
| **pr** | Open or update a pull request | checks green -> review loop (max 4 rounds) -> PR sketch -> `gh pr create` |

```mermaid
flowchart LR
    T(["/kirito-mode TASK"]) --> R{route}
    R --> F[feature] --> FIN
    R --> S[small] --> FIN
    R --> UI[ui] --> FIN
    R --> B[bug] --> FIN
    R --> X[refactor] --> FIN
    R --> U[understand] --> ANS([answer, no code edits])
    R --> P[pr] --> PR([pull request])
    FIN[["checks green -> tidy -> branch check -> commit"]]
```

Every route that changes code ends the same way: tests, lint, and typecheck pass, the code matches the spec and plan as amended by the decision log, `tidy` strips needless comments, and the commit lands on a feature branch, never on `main`.

## Why use it

- **The workflow is chosen for you.** You describe the task once and the router picks the skills.
- **The design ships with the code.** Specs go to `docs/specs/<feature>.md` and plans to `docs/plans/<feature>/NN-<slug>.md`, so the PR carries its own design record. There is no issue tracker to set up.
- **"Done" means checked.** Nothing is called done, fixed, or passing until the real test, lint, and typecheck commands have run.
- **Review happens once, at the PR.** A fresh reviewer agent reads the diff, at most 4 rounds, and it never starts while a check is red.
- **It keeps token cost down.** Opus 5.6 writes specs and plans and runs the reviewer, Sonnet 5.6 writes code. Models switch only after a `/clear`, so a model switch never re-bills the cache mid-conversation.
- **It works where hooks are blocked.** Every flow runs with Claude hooks disabled. Hooks are optional extras.

## Quick start

```bash
git clone git@github.com:minhhuy1201/hkirito.git ~/hkirito
cd ~/hkirito

mkdir -p ~/.claude/skills ~/.claude/agents
for d in skills/*/; do
  name=$(basename "$d")
  case "$name" in obsidian-*|json-canvas) continue ;; esac # vault only, see below
  if [ -e ~/.claude/skills/$name ] && [ ! -L ~/.claude/skills/$name ]; then
    echo "skip $name: a real directory exists in ~/.claude/skills (move it aside first)"
    continue
  fi
  ln -sfn "$PWD/skills/$name" ~/.claude/skills/$name
done
ln -sfn "$PWD/agents/reviewer.md" ~/.claude/agents/reviewer.md
ln -sfn "$PWD/agents/implementer.md" ~/.claude/agents/implementer.md

# optional: terse caveman style for every reply, doc, and PR
mkdir -p ~/.claude/output-styles
ln -sfn "$PWD/output-styles/caveman.md" ~/.claude/output-styles/caveman.md
```

The three Obsidian skills are useful only inside a vault, so link them there:

```bash
VAULT=~/path/to/vault
mkdir -p "$VAULT/.claude/skills"
for name in obsidian-markdown obsidian-bases json-canvas; do
  if [ -e "$VAULT/.claude/skills/$name" ] && [ ! -L "$VAULT/.claude/skills/$name" ]; then
    echo "skip $name: a real directory exists in the vault (move it aside first)"
    continue
  fi
  ln -sfn "$PWD/skills/$name" "$VAULT/.claude/skills/$name"
done
```

To turn the style on everywhere, add `"outputStyle": "caveman"` to `~/.claude/settings.json` and restart Claude Code. Code and code comments stay normal. The level switch (`/caveman`) and commit messages (`caveman-commit`) need the external [caveman](https://github.com/JuliusBrussee/caveman) skills, when available.

Start a new Claude Code session and run:

```text
/kirito-mode <what you want done>
```

Before your first run:

- **Name clashes.** Skills are not namespaced (`/kirito-mode`, `/tidy`, `/tdd`). If `~/.claude/skills/` or the vault's `.claude/skills/` already has a real directory with the same name, the loops above skip it. Move yours aside first.
- **Turn off superpowers.** If you use the superpowers plugin, disable it in `enabledPlugins` in `~/.claude/settings.json`, because its session hook competes with the router. Its two best rules (verify before claiming done, verify each review finding) are built into `kirito-mode`.
- **`grill-with-docs`** needs `grilling` and `domain-modeling` enabled. Check `skillOverrides`.

## Make it yours

| To change | Edit |
|---|---|
| How tasks are classified | `skills/kirito-mode/SKILL.md` (the router) |
| What one route does | `skills/kirito-mode/routes/<route>.md` |
| What the reviewer checks | `agents/reviewer.md`, `skills/review-loop/`, `skills/pr-review/` |

`review-loop` and `agents/reviewer.md` assume the author's own rules (branch names, a Vietnamese review summary). [`CLAUDE-huykrito.md`](CLAUDE-huykrito.md) is a copy of those rules, for reference.

---

## Going deeper

<details>
<summary><b>The full route map</b></summary>

```mermaid
flowchart LR
    T(["/kirito-mode TASK"]) --> R{Route}

    R -->|feature| F0
    F0 -->|no| F1["[how]"] --> F2[grill-with-docs] --> F3[to-spec + flow-map] --> F4["[architect + interrogate]"] --> F5[to-tickets] --> FB["/clear, Sonnet, feature plan dir"] --> F6[tdd per ticket] --> FIN
    F0{{feature too big for one session?}} -->|yes| W["/wayfinder, then one slice at a time"] -.-> F1
    R -->|small| S1{"1-2 files, no interface change?"}
    S1 -->|yes| S2[tdd or run the app] --> FIN
    S1 -->|no| S3[to-tickets] --> S2
    R -->|ui| UI1["[interface-design direction]"] --> UI2["[interface-design-review]"] --> UI3[interface-design build, run the app] --> UI4[interface-design-deslop] --> FIN
    R -->|bug| B1[diagnosing-bugs + regression test] --> FIN
    R -->|refactor| X1["codebase-design [+ improve-codebase-architecture]"] --> X2[subtract, tdd] --> FIN
    R -->|understand| U1[how / why / explain / research / flow-map]
    R -->|pr| PH{"earlier work in this session?"}
    PH -->|yes| PW["write handoff to review log"] --> PM{"main session on Sonnet 5.6?"}
    PM -->|yes| P0
    PM -->|no| PX["/clear, Sonnet, resume from log"] --> P0
    PH -->|no| P0["[blast-radius]"]
    P0 --> PC["tests, lint, typecheck green"] --> P1["review-loop: max 4 rounds, last clean round on HEAD is the gate"]
    P1 --> PR["[REVIEW.md proposals, you approve each]"] --> P2[pr-sketch] --> P3[gh pr create]

    FIN[["checks green, spec/plan agree, tidy, branch check, commit"]]
```

Steps in `[brackets]` run only when they're needed:

- `[how]` runs only when the area is unfamiliar.
- `[architect]` runs when tickets cross a module seam, and `interrogate` joins it only when the design is contested.
- `[blast-radius]` runs only when the diff touches a public interface, schema, data format, or widely imported export.
- `[+ improve-codebase-architecture]` is an optional search for refactor candidates.
- `[interface-design direction]` runs when the project has no `.interface-design/system.md` or the direction is unclear, and waits for you to confirm it.
- `[interface-design-review]` runs when existing screens change. It only reports; its Blockers become the work list.

Spec: [`docs/specs/kirito-mode.md`](docs/specs/kirito-mode.md). Plan: [`docs/plans/kirito-mode.md`](docs/plans/kirito-mode.md).

</details>

<details>
<summary><b>The <code>pr</code> route and <code>review-loop</code></b></summary>

- **Clean context.** If the session already did other work, the route writes a `## Handoff` into the branch's review log. The log lives under the git directory, so it survives `/clear` and never shows in `git status`. On Sonnet 5.6 the route goes on in the same session. On another model, you `/clear`, switch to Sonnet 5.6, and run `/kirito-mode pr <log path>`.
- **Checks first.** Tests, lint, and typecheck must pass before every reviewer dispatch. A red check gets fixed without using a round. A green result is reused while the code it covers is unchanged. After a small fix, only lint, typecheck, and the covering tests run locally, and CI runs the full suite. A repo whose CI runs no tests on a PR still runs it locally. The reviewer gets the check output and a diff stat, and re-runs a check only when a finding needs more evidence.
- **4 rounds, gate included.** Every round follows the `pr-review` checklist and reports on two axes: Standards and Spec. A round that reviews the committed `HEAD` and finds no `must-fix` is the gate, and it writes the marker when a `pr-review` skill exists. There's no separate full re-review. If round 4 still doesn't pass, the loop stops and hands over to you. Commit before the round you expect to pass. After the gate, one batch of nit or docs fixes needs no new round: the main session checks the diff, updates the reviewed sha, and says so in the Self-review block.
- **Findings by class.** Each kind of defect is one finding that lists every location, so one fix pass clears it.
- **`REVIEW.md`.** Before the gate round, the main session proposes each `must-fix` class as a `REVIEW.md` entry (repo root) or a lint rule, and you approve each one. Implementers and reviewers read `REVIEW.md` before they start.
- **Models.** Opus 5.6 runs specs, plans, and the `reviewer`, which is pinned and never overridden. Sonnet 5.6 runs the main session during implementation and the `pr` route. The prompt cache is per model, so a `/model` switch mid-conversation re-bills the whole context uncached. The session therefore switches only at a cleared boundary (`/clear`, `/model`, resume command), and it never switches for you.

</details>

<details>
<summary><b>Delegate mode: one fresh agent per ticket</b></summary>

The `feature` route hands each ticket to a fresh `implementer` subagent by default, while the main session runs Sonnet 5.6 and goes from ticket to ticket without stopping. `--inline` turns it off and implements in the main session.

1. The `feature` route stops once you approve the ticket breakdown. It then asks you to `/clear`, switch to Sonnet 5.6, and run `/kirito-mode feature <plan dir>`. Later spec or plan work starts a new Opus session.
2. `to-tickets` tags each ticket `Model: haiku` (mechanical work), `Model: opus` (a migration of a schema, stored data, or a wire format, or a ticket with a measured performance target), or `Model: sonnet` (everything else). A Haiku ticket that fails its checks twice, or draws a `must-fix`, is re-dispatched once on Sonnet.
3. An implementer is done only when lint, typecheck, and the tests covering its ticket pass; the main session runs the full suite once, after the last ticket.
4. An implementer that dies before it hands back has crashed. A crash is not a failed check, so it never counts toward the Haiku escalation. The session runs `git status`, names any half-written files in the retry prompt, then retries by cause (flow below). Each retry writes `Retried: <n> (<cause>) agent-<agentId>` into the ticket, so the record survives `/clear`.
5. At the end of the run, the session lists every ticket whose file shows `Escalated:`, `Retried:`, or `Status: blocked`, with its implementer transcript path, and suggests `/retro <path>` for the worst one. Implementer transcripts are subagent transcripts, which the auto retro hook does not see, so the session suggests the command instead of running it. With nothing to report, there is no list.
6. During review, fixes that touch at most 2 files and change no interface are made inline. The exception is a `must-fix` on a `haiku` ticket that hasn't been escalated yet, which goes to Sonnet with the batch. Larger fixes go to one implementer for the whole batch, on Opus when any finding sits on an `opus` ticket. If that batch implementer crashes, it follows the same retry flow, each retry is noted in the review log, and a dropped batch leaves its findings `OPEN` for you. When the loop ends, `review-loop` lists the escalated, retried, or dropped tickets the same way as step 5.

```mermaid
flowchart TD
    C(["implementer dies before hand-back"]) --> G["git status: name half-written files"]
    G --> K{"cause?"}
    K -->|"context or memory limit"| A["retry with a smaller scope: unmet criteria + files already changed"]
    K -->|"dropped connection or overloaded API"| B["retry with the same kickoff"]
    K -->|"tool error"| M{"model?"}
    M -->|haiku| M1["retry on sonnet (counts as the escalation)"]
    M -->|sonnet| M2["retry on opus"]
    M -->|opus| D
    A --> R{"retry hands back?"}
    B --> R
    M1 --> R
    M2 --> R
    R -->|yes| OK(["hands back: normal checks apply"])
    R -->|"no, 1st retry"| G
    R -->|"no, 2nd retry"| D["drop: Status: blocked (#lt;cause#gt;) agent-#lt;agentId#gt;, skip dependents, replan in a new Opus session"]
```

</details>

<details>
<summary><b>Skills you type yourself</b></summary>

These load only when you type them (`disable-model-invocation`):

| Skill | What it does |
|---|---|
| `/wayfinder` | Plans work too big for one session as a map of decision tickets in repo files |
| `/archify` | Draws a system, flow, schema, or timeline as an interactive standalone HTML page. Vendored from archify with its update check and remote logo capture turned off, so it makes no network calls. Specs and PR bodies keep using `flow-map` (Mermaid) |
| `/statechart` | Draws a system's states as a chart, useful for bugs that depend on event order. Its first run downloads TLC and Java with mise (about 305 MB) |
| `/create-formal-verification-skill`, `/maintain-formal-verification-skill` | Set up formal verification for a project and keep it in line with the code |
| `/sharpen` | Makes a task deeper, not bigger, then rewrites the prompt |
| `/correct` | Finds the mistakes agents keep repeating in a repo and makes each one impossible |
| `/no-prose` | Audits the prose agents read, turns each enforceable rule into a check, prunes what is left by a rule written in advance, and reports bytes before and after |
| `/wait-what` | Re-explains the last answer in plain terms |
| `/to-questionnaire` | Turns an open decision into a questionnaire for someone else to fill in |
| `/wizard` | Generates a script that walks a human through manual steps |
| `/retro` | Reviews one session (the current one, or a transcript path given as an argument). Finds your corrections and long searches, routes each lesson to one edit in the hkirito repo or the current project, and lists Accepted, Rejected, and Backlog items. Nothing is edited until you approve each Accepted item. Additions to `CLAUDE-huykrito.md` come with proposed cuts of at least the same size, each approved on its own. With the auto retro hook wired (see "Auto retro hook" under Going deeper), the same review runs by itself after a turn with a Signal, edits without waiting, and leaves the changes uncommitted. Set `HKIRITO_DIR` in the `env` block of `~/.claude/settings.json` to the repo path when the skill is not symlinked from the repo; otherwise it asks once |
| `/digest` | Reviews one day across every project (default today, or a `YYYY-MM-DD` argument), writes `~/.claude/digests/YYYY-MM-DD.md`, then proposes rules for Repeats with the same approval steps as `/retro`. It must run within `cleanupPeriodDays` (30 days by default): Claude Code deletes older transcripts, and `/digest` stops with a warning for an older date |
| `/learn`, `/handoff`, `/unslop` | Learn a concept, hand off to another agent, remove AI-sounding phrasing from writing |

</details>

<details>
<summary><b>Token usage report</b></summary>

```bash
node skills/review-loop/scripts/usage.mjs [session...]
```

It needs only Node, with nothing to install. Each argument is a session `.jsonl` file or directory. With no argument, it reports the latest session of the current project. For each session it shows:

- main-session spend, in total and from the first reviewer dispatch
- every subagent with its type, model, and spend, plus sums per agent type and per model
- a cache hit rate on every line (`hit=`, read / (read + write + fresh))
- cache rewrites after idle gaps longer than the cache TTL
- every model switch in the main session, with the cache write of the switching call

Spend is in input-equivalent units based on the published cache multipliers, not dollars.

</details>

<details>
<summary><b>Commit gate (optional): make sure <code>tidy</code> ran</b></summary>

`tidy` strips needless comments and AI-sounding prose from the staged diff. Every route already runs it, and the gate makes it hard to skip.

```mermaid
flowchart LR
    A[git add] --> B["/tidy"] --> C["mark.sh writes sha256 of<br/>git diff --cached to .git/kirito-tidy"]
    C --> D[git commit]
    D --> E{"staged hash == mark?"}
    E -->|yes| OK([commit])
    E -->|"no, staged after /tidy"| NO(["blocked, run /tidy again"])
```

Pick one:

| Gate | Where it works | Setup |
|---|---|---|
| Claude hook | Machines where Claude hooks are allowed | Merge `hooks/settings-snippet.json` into `hooks.PreToolUse` in `~/.claude/settings.json`, and replace `/ABSOLUTE/PATH/TO/hkirito`. Needs `python3` and `sha256sum`. |
| Git hook | Machines where Claude hooks are blocked | `cp ~/hkirito/githooks/pre-commit ~/hkirito/githooks/commit-msg .git/hooks/` (with Husky, call them from `.husky/pre-commit` and `.husky/commit-msg`). `pre-commit` blocks protected branches, bad branch names, an added em dash, and a missing `/tidy`; `commit-msg` blocks a bad subject or an em dash. The em-dash check skips files with the git attribute `kirito-vendored` (set in this repo's `.gitattributes` for upstream copies). They check only when `CLAUDECODE=1`, so commits made by people go through. Test: `bash hooks/tests/commit-rules.test.sh`. |

</details>

<details>
<summary><b>Subagent rules hook (optional): rules for Explore and Plan</b></summary>

The built-in Explore, Plan, and web-fetch agents skip `CLAUDE.md`. Explore and Plan have Bash, so this hook injects `hooks/subagent-rules.md` into them at start. Other agent types already load `CLAUDE.md` and get nothing.

| Hook | Where it works | Setup |
|---|---|---|
| `SubagentStart`, matcher `Explore\|Plan` | Machines where Claude hooks are allowed | Merge `hooks/settings-snippet-subagent-rules.json` into `hooks.SubagentStart` in `~/.claude/settings.json`, and replace `/ABSOLUTE/PATH/TO/hkirito`. Needs `python3`. Test: `bash hooks/tests/subagent-rules.test.sh`. |

</details>

<details>
<summary><b>Stdin gate hook (optional): no command that hangs on a bare <code>cat</code></b></summary>

Agents sometimes add a stray `cat > /dev/null` to a Bash command. It has no input, so it waits forever and nothing after it runs. This hook blocks the command before it starts and tells the agent to remove the `cat`. It covers subagents too. A `cat` with a file, a redirect, a heredoc, or a pipe passes, and so does one inside a group, loop, or function. It makes no model call.

| Hook | Where it works | Setup |
|---|---|---|
| `PreToolUse`, matcher `Bash` | Machines where Claude hooks are allowed | Merge `hooks/settings-snippet-stdin-gate.json` into `hooks.PreToolUse` in `~/.claude/settings.json`, and replace `/ABSOLUTE/PATH/TO/hkirito`. Needs `python3`. Test: `bash hooks/tests/stdin-gate.test.sh`. |

</details>

<details>
<summary><b>Auto retro hook (optional): learn from corrections without typing /retro</b></summary>

At the end of each turn, this hook runs the retro extractor on the transcript lines written since its last check. The extractor makes no model call. When those lines carry a Signal (a correction keyword, an interrupt, or enough tool errors), the hook keeps the turn going and asks the session to dispatch one Sonnet subagent. That subagent runs the `retro` skill's Auto mode. It edits approved destinations directly, only names proposed cuts, leaves every change uncommitted, and returns a short summary. A turn with no Signal costs no tokens. The hook stores the last checked line per session under `~/.claude/digests/retro-state/`, so the same lines never fire twice.

| Hook | Where it works | Setup |
|---|---|---|
| `Stop` | Machines where Claude hooks are allowed | Merge `hooks/settings-snippet-retro-auto.json` into `hooks.Stop` in `~/.claude/settings.json`, and replace `/ABSOLUTE/PATH/TO/hkirito`. Needs `python3` and `node`. Test: `bash hooks/tests/retro-auto.test.sh`. |

Review what it changed with `git diff` in hkirito (or in the project), then open a PR through `/kirito-mode pr`.

</details>

<details>
<summary><b>Reply language hook (optional): Vietnamese replies to Vietnamese asks</b></summary>

At the end of each turn, this hook reads the user's last message and the reply written since then. When the message is Vietnamese and the reply is long English prose (code blocks and inline code do not count), it keeps the turn going and asks for the reply in Vietnamese. It makes no model call.

| Hook | Where it works | Setup |
|---|---|---|
| `Stop` | Machines where Claude hooks are allowed | Merge `hooks/settings-snippet-reply-language.json` into `hooks.Stop` in `~/.claude/settings.json`, and replace `/ABSOLUTE/PATH/TO/hkirito`. Needs `python3`. Test: `bash hooks/tests/reply-language.test.sh`. |

</details>

<details>
<summary><b>PR template and required self-review (per project)</b></summary>

```bash
cd /path/to/your-project
mkdir -p .github/workflows
cp ~/hkirito/templates/github/pull_request_template.md .github/
cp ~/hkirito/templates/github/workflows/pr-self-review.yml .github/workflows/
```

Then make **Self-review** a required check in branch protection for the default branch.

```mermaid
sequenceDiagram
    actor Dev
    participant C as Claude Code
    participant GH as GitHub check "Self-review"
    Dev->>C: /pr-review
    C-->>Dev: Self-review block with pr-review sha=HEAD marker
    opt push gate installed
        C->>C: write .claude/.pr-review-passed on Approve
        Note over C: git push blocked until marker == HEAD
    end
    Dev->>GH: push, paste block into PR Self-review section
    GH->>GH: marker sha == PR head?
    alt match
        GH-->>Dev: pass
    else missing or stale (new push)
        GH-->>Dev: fail + label needs-self-review, re-run /pr-review
    end
```

- **Push gate (optional).** Merge `hooks/settings-snippet-push-gate.json` into `hooks.PreToolUse` (with the same path replacement) and add `.claude/.pr-review-passed` to `.gitignore`. It only sees pushes made from Claude Code, so it's not a security boundary.
- Bot PRs (Dependabot) skip the check.
- The default branch is assumed to be `main`. If yours differs, change `origin/main` in step 1 of `skills/pr-review/SKILL.md`. Adjust the template wording and the `<type>(<scope>)` rule to fit your team.

</details>

<details>
<summary><b>pixel-blast: a safety net for risky commands</b></summary>

[`mods/pixel-blast`](mods/pixel-blast/README.md) is a Claude Code mod that holds commands like `rm -rf`, `git reset --hard`, force pushes, and database migrations. Before you decide whether to run one, it shows what the command would touch:

```text
rm -rf build
3 files (492K)

build/app.js      ■■■■■■   392K
build/app.css     ■          88K
build/sub/x.txt   ■           4K

1: proceed   2: cancel
```

See its [README](mods/pixel-blast/README.md) for install steps and limits.

</details>

## What's in the repo

```text
skills/            kirito-mode, tidy, and the vendored and ported skills
agents/            reviewer.md, implementer.md
hooks/             optional commit, push, and stdin gates, subagent rules hook, plus settings snippets
mods/              Claude Code mods (pixel-blast)
templates/         PR template and Self-review workflow to copy into a project
githooks/          optional pre-commit hook
docs/              this repo's own specs and plans
THIRD_PARTY.md     upstream sources and licenses
```

## Credits

Many skills are copied or adapted from [mattpocock/skills](https://github.com/mattpocock/skills) and [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack), both MIT licensed, from [tt-a1i/archify](https://github.com/tt-a1i/archify), Apache-2.0, and from [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill), MIT (`design-taste-frontend`, which also covers redesigns of existing pages; vendored with its network search turned off), and from [Dammyjay93/interface-design](https://github.com/Dammyjay93/interface-design), MIT (`interface-design` for dashboards, admin panels, and app UI, plus `interface-design-review` and `interface-design-deslop`, which the `ui` route runs and you can also type). From [obsidianmd/obsidian-skills](https://github.com/obsidianmd/obsidian-skills), MIT, come `obsidian-markdown`, `obsidian-bases`, and `json-canvas`; from [fastapi/fastapi](https://github.com/fastapi/fastapi), MIT, `fastapi`; from [google/skills](https://github.com/google/skills), Apache-2.0, `bigquery-optimization` (usage tagging removed). Each vendored skill carries a comment naming its upstream repo and commit. See [THIRD_PARTY.md](THIRD_PARTY.md).
