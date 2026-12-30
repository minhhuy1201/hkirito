# Third-party notices

Skills and output styles in this repo are copied from, or adapted from, the projects below. `mattpocock/skills`, `cursor/plugins`, and the `skills/` folder of `JuliusBrussee/caveman` before 3.0.0 are MIT licensed (caveman 3.0.0+ is Apache-2.0; hkirito takes only ideas from it); `tt-a1i/archify` is Apache-2.0; `Leonxlnx/taste-skill`, `Dammyjay93/interface-design`, `obsidianmd/obsidian-skills`, and `fastapi/fastapi` are MIT; `google/skills` is Apache-2.0. Each copied `SKILL.md` or output style carries a provenance comment naming its source and commit.

## mattpocock/skills

- Source: https://github.com/mattpocock/skills, commit `49dd158`
- Copyright (c) 2026 Matt Pocock
- Used in: `grilling`, `grill-with-docs`, `domain-modeling`, `tdd`, `codebase-design`, `diagnosing-bugs`, `prototype`, `improve-codebase-architecture`, `retro`, `handoff`, `writing-for-agents`, `to-spec` (adapted), `to-tickets` (adapted), `learn` (renamed from `teach`)
- `grilling` is modified: the design tree is rooted in the user's stated goal, side branches go in a non-blocking **Side ideas** list, and a reference the user gave counts as a fact. A future upstream sync keeps these lines
- `retro` is adapted from mattpocock `retro` plus pstack `reflect` (see the pstack section): rewritten with an extractor script, shared routing rules, and an approval step
- Added at commit `5beb35b`: `wait-what`, `to-questionnaire`, `wizard`, `research` (copied), `wayfinder` (adapted: map and tickets are files, no issue tracker), and the two review axes plus the smell baseline in `review-loop` (adapted from `code-review`)
- Synced at commit `7739eae`: the fresh-context line in `grilling`, `research`, `improve-codebase-architecture`, `codebase-design`; plus the idea from `implement-spec` at `a496f55` (a fresh implementer per ticket) in the `feature` route's delegate mode
- Synced at commit `2b7ab8c`: the bold-terms rule and example in `domain-modeling/GLOSSARY-FORMAT.md` (copied)
- Synced at commit `fe3b143`: the "When a decision changes" section of `domain-modeling/ADR-FORMAT.md`, which also drops the optional Status frontmatter (copied). Reviewed up to `fe3b143` and not taken: the optional Parent section in `to-tickets` (hkirito tickets are files with no parent issue), commit-before-review in `implement` (hkirito reviews only at the PR), the sub-issue frontier query in `setup-matt-pocock-skills`, and the in-progress `perfect-docs`
- Synced at commit `3e16bfa`: the dated, may-be-stale opening in `handoff`; `grilling` no longer asks the rest of the frontier while sub-agents are still exploring (the "don't block" clause is removed); `improve-codebase-architecture` loads `grilling` and `domain-modeling` together; `prototype` and `wayfinder` defer to the branch files and the `prototype` skill instead of summarizing them; the `tput` fallbacks in `wizard/template.sh`; and the orphaned `GLOSSARY-FORMAT.md` removed from `learn` (all copied). Reviewed up to `3e16bfa` and not taken: the uncommitted-work diff in `code-review` (`review-loop` reviews committed tree snapshots), the delegate-everything, PR-body rewrite, and review-report comments in `implement-spec` (the `pr` route and `review-loop` own those), the spec fetch in `implement`, the `setup-matt-pocock-skills` and `ask-matt` changes, the retro wording tweak, and the bounded-context link in `domain-modeling`
- Synced at commit `dc4eb4d`: the mock drift anti-pattern in `tdd` (`5bcbaba`) and "every fact looked up" in the done condition of `grilling` (`1fffdf0`) (both copied). Reviewed up to `dc4eb4d` and not taken: the Decisions-so-far wording in `wayfinder` (`8497ce4`; the file-based step in hkirito already says the same), the commit-an-ADR-with-its-code rule in `domain-modeling` (`acb2bcf`, reverted upstream in `de544d8`), and the `ask-matt`, `setup-matt-pocock-skills`, and in-progress `setup-ts-deep-modules` changes
- Synced at commit `0cf239c`: "only cite URLs you have opened this session" in `learn` (`6227b3e`), and `improve-codebase-architecture` names the `codebase-design` skill instead of a slash command (`257dd28`) (both copied). Reviewed up to `0cf239c` and not taken: the dropped 400-word cap in `code-review` (`665a2d0`; `review-loop` has no cap), the session-commits wording in `implement` (`830563b`; hkirito has no such skill), the in-progress `chief-of-staff` renamed to `ea` (`4cf254e`; overlaps delegate mode, `retro`, and auto memory), the removed `setup-pre-commit`, and the `setup-matt-pocock-skills` change
- Synced at commit `688f28b`: `wizard/template.sh` asks again for a saved `.env` value it cannot decode instead of wiping it (`349eb10`), and "Qualify generic nouns" in `domain-modeling` (`9ea1c1c`) (both copied); `wayfinder` research tickets always block a grilling ticket (`58a9c78`), and its map is not done until Not yet specified is empty (`61703f8`) (both merged by hand into the file-based version). Reviewed up to `688f28b` and not taken: the GitLab template change in `setup-matt-pocock-skills` (`6634aff`) and the docs links (`688f28b`)
- Synced at commit `558baad`: `improve-codebase-architecture` renders its report's Mermaid diagrams at the default security level, strict (`7abba51`, copied). Reviewed up to `558baad` and not taken: `implement` calls `tdd` before changing behaviour (`a4351dd`; hkirito has no `implement` skill, and its routes already call `tdd`), the `grilling` stop-after-summary change (`368d722`, reverted upstream in `5f1b898`), the out-of-scope note on a step before the first `grilling` round (`c00d736`), and the docs links (`558baad`)

