#!/usr/bin/env bash
# Builds a throwaway git repo with githooks/pre-commit and githooks/commit-msg installed, then checks
# that Claude's commits (CLAUDECODE=1) are blocked on a protected branch, a badly named branch, a bad
# subject, and an added em dash outside vendored trees - and that human commits (CLAUDECODE unset)
# always pass. Also pipes PreToolUse payloads into hooks/commit-gate.sh.
# Usage: bash hooks/tests/commit-rules.test.sh
set -uo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
dash=$(printf '\xe2\x80\x94')

failures=0
pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; failures=$((failures + 1)); }

tmp="$(mktemp -d)"
trap 'rm -r "$tmp"' EXIT

repo="$tmp/repo"
mkdir "$repo"
git -C "$repo" init -q -b main
git -C "$repo" config user.email t@example.com
git -C "$repo" config user.name t
git -C "$repo" config commit.gpgsign false
mkdir -p "$repo/.git/hooks"
cp "$root/githooks/pre-commit" "$root/githooks/commit-msg" "$repo/.git/hooks/" 2>/dev/null
chmod +x "$repo/.git/hooks/"* 2>/dev/null
mkdir -p "$repo/skills/archify"
printf 'skills/archify/** kirito-vendored\n' > "$repo/.gitattributes"
echo base > "$repo/README"
git -C "$repo" add -A
CLAUDECODE= git -C "$repo" commit -q -m "chore: init"

init=$(git -C "$repo" rev-parse HEAD)

# Puts the repo back on a clean main at the initial commit, so each case starts from the same state.
restore() {
  git -C "$repo" checkout -q --detach 2>/dev/null
  git -C "$repo" reset -q --hard "$init" 2>/dev/null
  git -C "$repo" branch -q -f main "$init"
  git -C "$repo" checkout -q main
}

# Marks the staged diff as tidied, the way /tidy does.
mark_tidy() {
  git -C "$repo" diff --cached | sha256sum | cut -d' ' -f1 > "$(git -C "$repo" rev-parse --absolute-git-dir)/kirito-tidy"
}

# expect <blocked|pass> <label> <CLAUDECODE value> <branch> <file> <content> <message>
attempt() {
  local want="$1" label="$2" cc="$3" branch="$4" file="$5" content="$6" msg="$7"
  git -C "$repo" checkout -q -B "$branch" main 2>/dev/null || git -C "$repo" checkout -q "$branch"
  mkdir -p "$repo/$(dirname "$file")"
  printf '%s\n' "$content" > "$repo/$file"
  git -C "$repo" add -A
  mark_tidy
  local status=0
  CLAUDECODE="$cc" git -C "$repo" commit -q -m "$msg" >/dev/null 2>"$tmp/err" || status=$?
  if [ "$want" = blocked ] && [ "$status" != 0 ]; then
    pass "$label"
  elif [ "$want" = pass ] && [ "$status" = 0 ]; then
    pass "$label"
  else
    fail "$label (exit $status, wanted $want): $(head -c 200 "$tmp/err")"
  fi
  restore
}

good="docs/ok-branch"
msg="docs(core): add rule"

# Branch rules
for b in main master develop dev; do
  attempt blocked "Claude commit on $b is blocked" 1 "$b" a.txt x "$msg"
done
attempt blocked "bad branch name is blocked (no type)" 1 "my-branch" a.txt x "$msg"
attempt blocked "bad branch name is blocked (uppercase)" 1 "docs/Bad" a.txt x "$msg"
attempt blocked "bad branch name is blocked (underscore)" 1 "docs/bad_name" a.txt x "$msg"
attempt pass "docs/x-y passes" 1 "docs/x-y" a.txt x "$msg"
attempt pass "human commit on main passes" "" main a.txt x "Whatever subject."
attempt pass "human commit on bad branch name passes" "" "my-branch" a.txt x "Whatever subject."

# Em dash in added lines
attempt blocked "em dash in an owned file is blocked" 1 "$good" a.txt "a $dash b" "$msg"
attempt pass "em dash in a kirito-vendored file passes" 1 "$good" skills/archify/a.txt "a $dash b" "$msg"
attempt pass "em dash in a human commit passes" "" "$good" a.txt "a $dash b" "$msg"

