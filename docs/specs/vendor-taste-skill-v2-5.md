# Spec: re-vendor taste-skill v2.5.1 as `design-taste-frontend`

Status: approved

Decisions after approval: docs/decisions/vendor-taste-skill-v2-5.md

## Problem Statement

hkirito vendors `Leonxlnx/taste-skill` at `12af471f` (tasteskill 2.1.x) as `design-taste-frontend`. Upstream is at `952435f6` (tasteskill 2.5.1). 2.5.0 is a rewrite, not a patch release:

- It replaces the 2.1.x direction-sheet and app-screen pipeline with a company-website pipeline: a starter, a checker, a finish gate, motion, a copy layer, and photographs.
- It deletes or rewrites every file hkirito patched, so the old patch set cannot be re-applied.
- It adds two scripts that make network calls of their own. The photographs script queries and downloads from Wikimedia Commons and picsum.photos. The icons script downloads icon sets from jsDelivr.
- The skill folder grows from 39 files (2.3 MB) to about 1,630 files (39 MB), most of it under `assets/`.

The author wants the maintained version, with hkirito's rule unchanged: the skill's own scripts make no network calls. Because `~/.claude/skills/design-taste-frontend` is a symlink into this repo, the new version reaches the local Claude as soon as the repo holds it.

## Solution

One PR that does the following:

1. Replaces `design-taste-frontend` with upstream `skills/taste-skill` at `952435f6`, all assets included.
2. Blocks the network subcommands with a notice before any request: `fetch` and `search` in the photographs script, and every icon-fetching subcommand in the icons script. The offline subcommands keep working. The upstream code stays in place, for easier syncs.
3. Rewrites every instruction and checker hint that tells the agent to run a blocked subcommand. Photographs come from the client or the bundled set. Icons come from the client or are drawn as inline SVG.
4. Adds the upstream MIT `LICENSE` to the skill folder, and a provenance comment that names the commit and the changes.
5. Rewrites the taste-skill entry in `THIRD_PARTY.md`.

The app-screen pipeline is dropped. The 2.1.x copy stays in git history.

## Flows

### Where does a page get its photographs and icons?

```mermaid
flowchart TD
    agent["Agent builds a page"] --> need{"Needs a photograph or an icon?"}
    need -->|photograph| client{"Client supplied one?"}
    client -->|yes| usePhoto["Use client photograph"]
    client -->|no| pick["Photographs script: pick from bundled set"]
    pick -->|"photo URL + credit"| page["Built page"]
    usePhoto --> page
    need -->|icon| clientIcon{"Client supplied one?"}
    clientIcon -->|yes| useIcon["Use client icon"]
    clientIcon -->|no| svg["Draw inline SVG"]:::new
    useIcon --> page
    svg --> page
    agent -.->|"runs fetch, search, or an icon download"| blocked["Notice + exit 1, no request"]:::new
    blocked -.->|"notice names the offline path"| agent
    page -->|"browser loads fonts and photo URLs"| browser["Viewer's browser"]
    classDef new stroke-width:3px,stroke-dasharray:4 2
```

The skill's scripts never reach the internet. Only the viewer's browser does, when it loads the built page.

## User Stories

1. As the author, I want `design-taste-frontend` on tasteskill 2.5.1, so that I get the maintained pipeline and its fixes: per-page inspection folders, `--root`, font-load warnings, and symlinked installs.
2. As the author, I want the skill folder to match upstream `952435f6` except for the documented changes, so that the next sync is a diff, not a re-audit.
3. As the author, I want all upstream assets vendored, so that no script or reference points at a missing file.
4. As the author, I want photographs script `fetch` and `search` to stop with a notice before any request, so that the skill makes no network call of its own.
5. As the author, I want photographs script `pick`, `list`, and `credits` to keep working from the bundled set, so that pages still get vetted stand-in photographs and correct credits.
6. As the author, I want every icon-fetching subcommand of the icons script to stop with a notice before any request, so that no icon set is downloaded.
7. As the author, I want the icons script's other subcommands to keep working when they need no download, or to stop with the same notice, so that the script never fails with a network error.
8. As the author, I want each notice to say what is disabled and what to do instead, so that the agent recovers without guessing.
9. As the author, I want `SKILL.md` and the references to stop telling the agent to search for or download photographs, so that the agent follows a path that works offline.
10. As the author, I want `SKILL.md` and the references to say icons come from the client or are drawn as inline SVG, so that pages still show real tool icons where the client supplies them.
11. As the author, I want the checker's hints (for example, the hint for a product page with no product shown) to point to offline sources, so that a `FAIL` never tells the agent to run a blocked command.
12. As the author, I want built pages still to load Google Fonts and picsum or Wikimedia photographs in the browser, so that pages look as upstream intends. Browser loads are not the skill's own calls.
13. As the author, I want the upstream MIT `LICENSE` in the skill folder, so that the copy carries its notice.
14. As the author, I want a provenance comment in `SKILL.md` that names `952435f6` and lists the changes, so that a reader sees the copy is modified.
15. As the author, I want `THIRD_PARTY.md` to describe the new commit, the blocked subcommands, the rewritten instructions, and the dropped app-screen pipeline, so that the record matches the code.
16. As the author, I want the vendored files to keep the `kirito-vendored` git attribute, so that the plain-hyphen check skips upstream text.
17. As the author, I want the skill's description to keep triggering for landing pages, company sites, redesigns, and reviews, so that the skill still loads for redesign requests (it replaced `redesign-existing-projects`).
18. As the author, I want the local Claude to use the new version without any install step, so that the symlink is the only deploy.
19. As the author, I want the old 2.1.x files that upstream deleted to be gone, so that no dead script or reference stays behind.

