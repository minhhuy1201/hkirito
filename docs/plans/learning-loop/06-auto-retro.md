# 06: Auto retro on a Stop hook

Spec: [docs/specs/learning-loop.md](../../specs/learning-loop.md), as amended by [docs/decisions/learning-loop.md](../../decisions/learning-loop.md) (entry 2026-12-02). Terms: [GLOSSARY.md](../../../GLOSSARY.md).

**What to build:** the extractor takes `--since <line>`, counts Signals only after that line, and prints `last line: <n>`. A `Stop` hook, `hooks/retro-auto.sh`, follows the `subagent-rules` hook pattern (bash plus `python3`, always exits 0, prints nothing on a malformed payload). It prints nothing while `stop_hook_active` is true. Otherwise it reads the last checked line for the session from a state file, runs the extractor with `--since`, and stores the new `last line`. On a Signal it returns `decision: block` with a reason that asks the session to dispatch one Sonnet subagent for the `retro` skill's Auto mode. The `retro` skill gets an Auto mode section: no wait, Accepted items edited uncommitted, no Raw note deletion, a summary of at most 10 lines. The README gets a hook section, and `kirito-mode` Finish gets the new reminder wording.

**Blocked by:** None

**Model:** sonnet - touches a script, a hook, two tests, a skill, and the README

**Status:** done

- [x] `node --test skills/retro/scripts/test/` passes, with cases for `--since` and `last line`.
- [x] `bash hooks/tests/retro-auto.test.sh` passes: no Signal gives no output; a correction gives a block; the same lines never fire twice; new lines fire again; `stop_hook_active` gives no output; a malformed payload gives no output and exit 0.
- [x] The README has an "Auto retro hook" section with setup and test command, matching the `subagent-rules` section.