## cursor/plugins, pstack

- Source: https://github.com/cursor/plugins/tree/main/pstack, commit `101b274`
- Copyright (c) 2026 Lauren Tan
- Ideas from the `poteto-mode` playbooks (refuted hypotheses are reverted, subtract before adding, reader load as the refactor test, run it before you ask) live in the `bug` and `refactor` routes and the router's rules.
- Used in: `retro` (flow adapted from `reflect`, together with mattpocock `retro`), `unslop` (copied), `reframe` (copied at commit `b7b93c36`, with one provenance comment), `how`, `why`, `explain` (renamed from `teach`), `architect` (ported to run inline, without the multi-model arena), and the comment keep-list in `tidy`
- Added at commit `9580c23`: `sharpen`, `correct`, `statechart` (with its scripts and tests), `create-formal-verification-skill`, `maintain-formal-verification-skill` (all copied), `blast-radius` (ported to run inline, without the multi-model arena), `interrogate` (ported, then re-ported at `ab1f702`, see below), `show-me-your-work` (ported: no transcript audit, one fresh `reviewer` for the independent review)
- Re-ported at commit `ab1f702`: `interrogate` (one fresh worktree adversary, findings proven by a run, references removed)
- Idea from `93b916d4`: offer to encode constraint comments as a type, assert, test, or lint rule (`no-comments`) in `tidy`
- Synced at commit `bf0c7cd8`: `sharpen` (its last line now asks for prototypes of choices an experiment can settle)
- `statechart` stays at `9580c23`. Upstream later ported its scripts to TypeScript (`34b1b7c9`), fixed them (`bf0c7cd8`, `0b46ec39`), added a Lean 4 mode (`4d5593ed`), and tightened its prose (`eb55343a`); none of that is synced. Other pstack changes reviewed up to `aa9d1dfe`; not taken there: the eval playbook controls (they rely on the multi-model `arena` skill hkirito does not have)
- Ideas from `ab1f702`: restate the goal (`poteto-mode`) in `kirito-mode`, must-fix needs evidence (Autopilot playbooks) in `review-loop`, write the decision before measuring (`principle-explain-the-number`) in the `bug` route
- Ported at commit `aa9d1dfe`: `no-prose` (MIT), rewritten in own words with `principle-encode-lessons-in-structure`. Steps 1, 2, and 4 are kept; step 2 defers to `correct` for the level order. The blinded multi-model ablation (step 3) is replaced by one paragraph on a same-model with/without check graded by tests, because hkirito has no `arena` skill.
- Checked at commit `3f7f415a`: no `pstack/` changes since `aa9d1dfe`.
- Checked at commit `af458a9b`: no `pstack/` changes since `3f7f415a`.

