# Route: ui

Improve how existing app UI looks and feels: hierarchy, tokens, states, polish. No new behaviour.

1. **Ground.** Read `.interface-design/system.md` if present. If it is missing or the direction is unclear, run `interface-design` and stop at its Suggest + Ask block until the user confirms the direction.
2. **Diagnose (existing screens).** Run `interface-design-review` on the named scope, report only. Its Blockers become the work list. Show the list to the user before editing.
3. **Build.** Fix with `interface-design`, Blockers first, reusing the project's components and tokens. For behaviour you can test at a seam, run `tdd`. Otherwise run the app (the `run` skill when present) at desktop and mobile widths, and state what you looked at.
4. **Deslop.** Run `interface-design-deslop` on the diff.
5. **Save.** Offer to save the decisions to `.interface-design/system.md`.
6. **Finish.** Follow the Finish section of `SKILL.md`.

If the work adds behaviour or a new screen with logic, switch to the `feature` route. One known tweak in 1-2 files (a colour, a label) is the `small` route. Marketing and landing pages use `design-taste-frontend` instead of `interface-design`.
