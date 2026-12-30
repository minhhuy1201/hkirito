# 02: Re-vendor the archify core at v3.5.1

**What to build:** `skills/archify` moves from upstream v3.4.0 (`50e924bcf`) to v3.5.1 with the hkirito patches re-applied. It renders and checks every diagram type offline, accepts diagram JSON written for v3.4.0, and makes no network call of its own.

Start only when the `v3.5.1` tag exists in the local clone `/Users/huy.dao/github-stuff/archify` (`git tag -l v3.5.1`). If it does not, stop and tell the user. The facts below come from a trial merge against v3.5.0 on 2026-12-30: re-check them against v3.5.1.

**How to merge.** Do a three-way merge in a throwaway repo in the scratchpad: base is upstream `archify/` at `50e924bcf`, ours is `skills/archify`, theirs is upstream `archify/` at `v3.5.1`. Use `git archive` to get the upstream trees. Files under `modules/`, `pr/`, and `bin/investigation/`, plus `bin/cli/investigation-command.mjs`, `references/pr-review.md`, `references/repository-manual.md`, and `references/update-awareness.md`, stay deleted.

Content conflicts in files hkirito keeps (13 against v3.5.0): `SKILL.md`, `THIRD_PARTY_NOTICES.md`, `assets/template.html`, `bin/cli/dispatch.mjs`, `bin/cli/runtime.mjs`, `explainer/render.mjs`, `renderers/shared/generated-validators.mjs`, `story/story-stage-html.mjs`, and in `references/`: `authoring-defaults.md`, `brand-marks.md`, `delivery-contract.md`, `explainer-authoring.md`, `repository-authoring.md`. In `template.html` most of the conflict is upstream's whitespace compaction: take the upstream side, then re-apply the hkirito patch.

New in v3.5 and not vendored:

- the MCP server (`mcp/` and the `mcp` command): nothing in hkirito needs it, and it calls Code Analysis
- the `changes` command (`bin/cli/changes-command.mjs`): it imports `pr/preflight.mjs`

`doctor` in `bin/archify.mjs` lists both, so drop those entries too. Kept code that still imports removed folders in v3.5.0: `bin/cli/dispatch.mjs`, `bin/finalize.mjs` (two places, the Code Analysis offer), and `bin/cli/finalize-command.mjs`. Remove any new shared file that only the removed code uses.

The upstream viewer drops the Route and Lens buttons and the node index. Accept that. Branding, Explainer defaults, and the wording of `SKILL.md` belong to ticket 03, but leave no conflict marker in any file.

The existing patches are listed in the archify section of `THIRD_PARTY.md`.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** the upstream release of archify v3.5.1

**Model:** sonnet - many files and patch points, no data migration

**Status:** todo

- [ ] `skills/archify` matches upstream `archify/` at `v3.5.1` except for the removed parts named above, the other removals listed in `THIRD_PARTY.md`, and the hkirito patches
- [ ] The update check is always off without reading the environment, and remote brand capture returns unavailable
- [ ] `start`, `code-analysis`, `pr`, `draft`, `build`, `changes`, and `mcp` exit with "Unknown command" and are absent from the CLI help; `guide --draft` and `inspect <type> <input.json>` still work
- [ ] No kept module imports a removed file, no conflict marker remains, every `.mjs` passes `node --check`, and `doctor` passes
- [ ] Every example renders and passes `check`, including the new `deployment-grid` example, which v3.4.0 rejects
- [ ] The example JSON files from the current v3.4.0 copy still render with the new CLI
- [ ] One example of each type passes `finalize` with a real local browser