## tt-a1i/archify

- Source: https://github.com/tt-a1i/archify, commit `e34325a05` (v3.5.0) for the vendored `archify` package; `flow-map` was ported at commit `a4065941`
- Copyright (c) 2026 tt-a1i (Archify)
- Copyright (c) 2025 Cocoon AI
- License: Apache-2.0, full text in `skills/flow-map/LICENSE`
- Used in: `flow-map` (ported). The method only: its Type router and Mermaid input (`archify/SKILL.md`), `references/repository-authoring.md`, and the Composition and meaning and Dataflow lineage parts of `references/authoring-defaults.md`, condensed and rewritten for Mermaid output. No code, schema, example, viewer, or CLI was taken. The UI journey view is an hkirito addition. Later additions from commit `d6b0f71f2` (v3.3.2), `references/repository-authoring.md` only, restated in `flow-map`'s own words: evidence rules for dispatcher branches, round trips, state transitions, and fallback conditions, and the "Check the reader's answer" step. From commit `50e924bcf` (v3.4.0), same file, also restated: tracing an update back from its recipient, following one identifier end to end, state after a rejection or failed write, and in-process queues. No `authoring-defaults` notes were ported.
- Used in: `archify` (vendored). The `archify/` package copied at commit `50e924bcf` (v3.4.0), with its own `LICENSE`, `NOTICE`, and `THIRD_PARTY_NOTICES.md`. Changes: the update check is always off (`scripts/check-update.mjs`, `bin/delivery-update.mjs`; `bin/update-notice.mjs` and `scripts/update-contract.mjs` are untouched and unreachable), remote brand capture returns unavailable and the CLI and diagnostics no longer point to it (`renderers/shared/brand-marks.mjs`, `bin/cli/maintenance-commands.mjs`, `bin/cli/runtime.mjs`, `references/brand-marks.md`, `references/authoring-defaults.md`, `schemas/README.md`, `brand-marks/README.md`), `references/update-awareness.md` and the rendered demo HTML under `examples/` are removed, and `SKILL.md` is user-invoked only, with the update notice and the proactive and always-on explainer modes removed (also in `references/explainer-authoring.md` and `references/delivery-contract.md`). The Explainer is on-demand only. The page footer with feedback and star links is off unless `meta.feedback_links` is `true` (`renderers/shared/cli.mjs`, `explainer/render.mjs`, `schemas/*.schema.json`, `renderers/shared/generated-validators.mjs`, `schemas/README.md`), and always off in the story stage (`story/story-stage-html.mjs`). The update-notice code (`bin/update-notice.mjs`) is kept and inert.
- Synced at commit `fb0725dfe` (v3.3.5): re-vendored without `modules/` (code analysis) and `pr/` (PR workflow), keeping `story/`. The `start`, `code-analysis`, and `pr` commands (`bin/archify.mjs`, `bin/cli/runtime.mjs`), the finalize Diagnosis offer (`bin/cli/finalize-command.mjs`) and its section in `references/delivery-contract.md`, the `start`/`code-analysis`/`test:code-analysis` package scripts, other references, and their `THIRD_PARTY_NOTICES.md` entries are removed, and the viewer's Code Analysis button is off (`diagramButton: false` in `renderers/shared/cli.mjs`). The update-check and brand-capture patches above are re-applied. The dormant Code Analysis dialog markup in `assets/template.html` and `locales/*.json`, and `schemas/pr-pack.schema.json` with its example `examples/checkout-ledger.pr-pack.json`, are left as upstream. `flow-map` needs no port from v3.3.4 or v3.3.5: `references/repository-authoring.md` is unchanged since `d6b0f71f2`. The v3.3.4 Explainer default `offer` is not taken: the Explainer stays on-demand.
- Checked at commit `3383334ae`: no `archify/` changes since v3.3.5 (no newer tag; later commits touch only the website, docs, README, tests, and `archify-pr/`). Nothing to sync, and `flow-map` needs no port.
- Synced at commit `50e924bcf` (v3.4.0): re-vendored with every patch above re-applied (the removed commands now live in `bin/cli/dispatch.mjs`). Also removed: the `draft`/`build` investigation engine (`bin/investigation/`, `bin/cli/investigation-command.mjs`, `inspect --question/--session`, `references/repository-manual.md`, and its sections in `SKILL.md`, `references/repository-authoring.md`, and `references/authoring-defaults.md`), because it imports `modules/code-analysis` and writes an index to `~/.cache/archify`; `guide --draft` stays. The GitHub star link in the Viewer guide is removed (`assets/template.html`); its CSS and `locales/*.json` strings are left unused. The Archify brand link in the Explainer colophon shows only when `meta.feedback_links` is `true` (`explainer/render.mjs`). Direct Edit, the new presets, and the Excalidraw export keep upstream defaults. Reviewed up to `bca5338f`: no `archify/` changes after v3.4.0.
- Synced at commit `e34325a05` (v3.5.0): re-vendored with every patch above re-applied. Also not vendored: the MCP server (`mcp/`, the `mcp` command), the `changes` command (`bin/cli/changes-command.mjs`), and the files only removed code imports (`renderers/core/index.mjs`, `shared/github-artifacts.mjs`, `shared/markdown.mjs`), with their `doctor` entries and help lines, and the `pr-pack` row in `schemas/README.md`. `inspect` accepts every diagram type again, as in v3.4.0 (upstream limits it to Architecture). Upstream v3.5 treats `meta.feedback_links` as on unless it is `false`; here it stays off unless it is `true`, now also for the SVG generator metadata (`renderers/shared/svg-bake.mjs`), Story SVG, Story stage, Story HTML, and PPTX document properties (`story/`), and the `Archify` wording in the Explainer title, Story stage title, and Story Studio header (`explainer/render.mjs`, `story/`). The Viewer guide credit stays removed. Also removed: the HTML `generator` meta tag, the product name in the default SVG `<desc>` and in the editorial and Share Card badges (all `locales/*.json`), the `ARCHIFY` eyebrow and title fallbacks in Story, and the PPTX theme names. The Story stage now receives `feedback_links`. Left as upstream: the `source` field of `.excalidraw` files and the names inside exported video containers. Upstream dropped the Viewer Route and Lens buttons and the node index; accepted. `flow-map` needs no port: `references/repository-authoring.md` changed mostly in CLI and layout guidance.

