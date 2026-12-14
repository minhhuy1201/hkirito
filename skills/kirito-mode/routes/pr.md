# Route: pr

Runs only when the user asks to open or update a PR.

0. **Handoff (conditional).**
   - **Resuming** (`pr` is the session's first work, or the session started with a log path, `/kirito-mode pr <log path>`): if the main session is not on Sonnet 5.5, first ask the user to switch with `/model`. Then resume from that log (or the branch's log, per `review-loop`): read its `## Handoff` instead of re-exploring, and go to step 1.
   - **After other work:** write the `## Handoff` into the review log (create the log if missing) and commit nothing new. Then check the model: on Sonnet 5.5 go on to step 1 here, since a `/clear` buys nothing; on any other model STOP with one message telling the user to run `/clear`, switch to Sonnet 5.5 with `/model`, then `/kirito-mode pr <log path>` (the log's absolute path).
1. **Blast radius (conditional).** Run `blast-radius` once over the whole change, before the first review round, only when the diff touches something other code depends on: a public interface, a schema, a data or wire format, or an export imported in several places. Otherwise say you skipped it. When it runs, show the user its writeup: the one fact the change is safe because of (proven or unproven), the risks, and what it cleared.
2. **Review.** Run `review-loop`. It ends at the `pr-review` gate (project or global) when one exists. Relay the reviewer's **Needs human review** list to the user.
3. **Body.** Read `.github/pull_request_template.md` (or `.github/PULL_REQUEST_TEMPLATE/`) and fill every section. What & Why opens with the goal statement from the Classify step. Run `pr-sketch` before writing the body. Link the spec and plan files the change carries.
4. **Open.** Push and run `gh pr create` only when the user's message names that action. Then stop at the PR link; do not poll CI.
