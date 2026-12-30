# Decisions: upstream sync 2026-12-30

## 2026-12-30 - re-vendor archify at v3.5.0 instead of v3.5.1

- **Decided by:** Huy Dao
- **Decision:** tickets 02 and 03 use upstream tag `v3.5.0`. Ticket 01 to 03 ship in one PR.
- **Reason:** `v3.5.1` is not released. The user wants the whole sync applied locally and in a PR now.
- **Changes:** overrides "Start only when the `v3.5.1` tag exists" and every `v3.5.1` target in tickets 02 and 03.
