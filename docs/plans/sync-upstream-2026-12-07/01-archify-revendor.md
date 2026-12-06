Spec: [sync-upstream-2026-12-07](../../specs/sync-upstream-2026-12-07.md)

# 01: Re-vendor archify v3.3.5 core

**What to build:** `skills/archify` is upstream v3.3.5 without the code-analysis and PR modules, and hkirito's local patches are re-applied. It renders and checks diagrams offline and makes no network call of its own.

Upstream: local clone `/Users/huy.dao/github-stuff/archify`, commit `fb0725dfe`, folder `archify/`. Use `git archive`.

Get the local patch set this way: `diff -ruN <upstream d6b0f71f2 archify/> skills/archify`, excluding `modules`, `pr`, `pr-review.md`, and `update-awareness.md`.

A dry run in planning found:
- 24 of 29 patched files apply cleanly.
- `bin/archify.mjs` fails, because upstream split it into `bin/cli/*.mjs`. Imports into removed dirs are in `bin/archify.mjs`, `bin/finalize.mjs`, and `bin/cli/finalize-command.mjs`.
- `explainer/render.mjs` and `renderers/shared/generated-validators.mjs` each have one failing hunk.

Keep `story/`.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** None (can start immediately)

**Model:** sonnet - many files and patch points, no data migration

**Status:** done

- [ ] `skills/archify` matches upstream `archify/` at `fb0725dfe` except for: no `modules/`, no `pr/`, no rendered example HTML, no `references/pr-review.md` or `references/update-awareness.md`, and the local patches
- [ ] Update check always off: `updatesDisabled()` returns true without reading the environment
- [ ] Remote brand capture returns unavailable, and the CLI, diagnostics, and docs do not point to it
- [ ] `start`, `code-analysis`, and `pr` are gone from the CLI and its help, or they exit with a clear "not in this copy" message
- [ ] The finalize Diagnosis offer is gone, and `doctor` does not fail on the removed modules
- [ ] Package scripts and `THIRD_PARTY_NOTICES.md` name no removed code, and no dead relative link remains
- [ ] `grep -rnE "(\.\./)+(modules|pr)/" skills/archify --include=*.mjs` finds nothing
- [ ] Offline smoke: for each diagram type, render one example JSON with the vendored CLI and run `check` on the output; all pass. `export-svg` runs on one diagram when a local Chrome exists; otherwise note that it was skipped