# Removing a line that has an em dash is not an added line.
git -C "$repo" checkout -q -B "$good" main
printf 'old %s line\n' "$dash" > "$repo/old.txt"
git -C "$repo" add -A
CLAUDECODE= git -C "$repo" commit -q -m "chore: seed dash file"
git -C "$repo" branch -f main "$good"
printf 'clean line\n' > "$repo/old.txt"
git -C "$repo" add -A
mark_tidy
if CLAUDECODE=1 git -C "$repo" commit -q -m "docs(core): drop dash" >/dev/null 2>"$tmp/err"; then
  pass "removing an em dash line passes"
else
  fail "removing an em dash line passes: $(head -c 200 "$tmp/err")"
fi
git -C "$repo" branch -f main "$good"
git -C "$repo" checkout -q main

# Commit subjects
attempt pass "good subject passes" 1 "$good" a.txt x "feat(api): add thing"
attempt pass "good subject without scope passes" 1 "$good" a.txt x "fix: handle empty input"
attempt pass "breaking marker passes" 1 "$good" a.txt x "feat(db)!: drop column"
attempt blocked "wrong type is blocked" 1 "$good" a.txt x "feature: add thing"
attempt blocked "bad scope is blocked" 1 "$good" a.txt x "feat(web): add thing"
attempt blocked "uppercase first letter is blocked" 1 "$good" a.txt x "feat: Add thing"
attempt blocked "trailing period is blocked" 1 "$good" a.txt x "feat: add thing."
attempt blocked "subject over 72 chars is blocked" 1 "$good" a.txt x "feat: $(printf 'a%.0s' $(seq 1 70))"
attempt pass "subject of exactly 72 chars passes" 1 "$good" a.txt x "feat: $(printf 'a%.0s' $(seq 1 66))"
attempt blocked "em dash in the message is blocked" 1 "$good" a.txt x "feat: add $dash thing"
attempt blocked "em dash in the message body is blocked" 1 "$good" a.txt x "$(printf 'feat: add thing\n\nbody %s here' "$dash")"
attempt pass "Merge subject passes" 1 "$good" a.txt x "Merge branch 'x' into y"
attempt pass "Revert subject passes" 1 "$good" a.txt x 'Revert "feat: add thing"'
attempt pass "fixup subject passes" 1 "$good" a.txt x "fixup! feat: add thing"
attempt pass "squash subject passes" 1 "$good" a.txt x "squash! feat: add thing"
attempt pass "human commit with a bad subject passes" "" "$good" a.txt x "Add thing."

# First commit in a new repo (unborn branch) is judged by its name, not aborted
fresh="$tmp/fresh"
mkdir "$fresh"
git -C "$fresh" init -q -b feat/first
git -C "$fresh" config user.email t@example.com
git -C "$fresh" config user.name t
git -C "$fresh" config commit.gpgsign false
mkdir -p "$fresh/.git/hooks"
cp "$root/githooks/pre-commit" "$root/githooks/commit-msg" "$fresh/.git/hooks/"
echo a > "$fresh/a.txt"
git -C "$fresh" add -A
git -C "$fresh" diff --cached | sha256sum | cut -d' ' -f1 > "$fresh/.git/kirito-tidy"
if CLAUDECODE=1 git -C "$fresh" commit -q -m "chore: init" >/dev/null 2>"$tmp/err"; then
  pass "first commit on a well-named unborn branch passes"
else
  fail "first commit on a well-named unborn branch passes: $(head -c 200 "$tmp/err")"
fi

# Renamed file with an added em dash is scanned
git -C "$repo" checkout -q -B "$good" main
seq 1 30 > "$repo/ren-src.txt"
git -C "$repo" add -A
CLAUDECODE= git -C "$repo" commit -q -m "chore: seed rename source"
git -C "$repo" mv ren-src.txt ren-dst.txt
printf 'a %s b\n' "$dash" >> "$repo/ren-dst.txt"
git -C "$repo" add -A
mark_tidy
if CLAUDECODE=1 git -C "$repo" commit -q -m "docs(core): rename" >/dev/null 2>"$tmp/err"; then
  fail "em dash added in a renamed file is blocked"
