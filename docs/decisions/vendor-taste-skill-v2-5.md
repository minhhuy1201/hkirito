# Decisions: vendor-taste-skill-v2-5

## 2026-12-14 - photographs `fetch` still works for frames already on disk

- **Decided by:** user
- **Decision:** `photos.mjs fetch` makes no request for an id whose files already exist in `assets/photos/img`: it copies them, writes `credits.json`, and prints the `<img>` markup. `fetch` stays blocked (notice, exit 1, before any request) for any id that needs a download. `search` stays blocked for all input.
- **Reason:** with `fetch` fully blocked, the bundled-set path loses the file copy, the `credits.json` write, and the markup output, none of which need a network.
- **Changes:** spec Solution item 2 and Implementation Decisions "Photographs script" (`fetch` exits 1 for every id); user story 4 (`fetch` part); ticket 02 criterion 1 for `fetch`. Ticket 05 implements it and runs before ticket 04.

## 2026-12-14 - keep `assets/icons/demo/` as upstream

- **Decided by:** user
- **Decision:** The 929 SVGs under `assets/icons/demo/` and the `demo.html` that loads them stay unchanged. Instructions do not point at them.
- **Reason:** demo files, no network calls.
- **Changes:** none to spec or plan; confirms the "all assets vendored" decision.
