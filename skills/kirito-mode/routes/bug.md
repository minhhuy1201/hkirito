# Route: bug

Reproduce first, fix the root cause, lock it with a test.

1. **Diagnose.** Run `diagnosing-bugs`. Build a tight pass/fail loop that goes red on this bug, as close as possible to how a user hits it, before you theorise. Redact secrets in anything you show.
2. **Fix.** Change the smallest thing at the first place the system went wrong. A guard counts as a fix only when the state it handles is legitimate. Every changed line must trace to evidence from a run; when evidence refutes a hypothesis, revert the code it motivated.
3. **Regression test.** `diagnosing-bugs` ends with one at the right seam. If it did not, run `tdd` to add a test that fails without the fix. If the seam is expensive, use the closest executable check and say why.
4. **Finish.** Follow the Finish section of `SKILL.md`.

For a slow or perf bug, write the decision before you measure: the result that would change what you do, and the noise floor. Stop when the run-to-run spread is larger than the effect.

If the bug depends on the order of events (a double submit, a cancel mid-flight, a retry, a lease that expires) and `diagnosing-bugs` finds no tight loop, suggest the user run `/statechart`. It is user-only and downloads TLC on its first run, so do not invoke it.

If no seam exists to lock the bug down, tell the user and suggest the `refactor` route.
