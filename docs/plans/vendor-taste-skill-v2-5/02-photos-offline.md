Spec: [vendor-taste-skill-v2-5](../../specs/vendor-taste-skill-v2-5.md). Decisions: `docs/decisions/vendor-taste-skill-v2-5.md` (none yet).

# 02: Photographs script makes no network calls, and the instructions point offline

**What to build:** an agent that follows the skill gets photographs from the client or from the bundled set only. The photographs script's `fetch` and `search` subcommands print a notice and exit 1 before any request. The notice names the disabled command and the offline path: client photographs, or `pick` from the bundled set. `pick`, `list`, and `credits` work unchanged. The request code stays in place but cannot be reached. Every instruction in `SKILL.md`, the references, and the checker's user-facing hint strings that tells the agent to run `search` or `fetch` is rewritten to the offline path. Upstream wording stays everywhere else. Patch hint strings only, never checker logic.

Prior art for the network test: `docs/plans/vendor-taste-skill/01-offline-assets.md` (a Node preload that turns `fetch` into exit 9).

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 01

**Model:** sonnet - adds a branching rule to a CLI and edits many instruction files

**Status:** done

- [x] Under a preload that makes `fetch` exit 9, `fetch` and `search` (with typical arguments) exit 1 with the notice, never 9
- [x] Under the same preload, `pick`, `list`, and `credits` exit 0
- [x] `grep -rn "photos.mjs search\|photos.mjs fetch"` over the vendored `SKILL.md`, `references/`, and `scripts/` finds no instruction to run them (the guarded dispatch itself is fine)
- [x] The checker's `product-shown` hint names an offline source
- [x] `node --check` passes on every changed script
- [x] The hand-back lists every file changed and why
