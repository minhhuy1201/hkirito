# Decision log: kirito-mode

Spec: [docs/specs/kirito-mode.md](../specs/kirito-mode.md). The newest entry wins, then the spec.

## 2026-12-15 - add a ui route for existing app UI

- **Decided by:** user
- **Decision:** `/kirito-mode` has a seventh route, `ui`, for improving how existing app UI looks and feels with no new behaviour. It runs `interface-design` (direction, then build), `interface-design-review` (report only, when existing screens change), and `interface-design-deslop` on the diff, then the usual Finish. `interface-design-review` and `interface-design-deslop` are model-invocable so the route can run them. `small` keeps one known UI tweak.
- **Reason:** No route fit visual improvement of existing UI: `feature` is for new behaviour, `refactor` uses `codebase-design` and keeps tests unchanged, `small` is 1-2 files. A skill with `disable-model-invocation: true` cannot be run by the router, so the flag was dropped from both skills.
- **Changes:** spec Implementation decisions "Routes:" line, which now also includes `ui`; the route table in `docs/plans/kirito-mode.md` that the spec calls the contract (new `ui` row; `small` narrowed to one known UI tweak).