## Implementation Decisions

- **Source.** Local clone of `Leonxlnx/taste-skill`, commit `952435f6`, folder `skills/taste-skill`, taken with `git archive`. No fetch.
- **Replace, not merge.** The skill folder becomes the upstream folder plus the hkirito changes below. Files upstream deleted are removed. This includes the old `evals/`, which 2.5.1 no longer ships.
- **Assets.** All of them are vendored, about 37 MB. They are not trimmed, because scripts and references point into most asset folders.
- **Photographs script.** `fetch` and `search` print a notice and exit 1 before any request. `pick`, `list`, and `credits` are unchanged. The request code stays in place but cannot be reached.
- **Icons script.** Every subcommand that would download (`fetch`/`get`, `scan`, `find`, and any other path that reaches the downloader) prints a notice and exits 1 before any request. A subcommand that runs without a download stays usable. The implementer finds which ones those are and records them in `THIRD_PARTY.md`.
- **Notice text.** Each notice names the disabled command and the offline alternative: client photographs or `photos.mjs pick` for photographs, and client icons or inline SVG for icons.
- **Instructions.** Every mention of a blocked subcommand in `SKILL.md`, `references/`, and the scripts' user-facing hint strings is rewritten to the offline path. The upstream wording stays everywhere else.
- **Browser loads.** Google Fonts links from the starter, and photograph URLs in built pages, are unchanged.
- **Local-only fetches.** Calls to `127.0.0.1` (Chrome DevTools) and to the page under test are not network calls by the skill and stay.
- **License and provenance.** Upstream root `LICENSE` (MIT) goes into the skill folder. `SKILL.md` gets a provenance comment that names `952435f6` and summarizes the changes.
- **Record.** The taste-skill section of `THIRD_PARTY.md` is rewritten for `952435f6`. Earlier history is kept in one line: vendored at `12af471f`, app-screen pipeline dropped with 2.5.0.

## Testing Decisions

- A good test drives a script through its command line and checks exit code and output. It never checks internals.
- **Network seam (prior art: `docs/plans/vendor-taste-skill/01-offline-assets.md`).** Run each blocked subcommand under a Node preload that replaces `fetch` with an immediate `process.exit(9)`. The subcommand exits 1 with the notice, never 9. Run the offline subcommands under the same preload. They exit 0.
- **Network sweep.** Search the vendored scripts for outbound request calls (`fetch(`, `http.get`, `https.request`, and similar). Each hit is either local (`127.0.0.1`, the page under test) or unreachable behind a block. List any other hit in the hand-back.
- **Static.** `node --check` passes on every script.
- **Static.** A grep of `SKILL.md`, `references/`, and the scripts' hint strings finds no instruction to run `photos.mjs search`, `photos.mjs fetch`, or an icon-fetching subcommand.
- **Offline smoke.** Build a sample page with the starter and run the checker and the finish gate on it with a local Chrome, under the fetch preload where the script allows it. The tools run. A `FAIL` about page content is fine. A crash or a network error is not. Skip with a note when no Chrome is found.
- **Diff check.** `diff -r` between upstream `952435f6` and the vendored folder lists only the documented changes and the added `LICENSE`.

## Out of Scope

- The 2.1.x app-screen pipeline (dashboards, admin, settings). The author decided on 2026-12-14 to drop it rather than keep it as a separate skill. It stays in git history.
- Bundling icon sets into the repo so the icons script works offline. Decided by the author on 2026-12-14: icons come from the client or inline SVG.
- An exception to the no-network rule for jsDelivr. Decided by the author on 2026-12-14.
- Trimming assets. Decided by the author on 2026-12-14: vendor them all.
- Changes to what built pages load in the browser.
- Plugin manifests, `install.sh`, sponsors, and tests outside the upstream skill folder.

## Further Notes

- Node 22+ and a local Chrome, Edge, or Chromium are still required. `ffmpeg` is optional for photograph crops.
- The checker script alone is about 11,500 lines. Patch hint strings, not logic.
- The photographs script's User-Agent names the upstream repo. It is unreachable once requests are blocked, so it stays as upstream.