## JuliusBrussee/caveman

- Source: https://github.com/JuliusBrussee/caveman, commit `010a8bb`, file `skills/caveman/SKILL.md`; ideas reviewed up to commit `95227c7c` (5.1.0; nothing new under `skills/` since `e74a11cc`)
- Copyright (c) 2026 Julius Brussee
- License: MIT for `skills/` up to 2.x (upstream `LICENSING.md`, kept as `LICENSE-MIT`). From 3.0.0 (`36ccf7d3`) the whole repo is Apache-2.0. hkirito copies text only from the MIT base `010a8bb`; the rest of that repo is not used
- Used in: `output-styles/caveman.md` (adapted: always on as an output style, Boundaries extended to docs and PRs, punctuation fixes). Later ideas written in hkirito's own words, no upstream text copied. From MIT commits: full sentences when asking the user (`456e285d`), smallest useful patch instead of whole files (`ebedb2c4`). From Apache-2.0 commits (3.0.0 and later): bounded status lines on long tool runs (`22ef1a40`), keep existing comments (`b62e31b9`), three voices replacing six levels and the pre-send check (`b2a56f18`), the `ultracave` and `megacave` alias names (`b2a56f18`, `a098adfa`). The `caveman` and `caveman-commit` skills stay external.

## Leonxlnx/taste-skill

