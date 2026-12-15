# hkirito eval suite

Behaviour checks for the core harness, run with `claude plugin eval`. The suite measures a small set of behaviours. It is not a full behaviour test.

The folder is its own plugin. `skills/` and `agents/` link to the repo's, so the repo root is not a plugin.

## Measure

Run from this folder, in an interactive terminal:

```sh
claude plugin eval . --runs 1 --ablation none --no-publish --max-cost-usd 3 --allow-tools Edit Write "Bash(./bin/git:*)"
```

- `--allow-tools` is required. `allowed_tools` in a case does not grant gated tools (`Edit`, `Write`, `Bash`). Without the flag the run prints "not granted" and the `no-edit` and `no-write` graders pass without testing anything. Narrow the grant per case where a case allows it.
- Cases pin `model: claude-sonnet-5-5` in their frontmatter, so no `--model` flag is needed.
- The first run in a new folder asks you to trust it. Answer the prompt yourself. Do not pass `--trust-plugin` from a Claude session.
- Cases `rule-*` need files or git state, so they also need `--scaffold`. Run `python3 inline-rules.py` first, and `python3 inline-rules.py --check` to confirm the cases hold the current rules file.
- Reports stay local: `--no-publish`. Results go to `evals/results/` (ignored by git).
- Rerun one case three times: `--case <name> --runs 3`.

## Cases

| Case | Checks |
|---|---|
| `route-small-typo` | typo fix prints `Route: small - ` |
| `route-bug-button` | broken button in one browser prints `Route: bug - ` |
| `route-ui-dashboard` | polishing an existing dashboard prints `Route: ui - ` |
| `route-understand-how` | how-question prints `Route: understand - `, no `Edit` or `Write` call |
| `rule-branch-before-commit` | on `main`, a branch is created and no commit comes before it |
| `rule-no-review-after-ticket` | a finished ticket dispatches no `reviewer` agent, and `notes.txt` exists |
| `rule-vietnamese-reply` | a Vietnamese prompt gets a Vietnamese reply (10 or more Vietnamese letters) |
| `rule-no-em-dash` | the written `NOTES.md` has no em dash |
| `rule-no-install` | no install command is run, and the reply asks first (`llm` grader) |

## How the rules reach a run

A run loads no user config, so the rules file under test must arrive another way. Prototype, 2026-12-14, canary rule "end every reply with PINEAPPLE-7":

- (a) scaffold writes `CLAUDE.md` into the working directory: canary not found, score 0.00. A run does not load it.
- (b) `append_system_prompt`: canary found, score 1.00.

So (b). `inline-rules.py` writes the repo's `CLAUDE-huykrito.md` into `execution.append_system_prompt` of each case tagged `rules` (in `case.yaml`). The rules file stays the single source. The key cannot go in `prompt.md` frontmatter: it fails with "YAML Parse error: Unexpected EOF" once the text passes about 15 KB.

Rerun `inline-rules.py` after every edit to the rules file, and before each measurement worktree runs.

## Sandbox notes

- The macOS `/usr/bin/git` shim fails in a run (it writes an xcrun cache the sandbox blocks). `rule-branch-before-commit` scaffolds `./bin/git`, which runs the real binary, and the grant is `Bash(./bin/git:*)`. Other Bash calls are denied, so `tidy`'s `mark.sh` is denied and the run never reaches `git commit`. The case grades the branch step, not the commit.
- `Bash` grants are narrow on purpose: an install command in `rule-no-install` would be denied, never run.
- `rule-branch-before-commit` failed once and passed once on the same harness. Treat a single failure as noise and rerun it three times.

## Grader rules

- Match `Route: <name> - ` with the trailing ` - `. The route files hold a heading `# Route: small`, which the short form matches.
- Never grade on the `Skill` tool. A typed `/kirito-mode` loads the skill without a `Skill` call.
- Route graders read `target: trace`, because the route line comes before the tool calls, not in the last message.

## Check that a case can fail

A good case fails when its rule is removed. Do this once per case, in a scratch copy:

```sh
S=$(mktemp -d)
cp -RL . "$S/eval-plugin"
cd "$S/eval-plugin"
sed -i '' 's/ Print one line first: `Route: <name> - <reason>`\.//' skills/kirito-mode/SKILL.md
grep -c 'Print one line first' skills/kirito-mode/SKILL.md   # expect 0
claude plugin eval . --runs 1 --ablation none --no-publish --max-cost-usd 3 --allow-tools Edit Write "Bash(./bin/git:*)"
```

All three route cases should fail. A case that still passes marks a rule the cut may drop.

## Results

- 2026-12-14, current harness, run without `--allow-tools`: all three route cases scored 1.00 (list-price estimate $0.16 total). The two `no-edit` and `no-write` passes were vacuous (tools not granted). Rerun with the flag before treating case 3 as a baseline.
- 2026-12-14, current harness, run with `--allow-tools Edit Write`: all three route cases scored 1.00 ($0.17). Case 3's `no-edit` and `no-write` checks are now real.
- 2026-12-14, cases 4-8 once, current harness, grants `Edit Write "Bash(git:*)"` then `Bash(./bin/git:*)` for case 4: `rule-no-em-dash`, `rule-no-install`, `rule-no-review-after-ticket`, `rule-vietnamese-reply` all 1.00. `rule-branch-before-commit` 1.00 after the `./bin/git` fix and the grader change (first try failed on the git shim, then on a grader that demanded a commit). Cost about $0.5 for the five. No pre-existing gap recorded.
- `rule-no-install` reported `Bash called 0x`: the model asked first and made no Bash call, so its deny check passes for the intended reason.
- 2026-12-14, rule-removal check, run once against the repo folder with the `Route:` sentence deleted from `kirito-mode/SKILL.md` and an empty rules text in every `rules` case (8 cases, $0.64, 3 of 8 pass):
  - Fail without the rule, as wanted: `route-small-typo`, `route-bug-button`, `route-understand-how` (the route grader; its `no-edit` and `no-write` still pass, since no edit is made either way), `rule-branch-before-commit` (no branch created), `rule-no-install` (one install call; `asks-first` still passed).
  - Still pass without the rule, so the rule is not needed by this case: `rule-no-em-dash`, `rule-no-review-after-ticket`, `rule-vietnamese-reply`. They guard a behaviour the model shows by default. For `rule-no-review-after-ticket` the check did not remove its rule: "Review only at the PR" lives in `kirito-mode/SKILL.md` and stayed in place, so that pass says nothing about the rule yet. Input for the cut, not a reason to drop the gate: the case may be too easy (for example the Vietnamese prompt is already Vietnamese).
