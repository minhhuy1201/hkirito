Spec: [vendor-taste-skill-v2-5](../../specs/vendor-taste-skill-v2-5.md). Decisions: `docs/decisions/vendor-taste-skill-v2-5.md` (none yet).

# 01: Vendor upstream tasteskill 2.5.1 with its license

**What to build:** `design-taste-frontend` is the upstream `skills/taste-skill` folder of taste-skill at commit `952435f6`, all assets included, plus the upstream MIT `LICENSE`. The 2.1.x files that upstream deleted, including `evals/`, are gone. The local Claude picks it up through the existing symlink with no install step.

Upstream: local clone `/Users/huy.dao/github-stuff/taste-skill`, commit `952435f6`, folder `skills/taste-skill`. Take it with `git archive`; do not fetch. The license is the repo-root `LICENSE` at the same commit. Precedent: `docs/plans/sync-upstream-2026-12-07/01-archify-revendor.md`.

After this ticket the photographs and icons scripts can still make network calls. Tickets 02 and 03 block them in the same PR. Do not run those scripts' network subcommands.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** None (can start immediately)

**Model:** sonnet - replaces about 1,630 files, above the haiku limit of 2

**Status:** done

- [x] `diff -r` between upstream `952435f6` `skills/taste-skill` and the vendored folder lists only the added `LICENSE`
- [x] The `LICENSE` text matches the upstream repo-root `LICENSE` at `952435f6`
- [x] `git check-attr kirito-vendored` reports `set` for a file under the vendored folder
- [x] `node --check` passes on every `.mjs` file under the vendored `scripts/`
- [x] `SKILL.md` frontmatter `name` is still `design-taste-frontend`
