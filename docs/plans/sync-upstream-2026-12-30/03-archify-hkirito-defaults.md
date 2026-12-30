# 03: Keep hkirito's archify defaults on v3.5.1

**What to build:** nothing archify delivers carries upstream links or credits by default, archify never offers or makes a page unasked, and the docs describe only what this copy can do.

Upstream v3.5 treats `meta.feedback_links` as on unless it is `false`. hkirito treats it as off unless it is `true`. The trial merge on 2026-12-30 found upstream links or credits in more places than v3.4.0:

- the page footer, the Viewer guide credit, and the Explainer colophon
- the metadata of every exported SVG (`renderers/shared/svg-bake.mjs`, `renderers/shared/svg-export.mjs`)
- the Story stage footer, Story SVG, Story HTML, and PPTX document properties (`story/`)
- the `source` field of `.excalidraw` files, in the shared exporter and in the Viewer template. This one ignores `feedback_links`. It is a file-format field that names the producing app: leave it as upstream

Search for `feedback_links`, `feedbackLinks`, and `hasFeedbackFooter` to find every default. Fix the default at its source where one place decides it.

Upstream `SKILL.md` also makes `offer` the Explainer default and adds sections for Code Analysis, PR diagrams, `draft`/`build`, and update notices. All of them stay out of this copy.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 02

**Model:** sonnet - changes defaults in code and docs

**Status:** done

- [x] With `feedback_links` unset, a native HTML page, an Explainer, an exported SVG, a Story stage, a Story SVG, and a PPTX contain no visible upstream link, credit, or generator metadata. Check the PPTX by unzipping it. License notices stay
- [x] With `feedback_links: true`, the page footer and the Explainer links show
- [x] `SKILL.md` stays user-invoked only, the Explainer is on-demand only, and neither it nor `references/` names a removed command, module, or reference file
- [x] The guidance on explicit `row`/`col` grids for new Architecture diagrams and `lane`/`col` for new Workflow diagrams is kept
- [x] No relative link in `SKILL.md` or `references/` is dead
- [x] The archify section of `THIRD_PARTY.md` names the v3.5.1 commit and lists every removal and patch from tickets 02 and 03. It says whether `flow-map` needs a port: for v3.5.0 it did not, because `references/repository-authoring.md` changed mostly in CLI and layout guidance
