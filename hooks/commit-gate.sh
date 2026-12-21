#!/usr/bin/env bash
# Claude Code PreToolUse hook (matcher: Bash). Blocks an unsigned commit (`git commit-tree`, `--no-gpg-sign`),
# and `git commit` on a protected branch, on a badly named branch, or before /tidy has run on the staged diff.
# Subject and em-dash checks live in githooks/, because this hook sees the command, not the final message.
# Optional: only active after hooks/settings-snippet.json is pasted into ~/.claude/settings.json.
set -uo pipefail

input=$(cat)
command=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null) || exit 0
cwd=$(printf '%s' "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("cwd",""))' 2>/dev/null)

# commit-tree and the opt-out flags skip commit signing and leave an unverified commit on GitHub.
# Text inside quotes (a commit message that mentions these words) is dropped first, and the match stays
# inside one simple command, so `git log --grep commit-tree` passes.
unquoted=$(printf '%s' "$command" | sed -E "s/\"[^\"]*\"//g; s/'[^']*'//g")
git_cmd='(^|[;&|(])[[:space:]]*git[[:space:]]+'
git_opts='(-c[[:space:]]+[^[:space:]]+[[:space:]]+|-[^[:space:]]+[[:space:]]+)*'
if printf '%s' "$unquoted" | grep -Eq "${git_cmd}${git_opts}commit-tree([[:space:]]|\$)" \
  || printf '%s' "$unquoted" | grep -Eq "${git_cmd}[^;&|]*(--no-gpg-sign|commit\.gpgsign=false)"; then
  echo "Blocked: this commit would not be signed. Use plain git commit so the commit is signed." >&2
  exit 2
fi

printf '%s' "$command" | grep -Eq '(^|[;&|(]|&&)[[:space:]]*git[[:space:]]+(-[^ ]+[[:space:]]+)*commit([[:space:]]|$)' || exit 0

git_dir=$(git -C "${cwd:-.}" rev-parse --git-dir 2>/dev/null) || exit 0

# A command that creates the branch first (git checkout -b ... && git commit) commits on that new branch,
# so judge its name. Otherwise judge HEAD.
create_re='git[[:space:]]+(checkout[[:space:]]+-[bB]|switch[[:space:]]+(-c|-C|--create|--force-create))[[:space:]]+([^[:space:];&|]+)'
# Only the part before the commit counts: a later `git switch -c` or text in the message does not.
before_commit=$(printf '%s' "$command" | sed -E 's/(^|[;&|(])[[:space:]]*git[[:space:]]+(-[^ ]+[[:space:]]+)*commit([[:space:]].*)?$//')
if [[ "$before_commit" =~ $create_re ]]; then
  branch="${BASH_REMATCH[3]//[\"\']/}"
else
  branch=$(git -C "${cwd:-.}" symbolic-ref --short -q HEAD 2>/dev/null || true)
fi
case "$branch" in
  main|master|develop|dev)
    echo "Blocked: commit on protected branch '$branch'. Run: git switch -c <type>/<kebab-description>" >&2
    exit 2
    ;;
esac
branch_re='^(feat|fix|refactor|chore|docs|test|perf|build|ci)/[a-z0-9]+(-[a-z0-9]+)*$'
if [ -n "$branch" ] && ! [[ "$branch" =~ $branch_re ]]; then
  echo "Blocked: branch '$branch' is not named <type>/<kebab-case-description> (type: feat, fix, refactor, chore, docs, test, perf, build, ci). Run: git branch -m <type>/<kebab-description>" >&2
  exit 2
fi

current=$(git -C "${cwd:-.}" diff --cached | sha256sum | cut -d' ' -f1)
marked=$(cat "$(git -C "${cwd:-.}" rev-parse --absolute-git-dir)/kirito-tidy" 2>/dev/null || true)

if [ "$current" != "$marked" ]; then
  echo "Blocked: the staged diff has not been through /tidy. Run /tidy, then commit again." >&2
  exit 2
fi