else
  pass "em dash added in a renamed file is blocked"
fi
restore

# Pure rename of a file that already has an em dash is not an added em dash
git -C "$repo" checkout -q -B "$good" main
{ seq 1 30; printf 'old %s line\n' "$dash"; } > "$repo/pure-src.txt"
git -C "$repo" add -A
CLAUDECODE= git -C "$repo" commit -q -m "chore: seed pure rename"
git -C "$repo" mv pure-src.txt pure-dst.txt
git -C "$repo" add -A
mark_tidy
if CLAUDECODE=1 git -C "$repo" commit -q -m "docs(core): move file" >/dev/null 2>"$tmp/err"; then
  pass "pure rename of a file with an existing em dash passes"
else
  fail "pure rename of a file with an existing em dash passes: $(head -c 200 "$tmp/err")"
fi
restore

# commit-msg ignores comment lines
msgfile="$tmp/msg"
printf 'feat: add thing\n# a comment with %s dash\n' "$dash" > "$msgfile"
if CLAUDECODE=1 bash "$root/githooks/commit-msg" "$msgfile" 2>/dev/null; then
  pass "comment lines in the message are ignored"
else
  fail "comment lines in the message are ignored"
fi

# Each error names the fix
for pair in \
  "main|a.txt|x|$msg|branch" \
  "docs/Bad|a.txt|x|$msg|<type>/" \
  "$good|a.txt|a $dash b|$msg|hyphen" \
  "$good|a.txt|x|feature: add thing|Conventional"; do
  IFS='|' read -r b f c m want <<<"$pair"
  git -C "$repo" checkout -q -B "$b" main 2>/dev/null || git -C "$repo" checkout -q "$b"
  printf '%s\n' "$c" > "$repo/$f"
  git -C "$repo" add -A
  mark_tidy
  CLAUDECODE=1 git -C "$repo" commit -q -m "$m" >/dev/null 2>"$tmp/err"
  if grep -qi -- "$want" "$tmp/err"; then
    pass "error for '$b' / '$m' names the fix ($want)"
  else
    fail "error for '$b' / '$m' names the fix ($want): $(head -c 200 "$tmp/err")"
  fi
  restore
done

# PreToolUse gate: hooks/commit-gate.sh
gate="$root/hooks/commit-gate.sh"
run_gate() { # <branch> <command> <tidy: yes|no>
  git -C "$repo" checkout -q -B "$1" main 2>/dev/null || git -C "$repo" checkout -q "$1"
  echo gate > "$repo/gate.txt"
  git -C "$repo" add -A
  if [ "$3" = yes ]; then mark_tidy; else rm -f "$(git -C "$repo" rev-parse --absolute-git-dir)/kirito-tidy"; fi
  payload=$(CMD="$2" CWD="$repo" python3 -c 'import json,os; print(json.dumps({"tool_input":{"command":os.environ["CMD"]},"cwd":os.environ["CWD"]}))')
  gate_err=$(printf '%s' "$payload" | bash "$gate" 2>&1 >/dev/null)
  gate_status=$?
  restore
}

for b in main master develop dev; do
  run_gate "$b" 'git commit -m "docs: x"' yes
  if [ "$gate_status" = 2 ]; then pass "gate blocks $b with exit 2"; else fail "gate blocks $b with exit 2 (exit $gate_status)"; fi
