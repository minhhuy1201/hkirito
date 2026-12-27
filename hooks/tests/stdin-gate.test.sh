#!/usr/bin/env bash
# Pipes PreToolUse payloads into stdin-gate.sh and checks the exit code:
# 2 for a top-level `cat` with no input, 0 for everything else.
# Usage: bash hooks/tests/stdin-gate.test.sh
set -uo pipefail

hook="$(cd "$(dirname "$0")/.." && pwd)/stdin-gate.sh"

failures=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; failures=$((failures + 1)); }

run_hook() { # payload
  err="$(printf '%s' "$1" | bash "$hook" 2>&1 >/dev/null)"
  run_status=$?
}

check() { # expected-status command
  run_hook "$(C="$2" python3 -c 'import json, os; print(json.dumps({"tool_name": "Bash", "tool_input": {"command": os.environ["C"]}}))')"
  if [ "$run_status" = "$1" ]; then pass "exit $1: ${2//$'\n'/ / }"; else fail "want $1, got $run_status: ${2//$'\n'/ / }"; fi
}

check 2 'cat > /dev/null'
check 2 'cat'
check 2 'cat -'
check 2 'cd /tmp && cat >/dev/null && ls'
check 2 'cat > "$TMPDIR/pr-body.md" 2>/dev/null || true; gh pr create'
check 2 'ls | tail -1; cat > /dev/null'
check 2 'for i in 1 2; do if true; then echo $i; fi; done; cat > /dev/null'
check 2 'case x in x) echo a;; esac; cat > /dev/null'
check 2 'time cat > /dev/null'
check 2 $'pytest -q\ncat > /dev/null\nls'
check 2 $'# it\'s a note\ncat > /dev/null'
check 2 $'cd app && cat > /dev/null; python3 - <<\'EOF\'\nprint("x")\nEOF'
check 2 $'cat > a.txt <<\'EOF\'\nhi\nEOF\ncat > /dev/null; ls'

check 0 'ls'
check 0 'cat README.md'
check 0 'cat -n README.md > /tmp/x 2>&1'
check 0 'cat < README.md'
check 0 'cat <<< hello'
check 0 'ls | cat'
check 0 'ls 2>&1 | cat > /tmp/x'
check 0 $'ls |\ncat'
check 0 $'cat \\\n  README.md'
check 0 $'cat > a.txt <<\'EOF\'\nit\'s; cat > /dev/null\nEOF'
check 0 $'cat <<EOF > a.txt && ls\nhi\nEOF'
check 0 $'git commit -m "$(cat <<\'EOF\'\nfix: x\nEOF\n)"'
check 0 'f() { cat; }; ls | f'
check 0 'ls | { read -r a; cat; }'
check 0 'ls | (read -r a; cat)'
check 0 'ls | while read -r a; do cat; done'
check 0 'ls | while read -r a; do for i in 1 2; do echo $i; done; cat; done'
check 0 'ls | while read -r a; do if true; then echo $a; fi; cat; done'
check 0 'f() { if true; then echo a; fi; cat; }; ls | f'
check 0 'ls | { if read -r a; then echo $a; fi; cat; }'
check 0 $'function f {\n cat\n}\nls | f'
check 0 'ls | case x in x) cat;; esac'
check 0 'ls | (case x in x) echo a;; esac; cat)'
check 0 'x=$(case a in a) echo;; esac; cat)'
check 0 'ls | { select x in a; do break; done; cat; }'
check 0 'x=$(cat)'
check 0 'cat --help'
check 0 $'cat <<\'E-F\'\nhi\ncat\nE-F'
check 0 "echo 'a; cat > /dev/null'"
check 0 'docker exec -i db sh -c "cat > /tmp/x" < a.txt'
check 0 'concat; echo cat'
check 0 "echo 'cat"

for bad in '' 'not json cat' '["cat"]' 'null' '{"tool_input": "cat"}' '{"tool_input": {"command": ["cat"]}}'; do
  run_hook "$bad"
  if [ "$run_status" = 0 ]; then pass "malformed payload '$bad' exits 0"; else fail "malformed payload '$bad' (exit $run_status)"; fi
done

run_hook '{"tool_input": {"command": "cat > /dev/null"}}'
case "$err" in
  "Blocked:"*"Remove"*) pass "the message names the fix" ;;
  *) fail "the message names the fix: $err" ;;
esac

echo
[ "$failures" = 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
