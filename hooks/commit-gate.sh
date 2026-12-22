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
# Tokenised per simple command, so a commit message that mentions these words passes.
unsigned=$(printf '%s' "$command" | python3 -c '
import re, shlex, sys

COMMIT_LIKE = {"commit", "merge", "rebase", "cherry-pick", "revert", "pull", "am", "tag"}
GLOBAL_WITH_ARG = {"-c", "-C", "--git-dir", "--work-tree", "--namespace", "--exec-path", "--config-env"}
FALSE_VALUES = {"", "false", "no", "off", "0"}
HEREDOC = re.compile(r"<<-?[ \t]*[\x27\"]?([A-Za-z_][A-Za-z0-9_]*)[\x27\"]?[^\n]*\n.*?\n[ \t]*\1[ \t]*(?=\n|$)", re.S)

try:
    lex = shlex.shlex(HEREDOC.sub("", sys.stdin.read()), posix=True, punctuation_chars=";&|()<>\n")
    lex.whitespace = " \t\r"
    lex.whitespace_split = True
    tokens = list(lex)
except ValueError:
    sys.exit(0)

segments, current = [], []
for token in tokens:
    if re.fullmatch(r"[;&|()<>\n]+", token):
        segments.append(current)
        current = []
    else:
        current.append(token)
segments.append(current)

for words in segments:
    env = {}
    while words and (re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*=.*", words[0]) or words[0] in ("env", "command")):
        key, _, value = words.pop(0).partition("=")
        if value or key.isupper():
            env[key] = value
    if not words or words[0].rsplit("/", 1)[-1] != "git":
        continue
    configs = [(env[k].lower(), env.get("GIT_CONFIG_VALUE_" + k.rsplit("_", 1)[-1], "").lower())
               for k in env if re.fullmatch(r"GIT_CONFIG_KEY_[0-9]+", k)]
    rest = words[1:]
    while rest and rest[0].startswith("-"):
        flag = rest.pop(0)
        if flag == "-c" and rest:
            key, sep, value = rest.pop(0).partition("=")
            configs.append((key.lower(), value.lower() if sep else "true"))
        elif flag in GLOBAL_WITH_ARG and rest:
            rest.pop(0)
    if not rest:
        continue
    subcommand, args = rest[0], rest[1:]
    if subcommand == "commit-tree":
        print("unsigned")
        break
    if subcommand == "config" and any(a.lower() == "commit.gpgsign" for a in args) and args[-1].lower() in FALSE_VALUES:
        print("unsigned")
        break
    if subcommand not in COMMIT_LIKE:
        continue
    if "--no-gpg-sign" in args or any(k == "commit.gpgsign" and v in FALSE_VALUES for k, v in configs):
        print("unsigned")
        break
')
if [ "$unsigned" = unsigned ]; then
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