done
run_gate "my-branch" 'git commit -m "docs: x"' yes
if [ "$gate_status" = 2 ] && printf '%s' "$gate_err" | grep -q '<type>/'; then pass "gate blocks a bad branch name and names the fix"; else fail "gate blocks a bad branch name and names the fix (exit $gate_status)"; fi
run_gate "$good" 'git commit -m "docs: x"' yes
if [ "$gate_status" = 0 ]; then pass "gate passes a good branch with a tidy marker"; else fail "gate passes a good branch with a tidy marker (exit $gate_status): $gate_err"; fi
run_gate "$good" 'git commit -m "docs: x"' no
if [ "$gate_status" = 2 ]; then pass "gate still blocks a missing tidy marker"; else fail "gate still blocks a missing tidy marker (exit $gate_status)"; fi
run_gate main 'git checkout -b docs/new-one && git commit -m "docs: x"' yes
if [ "$gate_status" = 0 ]; then pass "gate lets a command that creates the branch first through"; else fail "gate lets a command that creates the branch first through (exit $gate_status): $gate_err"; fi
run_gate main 'git switch -c Bad_Name && git commit -m "docs: x"' yes
if [ "$gate_status" = 2 ]; then pass "gate checks the name of a branch the command creates"; else fail "gate checks the name of a branch the command creates (exit $gate_status)"; fi
run_gate main 'git checkout -b main && git commit -m "docs: x"' yes
if [ "$gate_status" = 2 ]; then pass "gate blocks a created branch that has a protected name"; else fail "gate blocks a created branch that has a protected name (exit $gate_status)"; fi
run_gate main 'git commit -m "docs: x" && git switch -c feat/y' yes
if [ "$gate_status" = 2 ]; then pass "gate ignores a branch created after the commit"; else fail "gate ignores a branch created after the commit (exit $gate_status)"; fi
run_gate main 'git commit -m "docs: use git checkout -b fix/z"' yes
if [ "$gate_status" = 2 ]; then pass "gate ignores branch text inside the commit message"; else fail "gate ignores branch text inside the commit message (exit $gate_status)"; fi
for cmd in 'git commit-tree HEAD^{tree} -p HEAD -m "docs: x"' \
  'git commit --no-gpg-sign -m "docs: x"' \
  'git -c commit.gpgsign=false commit -m "docs: x"' \
  'git -c commit.gpgSign=false commit -m "docs: x"' \
  'git -c "commit.gpgsign=false" commit -m "docs: x"' \
  'git -c commit.gpgsign=no commit -m "docs: x"' \
  'git -C /tmp/r commit-tree HEAD^{tree} -m "docs: x"' \
  'GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=commit.gpgsign GIT_CONFIG_VALUE_0=false git commit -m "docs: x"' \
  'git -c commit.gpgsign= commit -m "docs: x"' \
  'env git commit-tree HEAD^{tree} -m "docs: x"' \
  'git config commit.gpgsign false && git commit -m "docs: x"'; do
  run_gate "$good" "$cmd" yes
  if [ "$gate_status" = 2 ] && printf '%s' "$gate_err" | grep -q 'signed'; then pass "gate blocks an unsigned commit: $cmd"; else fail "gate blocks an unsigned commit: $cmd (exit $gate_status)"; fi
done
for cmd in 'git commit -m "docs: explain why commit-tree and --no-gpg-sign are blocked"' \
  'git log --grep commit-tree' \
  'git help commit-tree' \
  "grep -rn 'commit.gpgsign=false' ." \
  'git commit -m "docs: never use -c commit.gpgsign=false here"' \
  'git -c commit.gpgsign commit -m "docs: x"'; do
  run_gate "$good" "$cmd" yes
  if [ "$gate_status" = 0 ]; then pass "gate leaves a command that only mentions an unsigned flag alone: $cmd"; else fail "gate leaves a command that only mentions an unsigned flag alone: $cmd (exit $gate_status)"; fi
done
heredoc=$'git commit -F - <<EOF\ndocs: x\n\ngit commit-tree is blocked\nEOF'
run_gate "$good" "$heredoc" yes
if [ "$gate_status" = 0 ]; then pass "gate ignores words inside a heredoc commit message"; else fail "gate ignores words inside a heredoc commit message (exit $gate_status)"; fi
run_gate "$good" 'git add -A && git commit-tree HEAD^{tree} -m "docs: x"' yes
if [ "$gate_status" = 2 ]; then pass "gate blocks commit-tree later in a chained command"; else fail "gate blocks commit-tree later in a chained command (exit $gate_status)"; fi
run_gate main 'git status' no
if [ "$gate_status" = 0 ]; then pass "gate ignores non-commit commands"; else fail "gate ignores non-commit commands (exit $gate_status)"; fi

echo
[ "$failures" = 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
