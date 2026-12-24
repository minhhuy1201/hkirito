# Spec: sync archify v3.4.0, mattpocock skills 688f28b, and flow-map trace rules

Status: approved

## Problem Statement

hkirito vendors archify at v3.3.5 (`fb0725dfe`). Upstream is at v3.4.0 (`50e924bcf`), with a new automatic layout, better contrast, more icons, and `.pptx` and `.excalidraw` export. Upstream also added a `draft`/`build` investigation engine. That engine imports `modules/code-analysis`, which hkirito does not ship, and writes an index to `~/.cache/archify`.

The vendored `wizard/template.sh` loses data: when a saved `.env` value cannot be decoded, pressing Enter overwrites it with an empty value.

The Viewer guide in the vendored archify still shows a GitHub star link, against the "no upstream branding by default" rule of the 2026-12-07 sync.

## Solution

One PR that does the following:

1. Syncs `wizard`, `domain-modeling`, and `wayfinder` with mattpocock/skills `688f28b`.
2. Restates four trace rules from archify v3.4.0 in `flow-map`.
3. Re-vendors archify at v3.4.0 with the existing hkirito patches, and without the investigation engine.
4. Records the new upstream commits in `THIRD_PARTY.md`.

## Implementation Decisions

- **Removed from archify:** `modules/`, `pr/`, `bin/investigation/`, `bin/cli/investigation-command.mjs`, `references/pr-review.md`, `references/repository-manual.md`, `references/update-awareness.md`, and the `start`, `code-analysis`, `pr`, `draft`, and `build` commands plus `inspect --question/--session`. `guide --draft` and `inspect <type> <input.json>` stay.
- **Re-applied patches:** the update check and remote brand capture are off, the footer is opt-in, the Code Analysis button is off, the Explainer is on-demand, and the skill is user-invoked only.
- **New patches:** the GitHub star link is removed from the Viewer guide in `assets/template.html`, and the Archify brand link in the Explainer colophon shows only when `meta.feedback_links` is `true`.
- **Kept at upstream defaults:** Direct Edit (offline, drafts in the browser's localStorage), the hand-drawn presets, the Excalidraw menu item, and the opt-in `meta.return` control.

## Testing Decisions

- `doctor` passes, and every module passes `node --check`.
- Every example renders and passes `check` in a network namespace with no network.
- One example of each of the eleven types passes `finalize` with a real browser. `export-svg` runs on the ten native types.
- The removed commands exit with "Unknown command".
- Delivered native and Explainer HTML has no upstream GitHub or feedback link by default. With `feedback_links: true`, the Explainer shows them.
- `wizard`: `ask` and `ask_secret` ask again for an undecodable saved value and do not wipe it.
