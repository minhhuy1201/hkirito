Spec: [vendor-taste-skill-v2-5](../../specs/vendor-taste-skill-v2-5.md). Decisions: `docs/decisions/vendor-taste-skill-v2-5.md` (none yet).

# 03: Icons script makes no network calls, and the instructions point to client icons or inline SVG

**What to build:** an agent that follows the skill gets icons from the client or draws them as inline SVG. Every icons-script subcommand that would download an icon set (`fetch`/`get`, `scan`, `find`, and any other path that reaches the downloader) prints a notice and exits 1 before any request. The notice names the disabled command and the offline path. A subcommand that runs without a download stays usable; find which ones those are and list them in the hand-back for `THIRD_PARTY.md`. Every instruction in `SKILL.md`, the references, and user-facing hint strings that tells the agent to run an icon download is rewritten to the offline path. Upstream wording stays everywhere else.

Ticket 02 already edited `SKILL.md` and some references; build on its result. Use the same preload test as ticket 02.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 01, 02

**Model:** sonnet - must trace every path to the downloader and add guards

**Status:** todo

- [ ] Under a preload that makes `fetch` exit 9, every download subcommand exits 1 with the notice, never 9
- [ ] Under the same preload, every subcommand listed as offline exits 0 (or with its normal usage error), never 9
- [ ] `grep -rn "icons.mjs"` over the vendored `SKILL.md`, `references/`, and `scripts/` hint strings finds no instruction to run a download subcommand
- [ ] `node --check` passes on every changed script
- [ ] The hand-back lists the offline subcommands and every file changed
