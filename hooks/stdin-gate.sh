#!/usr/bin/env bash
# Claude Code PreToolUse hook (matcher: Bash). Blocks a top-level `cat` with no file, redirect, or pipe:
# the Bash tool's stdin stays open, so that `cat` waits forever and the rest of the command never runs.
# Optional: only active after hooks/settings-snippet-stdin-gate.json is pasted into ~/.claude/settings.json.
set -uo pipefail

input=$(cat)
case "$input" in *cat*) ;; *) exit 0 ;; esac

# JSON is passed via env (not stdin) so it doesn't clash with the heredoc program.
HOOK_INPUT="$input" python3 - <<'PY'
import json, os, re, shlex, sys

HEREDOC = re.compile(r"<<-?[ \t]*(['\"]?)([A-Za-z_][A-Za-z0-9_.-]*)\1([^\n]*)\n(?:.*?\n)??[ \t]*\2[ \t]*(?=\n|$)", re.S)
OPENERS = {"{", "if", "for", "while", "until", "select", "case"}
CLOSERS = {"}", "fi", "done", "esac"}
PREFIXES = {"do", "then", "else", "elif", "!", "time"}

try:
    command = json.loads(os.environ["HOOK_INPUT"])["tool_input"]["command"]
    text = HEREDOC.sub(lambda m: "<< " + m.group(2) + m.group(3), command)
    text = re.sub(r"^[ \t]*#.*$", "", text.replace("\\\n", " "), flags=re.M)
    lex = shlex.shlex(text, posix=True, punctuation_chars=";&|()<>\n")
    lex.whitespace = " \t\r"
    lex.whitespace_split = True
    lex.commenters = ""
    tokens = list(lex)
except (ValueError, KeyError, TypeError):
    sys.exit(0)


def reads_nothing(words):
    if not words or words[0].rsplit("/", 1)[-1] != "cat":
        return False
    operands = []
    rest = words[1:]
    while rest:
        word = rest.pop(0)
        if word.startswith("<"):
            return False
        if re.fullmatch(r"&?>[>&|]*", word):
            rest[:1] = []
        elif not (word.isdigit() and rest and rest[0].startswith(">")):
            operands.append(word)
    return all(word.startswith("-") and word not in ("--help", "--version") for word in operands)


def split_keywords(words):
    """Split off the leading shell keywords; return them and the command words."""
    for i, word in enumerate(words):
        if word == "function":
            return words, []
        if word not in OPENERS | CLOSERS | PREFIXES:
            return words[:i], words[i:]
    return words, []


# Inside a block, function, or $(...), stdin may come from outside, so only the top level is judged.
# A `case` pattern closes a parenthesis it never opened, so `esac` restores the count from before the `case`.
blocks, parens, before_case, piped, words = 0, 0, [], False, []
for token in tokens + ["\n"]:
    if not re.fullmatch(r"[;&|()\n]+", token):
        words.append(token)
        continue
    operator = token.strip("\n")
    if words or operator:
        keywords, words = split_keywords(words)
        for keyword in keywords:
            blocks = max(0, blocks + (keyword in OPENERS) - (keyword in CLOSERS))
            if keyword == "case":
                before_case.append(parens)
            elif keyword == "esac" and before_case:
                parens = before_case.pop()
        # A background job gets /dev/null as stdin, so it cannot wait.
        waits = operator != "&" and "(" not in operator and reads_nothing(words)
        if waits and not piped and blocks == 0 and parens == 0:
            print("Blocked: `cat` here has no file, redirect, or pipe, so it waits for stdin forever and the rest "
                  "of the command never runs. Remove that `cat` and run the command again.", file=sys.stderr)
            sys.exit(2)
        piped = operator in ("|", "|&")
    parens = max(0, parens + token.count("(") - token.count(")"))
    words = []
PY
