#!/usr/bin/env bash
# Runs restamp.sh in a throwaway repo: a clean rebase restamps, a changed or new patch does not.
# Usage: bash skills/review-loop/scripts/test/restamp.test.sh
set -uo pipefail

script="$(cd "$(dirname "$0")/.." && pwd)/restamp.sh"
repo="$(mktemp -d)"
trap 'rm -rf "$repo"' EXIT
g() { git -C "$repo" -c user.name=t -c user.email=t@t "$@"; }

g init -q -b main
echo a > "$repo/a.txt"; g add a.txt; g commit -q -m base
g checkout -q -b feat/x
echo f > "$repo/f.txt"; g add f.txt; g commit -q -m feature
mkdir -p "$repo/.claude"; g rev-parse HEAD > "$repo/.claude/.pr-review-passed"
reviewed="$(g rev-parse HEAD)"

g checkout -q main
echo b > "$repo/b.txt"; g add b.txt; g commit -q -m "base moves"
g checkout -q feat/x
g rebase -q main

failures=0
check() {
  local name="$1" want="$2" got="$3"
  if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name (got $got, want $want)"; failures=$((failures + 1)); fi
}

(cd "$repo" && bash "$script" main >/dev/null 2>&1); check "clean rebase exits 0" 0 $?
check "clean rebase moves marker to HEAD" "$(g rev-parse HEAD)" "$(cat "$repo/.claude/.pr-review-passed")"

echo "$reviewed" > "$repo/.claude/.pr-review-passed"
echo new > "$repo/n.txt"; g add n.txt; g commit -q -m "unreviewed commit"
(cd "$repo" && bash "$script" main >/dev/null 2>&1); check "new commit exits 1" 1 $?
check "new commit keeps marker" "$reviewed" "$(cat "$repo/.claude/.pr-review-passed")"

g reset -q --hard HEAD~1
echo changed > "$repo/f.txt"; g commit -q -a --amend -m feature
(cd "$repo" && bash "$script" main >/dev/null 2>&1); check "changed patch exits 1" 1 $?
check "changed patch keeps marker" "$reviewed" "$(cat "$repo/.claude/.pr-review-passed")"

g reset -q --hard main
(cd "$repo" && bash "$script" main >/dev/null 2>&1); check "dropped commit exits 1" 1 $?
check "dropped commit keeps marker" "$reviewed" "$(cat "$repo/.claude/.pr-review-passed")"

(cd "$repo" && bash "$script" >/dev/null 2>&1); check "no argument exits 2" 2 $?
(cd "$repo" && bash "$script" no-such-ref >/dev/null 2>&1); check "bad base ref exits 2" 2 $?

rm "$repo/.claude/.pr-review-passed"
(cd "$repo" && bash "$script" main >/dev/null 2>&1); check "no marker and no PR exits 2" 2 $?

[ "$failures" -eq 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
