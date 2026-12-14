# Route: refactor

Restructure with no behaviour change.

1. **Find the shape.** Use `codebase-design` for the vocabulary. To survey for candidates first, run `improve-codebase-architecture`.
2. **Lock behaviour.** Before moving anything, make sure tests at the public seams cover current behaviour. Add missing ones with `tdd`, passing on the current code.
3. **Subtract first.** Delete dead code, collapse one-caller wrappers, and drop redundant validators before you add the new shape.
4. **Restructure in verifiable units.** Run the tests after each step. Migrate every caller and delete the old API in the same change; leave no compatibility layer.
5. **Reader load.** The diff must make the code easier to read somewhere: fewer branches, fewer invalid states, fewer places to look. If it lowers reader load nowhere, revert it.
6. **Finish.** Follow the Finish section of `SKILL.md`. Tests must pass unchanged, other than imports and paths.

If the restructure needs a design decision with several valid answers, run `architect` first. If it changes behaviour, switch to the `feature` route.
