#!/usr/bin/env bash
# Pipes Stop payloads into reply-language.sh over synthetic transcripts: a block only when the
# user's last message is Vietnamese and the reply since then is long English prose.
# Usage: bash hooks/tests/reply-language.test.sh
set -uo pipefail

hooks_dir="$(cd "$(dirname "$0")/.." && pwd)"
hook="$hooks_dir/reply-language.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

failures=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; failures=$((failures + 1)); }

run_hook() {
  out="$(printf '%s' "$1" | bash "$hook" 2>/dev/null)"
  run_status=$?
}

payload() { # transcript stop_hook_active
  printf '{"hook_event_name": "Stop", "session_id": "s1", "transcript_path": "%s", "stop_hook_active": %s}' "$1" "$2"
}

entry() {
  T="$1" X="$2" python3 -c '
import json, os
t = os.environ["T"]
print(json.dumps({"type": t, "message": {"role": t, "content": [{"type": "text", "text": os.environ["X"]}]}}))'
}

tool_result() {
  printf '%s\n' '{"type": "user", "message": {"role": "user", "content": [{"type": "tool_result", "tool_use_id": "t1", "content": "ok"}]}}'
}

english="The migration ran on staging and every assertion passed. Next, the web app change needs a deploy before the figures match the deck. I checked the mart and the totals line up with the client export for both months, so the release can go ahead after review."
vietnamese="Migration đã chạy trên staging, mọi assertion đều pass. Bước tiếp theo là deploy web app để số khớp với deck. Em đã kiểm tra mart, tổng khớp với file export của client cho cả hai tháng."

expect_block() {
  if [ "$run_status" = 0 ] && printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin); sys.exit(0 if d.get("decision")=="block" and "Vietnamese" in d.get("reason","") else 1)' 2>/dev/null; then pass "$1"; else fail "$1 (exit $run_status, out: $out)"; fi
}
expect_silent() {
  if [ "$run_status" = 0 ] && [ -z "$out" ]; then pass "$1"; else fail "$1 (exit $run_status, out: $out)"; fi
}

t="$work/a.jsonl"
{ entry user "release 3 PR này giúp tôi"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "Vietnamese ask with a long English reply blocks"

run_hook "$(payload "$t" true)"
expect_silent "stop_hook_active true stays silent"

t="$work/b.jsonl"
{ entry user "release 3 PR này giúp tôi"; entry assistant "$vietnamese"; } >"$t"
run_hook "$(payload "$t" false)"
expect_silent "Vietnamese reply passes"

t="$work/c.jsonl"
{ entry user "release these three PRs"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_silent "English ask with an English reply passes"

t="$work/d.jsonl"
{ entry user "chạy test đi"; entry assistant "Done."; } >"$t"
run_hook "$(payload "$t" false)"
expect_silent "a short English reply passes"

t="$work/e.jsonl"
{ entry user "chạy test đi"; tool_result; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "a tool result does not hide the Vietnamese ask"

t="$work/f.jsonl"
code=$(printf 'Đã sửa:\n```python\n# %s\n```' "$english")
{ entry user "sửa đi"; entry assistant "$code"; } >"$t"
run_hook "$(payload "$t" false)"
expect_silent "English inside a code block passes"

t="$work/g.jsonl"
{ entry user "chạy test đi"; entry user "<system-reminder>Some injected English text</system-reminder>"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "an injected reminder does not count as the ask"

t="$work/h.jsonl"
{ entry user "chạy test đi"; entry user "<bash-input>git status</bash-input>"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "a shell entry typed with ! does not count as the ask"

t="$work/i.jsonl"
{ entry user "<command-name>/ship</command-name><command-args>giúp tôi release</command-args>"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "a slash command with Vietnamese args is the ask"

t="$work/j.jsonl"
{ entry user "release these three PRs"; entry user "<command-name>/clear</command-name><command-args></command-args>"; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_silent "a slash command with no args does not change the ask"

t="$work/k.jsonl"
{ entry user "chạy test đi"; printf '%s\n' '{"type": "user", "isCompactSummary": true, "message": {"role": "user", "content": "This session is being continued from a previous conversation summary"}}'; entry assistant "$english"; } >"$t"
run_hook "$(payload "$t" false)"
expect_block "a compact summary does not count as the ask"

run_hook "not json"
expect_silent "a malformed payload stays silent"

echo
[ "$failures" = 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
