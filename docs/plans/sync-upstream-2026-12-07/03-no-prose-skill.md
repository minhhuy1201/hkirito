Spec: [sync-upstream-2026-12-07](../../specs/sync-upstream-2026-12-07.md)

# 03: Light /no-prose skill

**What to build:** a user-invoked `/no-prose` that audits agent-facing prose, turns enforceable rules into checks, and prunes the rest.

Source: `/Users/huy.dao/github-stuff/plugins/pstack/skills/no-prose/SKILL.md` at `aa9d1dfe`, plus `principle-encode-lessons-in-structure`. Port steps 1, 2, and 4 in hkirito's own words.

- **Step 2** defers to `skills/correct`'s level order (architecture, types, lint, test, docs last) instead of restating it.
- **Step 3**, the blinded multi-model ablation, needs pstack's `arena` skill. Replace it with one paragraph: to measure surviving prose, run same-model subagents with and without the text on one real task, and grade with tests.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** None (can start immediately)

**Model:** sonnet - one new prose skill

**Status:** done

- [ ] `skills/no-prose/SKILL.md` has `name: no-prose`, `disable-model-invocation: true`, and the provenance comment `ported from cursor/plugins pstack@aa9d1dfe (MIT)`
- [ ] It classifies each claim (restates code, enforceable, judgment) and records bytes before and after
- [ ] It requires each new check to fail on a real violation before the prose goes, and never deletes an operational or security rule without enforcing code
- [ ] It shrinks always-on files and moves task-specific judgment to on-demand skills
- [ ] It reports, prunes by a rule written in advance, and turns recurring failures into checks
- [ ] `THIRD_PARTY.md` (pstack section) and the README skills table list it
