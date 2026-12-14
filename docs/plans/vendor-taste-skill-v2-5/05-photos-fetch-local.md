Spec: [vendor-taste-skill-v2-5](../../specs/vendor-taste-skill-v2-5.md). Decisions: `docs/decisions/vendor-taste-skill-v2-5.md` (read the 2026-12-14 entry on `fetch`; it overrides the spec and ticket 02).

# 05: Photographs `fetch` works offline for frames already on disk

**What to build:** `photos.mjs fetch` serves ids whose files already exist in `assets/photos/img` with no request: it copies them to `--out`, writes `credits.json`, and prints the `<img>` markup, as upstream does for those ids. For any id that needs a download, `fetch` prints the existing notice and exits 1 before any request. If one call mixes both kinds, it exits 1 before copying anything. `search` stays blocked for all input. Update the instruction text ticket 02 wrote (`photos.mjs` hints, `SKILL.md`, `references/photos.md`) so it says: use `fetch` for frames marked `local`, otherwise a picsum URL by hand. Patch the guard and wording only; keep upstream code otherwise.

Ticket 02 hand-back notes: `fetchCmd` is unreachable behind `blocked(name)`; the local-copy part of `fetchCmd` is what to reach.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 02

**Model:** sonnet - changes a guard in a CLI where one wrong branch makes a request

**Status:** done

- [ ] Under the preload that makes `fetch` exit 9: `fetch` of a local id exits 0, writes the files and `credits.json`, never 9
- [ ] Under the same preload: `fetch` of an id with no file on disk exits 1 with the notice, never 9; a mixed call exits 1 and copies nothing
- [ ] Under the same preload: `search` exits 1 with the notice; `credits` works on the written `credits.json`
- [ ] No code path reachable for a non-local id calls `fetch(` or any request
- [ ] The instruction text no longer says `fetch` is disabled for local frames; `grep` finds no instruction to run `search` or a download `fetch`
- [ ] `node --check` passes on every changed script
- [ ] The hand-back lists every file changed and why
