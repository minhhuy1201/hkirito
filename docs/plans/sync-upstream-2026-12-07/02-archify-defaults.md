Spec: [sync-upstream-2026-12-07](../../specs/sync-upstream-2026-12-07.md)

# 02: archify - keep the Explainer on-demand after v3.3.4/v3.3.5

**What to build:** the vendored archify never makes or offers a page unasked, and it carries no upstream footer by default.

Upstream v3.3.4 made `offer` the Explainer default. It also added an "offer" reply sentence and `proactive` and `always-on` opt-ins.

Upstream v3.3.5 polls an update manifest from `archify.si`. Within the package, that only reaches `bin/update-notice.mjs` and `scripts/update-contract.mjs`.

Do not install, fetch, or run any package or tool not already in the project (uvx, pipx, pip install, npx -y, npm i, brew install...). If you need one, stop and report the exact command and why.

**Blocked by:** 01

**Model:** sonnet - changes defaults in code and docs

**Status:** done

- [ ] `SKILL.md` stays user-invoked only and describes the Explainer as made only when asked: no `offer` sentence, no `proactive` or `always-on` modes, no update-notice instructions. `references/explainer-authoring.md` and `references/delivery-contract.md` agree
- [ ] Wherever the code sets an Explainer mode default, it is on-demand
- [ ] A rendered diagram, Explainer, or story stage has no Star or Feedback footer unless `meta.feedback_links` is `true`
- [ ] No code path fetches `archify.si` while updates are disabled
- [ ] The archify section of `THIRD_PARTY.md` names `fb0725dfe` (v3.3.5) and lists every local change from tickets 01 and 02. It notes that `flow-map` needs no port, because `references/repository-authoring.md` is unchanged since `d6b0f71f2`
