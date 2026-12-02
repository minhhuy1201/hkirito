#!/usr/bin/env bash
# Pipes Stop payloads into retro-auto.sh over synthetic transcripts and checks the output:
# a block JSON only when new transcript lines carry a Signal, never twice for the same
# lines, nothing while stop_hook_active is true, nothing (exit 0) on a malformed payload.
# Usage: bash hooks/tests/retro-auto.test.sh
set -uo pipefail

hooks_dir="$(cd "$(dirname "$0")/.." && pwd)"
hook="$hooks_dir/retro-auto.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
export RETRO_STATE_DIR="$work/state"

failures=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; failures=$((failures + 1)); }

# Sets out to the hook's stdout and run_status to its exit code.
run_hook() {
  out="$(printf '%s' "$1" | bash "$hook" 2>/dev/null)"
  run_status=$?
}

payload() { # session transcript stop_hook_active
  printf '{"hook_event_name": "Stop", "session_id": "%s", "transcript_path": "%s", "stop_hook_active": %s}' "$1" "$2" "$3"
}

line() { # type text
  printf '{"type": "%s", "timestamp": "2026-03-10T10:00:00", "message": {"role": "%s", "content": "%s"}}\n' "$1" "$1" "$2"
}

is_block() { # transcript since
  printf '%s' "$out" | T="$1" S="$2" python3 -c '
import json, os, sys
d = json.load(sys.stdin)
r = d.get("reason", "")
ok = d.get("decision") == "block" and "skills/retro/SKILL.md" in r and os.environ["T"] in r and ("--since " + os.environ["S"]) in r
sys.exit(0 if ok else 1)'
}

expect_silent() { # name
  if [ "$run_status" = 0 ] && [ -z "$out" ]; then pass "$1"; else fail "$1 (exit $run_status, out: $out)"; fi
}

plain="$work/plain.jsonl"
{ line user "add a readme"; line assistant "done"; } >"$plain"
run_hook "$(payload s-plain "$plain" false)"
expect_silent "no Signal gives no output"

fixed="$work/fixed.jsonl"
{ line user "add a readme"; line assistant "done"; line user "sai rồi, sửa lại"; } >"$fixed"
run_hook "$(payload s-fixed "$fixed" false)"
if [ "$run_status" = 0 ] && is_block "$fixed" 0; then pass "a correction gives a block naming SKILL.md, the path, and --since 0"; else fail "a correction gives a block (out: $out)"; fi

run_hook "$(payload s-fixed "$fixed" false)"
expect_silent "the same lines never fire twice"

{ line assistant "ok"; line user "no, that is wrong"; } >>"$fixed"
run_hook "$(payload s-fixed "$fixed" false)"
if [ "$run_status" = 0 ] && is_block "$fixed" 3; then pass "a new correction fires again from the stored line"; else fail "a new correction fires again (out: $out)"; fi

own="$work/own.jsonl"
{ line user "add a readme"; line user "wrong"; } >"$own"
run_hook "$(payload s-own "$own" false)"
reason="$(printf '%s' "$out" | python3 -c 'import json, sys; print(json.load(sys.stdin)["reason"])')"
python3 -c 'import json, sys; print(json.dumps({"type": "user", "timestamp": "2026-03-10T10:00:00", "message": {"role": "user", "content": "Stop hook feedback: " + sys.argv[1]}}))' "$reason" >>"$own"
run_hook "$(payload s-own "$own" false)"
expect_silent "the hook's own block reason never counts as a Signal"

nonode="$work/nonode"
mkdir -p "$nonode"
for tool in python3 cat dirname; do ln -sf "$(command -v "$tool")" "$nonode/$tool"; done
fixed2="$work/fixed2.jsonl"
{ line user "wrong file"; } >"$fixed2"
out="$(printf '%s' "$(payload s-nonode "$fixed2" false)" | PATH="$nonode" /bin/bash "$hook" 2>/dev/null)"
run_status=$?
expect_silent "a missing node gives no output and exit 0"

fresh="$work/fresh.jsonl"
{ line user "wrong file"; } >"$fresh"
run_hook "$(payload s-fresh "$fresh" true)"
expect_silent "stop_hook_active true gives no output"

run_hook "$(payload s-missing "$work/missing.jsonl" false)"
expect_silent "a missing transcript gives no output"

for bad in '' 'not json' '{"session_id": ' '[]' 'null' '{"session_id": "../x", "transcript_path": "'"$fixed"'", "stop_hook_active": false}'; do
  run_hook "$bad"
  expect_silent "malformed payload '$bad' exits 0 with no output"
done

echo
[ "$failures" = 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