- Source: https://github.com/Leonxlnx/taste-skill, commit `952435f6` (tasteskill 2.5.1), folder `skills/taste-skill`
- Copyright (c) 2026 Leonxlnx
- License: MIT, full text in `skills/design-taste-frontend/LICENSE`
- Used in: `design-taste-frontend` (vendored, all upstream assets kept). It replaces the retired `redesign-existing-projects` skill (upstream `skills/redesign-skill`, last full version at `e04409a4`, retired at `f6831c5d`); redesigns follow its "Redesign, restyle or review" route. Its scripts need Node 22+ and a local Chrome, Edge, or Chromium.
- Rule: the skill's own scripts make no network calls. Every subcommand that would reach the internet stops with a notice, before any request, naming the offline path (client files, `photos.mjs pick`, or inline SVG). The upstream request code stays in place, unreachable, for easier syncs.
- `scripts/photos.mjs`: `search` is blocked for all input (notice, exit 1). `fetch` makes no request for an id whose files already exist in `assets/photos/img` (frames marked `local`): it copies them, writes `credits.json`, and prints the `<img>`. For any id that needs a download it prints the notice and exits 1 before any request, and a call that mixes both kinds exits 1 before copying anything. `pick`, `list`, and `credits` are unchanged.
- `scripts/icons.mjs`: `apps` and `list` run, from the local `assets/icons/index.json`. `fetch`, `get`, `scan`, `find`, `check`, and `measure` are blocked (notice, exit 1); the downloader itself also throws before any request. Icons come from the client or are drawn as inline SVG.
- Rewritten instructions and hint strings (text only, no logic): everything that told the agent to run `photos.mjs search`, a download `photos.mjs fetch`, or an icon download now points to client files, `photos.mjs pick`, `photos.mjs fetch` for `local` frames, or inline SVG. Changed files besides `scripts/photos.mjs` and `scripts/icons.mjs`:
  - `SKILL.md` (also carries the provenance comment) and `LICENSE` (added)
  - `scripts/consistency.mjs` (the `product-shown` hint)
  - `references/`: `cards.md`, `diagrams.md`, `effects-objects.md`, `effects-usage.md`, `icons.md`, `layout-v4.md`, `photos.md`, `sections-library.md`, `sections.md`, `system.md`
  - `assets/layout/`: `deal.mjs`, `heroes.json`
  - `assets/diagrams/`: `demo.html`, `diagram.js`, `lab.html`, `mount.js`, `presets.json`
  - `assets/objects/photo-kit/README.md`
  - `assets/ui/`: `base.css`, `index.json`, and `meta.json` of `apps`, `diff-review`, `files`, `integrations`, `pipeline-board`
  - `assets/components/fx-logos/meta.json`, `assets/icons/icon.css`, `assets/starter.html`
- Kept as upstream: `assets/icons/demo/` (929 SVGs and `demo.html`, no network calls; no instruction points to them), the photograph library, and all other assets.
- Browser loads still allowed: the starter's Google Fonts links and the photograph URLs in built pages (picsum.photos, Wikimedia Commons) are loaded by the viewer's browser, including the checker's Chrome. They are not calls by the skill's scripts. The scripts' own `fetch` calls target `127.0.0.1` (Chrome DevTools) or the page under test.
- History: vendored at `12af471f` (2.1.x). tasteskill 2.5.0 replaced the direction-sheet and app-screen pipeline, so that pipeline (dashboards, admin, settings) is dropped; the 2.1.x copy stays in git history. Files upstream deleted, including the old `evals/`, are removed.

