Spec: [vendor-taste-skill-v2-5](../../specs/vendor-taste-skill-v2-5.md). Decisions: `docs/decisions/vendor-taste-skill-v2-5.md` (none yet).

# 04: Verify the whole copy offline and record provenance

**What to build:** the vendored skill is proven to make no network calls of its own and to run end to end offline, and the record matches the code. `SKILL.md` gets a provenance comment that names `Leonxlnx/taste-skill@952435f6 skills/taste-skill (MIT)` and lists the changes (follow the shape of the current provenance comment). The taste-skill section of `THIRD_PARTY.md` is rewritten for `952435f6`: the blocked subcommands, the offline icon subcommands from ticket 03, the rewritten instructions, the dropped app-screen pipeline, the retired `redesign-existing-projects` mapping, browser loads still allowed, and one line of history (vendored at `12af471f`). Remove the now-stale "Reviewed up to `952435f6` and not taken" line. Fix anything the checks below expose, inside the vendored folder only.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 02, 03

**Model:** sonnet - the smoke run may expose failures that need fixing

**Status:** done

- [x] Network sweep: every outbound request call (`fetch(`, `http.get`, `https.request`, and similar) in the vendored `scripts/` is local (`127.0.0.1`, the page under test) or unreachable behind a block; the hand-back lists each hit and its class
- [x] `diff -r` against upstream `952435f6` lists only `LICENSE` and files tickets 02, 03, and 04 changed, and each is named in `THIRD_PARTY.md` or the provenance comment
- [x] Offline smoke: build a sample page with the starter, then run the checker and the finish gate on it with a local Chrome; they run without a crash or a network error (content `FAIL`s are fine). Skip with a note when no Chrome is found
- [x] `node --check` passes on every script
- [x] No em dash in added lines of `THIRD_PARTY.md`
