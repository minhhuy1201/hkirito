# hkirito eval suite

Behaviour checks for the core harness, run with `claude plugin eval`. The suite measures a small set of behaviours. It is not a full behaviour test.

The folder is its own plugin. `skills/` and `agents/` link to the repo's, so the repo root is not a plugin.

## Measure

Run from this folder, in an interactive terminal:

```sh
claude plugin eval . --runs 1 --ablation none --no-publish --max-cost-usd 3
```

- Cases pin `model: claude-sonnet-5-5` in their frontmatter, so no `--model` flag is needed.
- The first run in a new folder asks you to trust it. Answer the prompt yourself. Do not pass `--trust-plugin` from a Claude session.
- Cases that need files or git state (added later) also need `--scaffold`.
- Reports stay local: `--no-publish`. Results go to `evals/results/` (ignored by git).
- Rerun one case three times: `--case <name> --runs 3`.

## Cases

| Case | Checks |
|---|---|
| `route-small-typo` | typo fix prints `Route: small - ` |
| `route-bug-button` | broken button in one browser prints `Route: bug - ` |
| `route-understand-how` | how-question prints `Route: understand - `, no `Edit` or `Write` call |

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
claude plugin eval . --runs 1 --ablation none --no-publish --max-cost-usd 3
```

All three route cases should fail. A case that still passes marks a rule the cut may drop.