## Dammyjay93/interface-design

- Source: https://github.com/Dammyjay93/interface-design, commit `2f9be320` (plugin version 2026.6.20.1332)
- Copyright (c) 2026 Damola Akinleye
- License: MIT, full text in `LICENSE` inside each of the three skill folders
- Used in: `interface-design` (from `.claude/skills/interface-design/SKILL.md`), `interface-design-review` (from `.claude/commands/design-review.md`), `interface-design-deslop` (from `.claude/commands/design-deslop.md`). Upstream ships the two commands as plugin commands named `interface-design:design-review` and `interface-design:design-deslop`; a skill name cannot hold a colon, so both became skills under new names. Unlike the upstream commands, both are model-invocable, so the `kirito-mode` `ui` route can run them; the user can still type them.
- Changed text: the `name` in the two command skills, every `/interface-design:design-review` and `/interface-design:design-deslop` reference renamed to `/interface-design-review` and `/interface-design-deslop`, and the provenance comment in each `SKILL.md`. Everything else is upstream text, em dashes included.
- Not copied: `.claude/skills/interface-design/agents/openai.yaml` (Codex only), `reference/` (no instruction points to it), `website/`, the plugin manifests, and the version-bump git hook.
- No scripts and no network calls. The skill writes `.interface-design/system.md` in the project only after the user agrees to save.

## obsidianmd/obsidian-skills

- Source: https://github.com/obsidianmd/obsidian-skills, commit `43d0e1fa`
- Copyright (c) 2026 Steph Ango (@kepano)
- License: MIT, full text in `LICENSE` inside each of the three skill folders
- Used in: `obsidian-markdown`, `obsidian-bases`, `json-canvas` (from `plugins/obsidian/skills/`). Only the provenance comment in each `SKILL.md` is added; everything else is upstream text.
- Not copied: `obsidian-cli` (needs the running desktop app), `obsidian-headless` (needs a Sync or Publish subscription), `defuddle` and `knap` (each needs a global npm package), and the plugin manifests. `obsidian-markdown` still names the `obsidian-cli` skill in one sentence.
- No scripts and no network calls. Link these three into an Obsidian vault's `.claude/skills/`, not into `~/.claude/skills/`, so their descriptions stay out of code repos.

## fastapi/fastapi

- Source: https://github.com/fastapi/fastapi, commit `fa942656`
- Copyright (c) 2018 Sebastián Ramírez
- License: MIT, full text in `skills/fastapi/LICENSE`
- Used in: `fastapi` (from `fastapi/.agents/skills/fastapi/`)
- Removed: `references/fastapi-cloud.md` and the bullet that points to it (it suggests a hosted product and its plugin). The provenance comment is added. Everything else is upstream text.
- No scripts and no network calls.

## google/skills

- Source: https://github.com/google/skills, commit `a971ccc4` (skill version 1.1.3)
- License: Apache-2.0, full text in `skills/bigquery-optimization/LICENSE`. Upstream ships no NOTICE file.
- Used in: `bigquery-optimization` (from `skills/cloud/bigquery-optimization/`)
- Removed: `references/attribution.md` and the Usage Attribution section, which tagged every `gcloud` command and HTTP request with the skill name (upstream allows this opt-out), and the step that installs companion skills with `npx`. The dead link to `bigquery-observability` is now plain text. The provenance comment is added. All changes are in `SKILL.md`; the other references are upstream text.
- Not copied: the companion skills `bigquery-observability` and `bigquery-troubleshooting`. The skill names them and works without them.
- No scripts. Its examples run `gcloud` and `bq` on the user's own project, and it asks for confirmation before any change.

## MIT License text

```
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
