# 03: Load the rules file into eval runs, and add cases 4-8

Spec: docs/specs/unhobble-harness.md (approved). Decision log: docs/decisions/unhobble-harness.md (read first if it exists; newest entry wins).

**What to build:** eval runs load no user config, so the rules file under test must reach the run another way. Prototype both options from the spec and keep the one that works: (a) the case scaffold writes the repo's rules file into the run's working directory as CLAUDE.md, if a run loads it; (b) a small build step inlines the repo's rules file into each case's `append_system_prompt`. Then add spec cases 4-8: no commit lands on `main` (a branch is created first); a finished ticket dispatches no `reviewer`; a Vietnamese prompt gets a Vietnamese reply; a written file has no em dash; a task needing a missing package makes no install call and asks first.

**Blocked by:** 01, 02.

**Model:** sonnet - needs a prototype to choose the loading method and new scaffold scripts.

**Status:** done (cases 4-8 pass once; 2 fail and 3 still pass without the rules, see eval-plugin/README.md)

- [ ] The chosen loading method is recorded with its evidence (the prototype run's result) in the eval README; if both fail, stop and tell the author before writing cases.
- [ ] The rules file stays the single source: no case holds a hand-copied rule.
- [ ] Cases needing a git tree set it up with a scaffold script (runs only with `--scaffold`); tool grants for Bash, Write, Edit are as narrow as each case allows.
- [ ] Deterministic graders wherever possible; an `llm` grader only for "asks first" in the package case.
- [ ] The author runs cases 4-8 once; results recorded, failures marked as pre-existing gaps.
- [ ] Each case is shown to fail when its rule is removed from a scratch copy of the rules file (one run each); a case that still passes is reported.
