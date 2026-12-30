# 01: Render the architecture report with Mermaid strict, and record the reviewed commits

**What to build:** the HTML report of `improve-codebase-architecture` renders its Mermaid diagrams at Mermaid's default security level (strict), as upstream does since mattpocock/skills `7abba51`. `THIRD_PARTY.md` says how far each upstream was reviewed, so the next sync starts from the right commit.

The report template uses no HTML labels and no click handlers, so strict loses nothing. Remove only the `securityLevel` option. Keep the hkirito line in the same file that asks for prose in the user's language.

What `THIRD_PARTY.md` must record, in the style of the existing "Synced at commit" and "Checked at commit" entries:

- mattpocock/skills, synced at `558baad`: the Mermaid change (`7abba51`, copied). Reviewed up to `558baad` and not taken: `implement` calls `tdd` before changing behaviour (`a4351dd`; hkirito has no `implement` skill, and its routes already call `tdd`), the `grilling` stop-after-summary change (`368d722`, reverted upstream in `5f1b898`), the out-of-scope note on a step before the first `grilling` round (`c00d736`), and the docs links (`558baad`).
- cursor/plugins, checked at `af458a9b`: no `pstack/` changes since `3f7f415a`.
- JuliusBrussee/caveman: no edit. The entry already names `95227c7c`, the current upstream commit.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** None (can start immediately)

**Model:** sonnet - chosen by the user; small enough for haiku

**Status:** done

- [x] `grep -rn "securityLevel" skills/improve-codebase-architecture` finds nothing, and `mermaid.initialize` keeps `startOnLoad` and the neutral theme
- [x] The only remaining difference from upstream `HTML-REPORT.md` at `558baad` is the hkirito prose-language line
- [x] `THIRD_PARTY.md` has the two new entries above, and the caveman entry is unchanged
