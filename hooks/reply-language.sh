#!/usr/bin/env bash
# Stop hook: when the user's last message is Vietnamese and the reply written since then is
# long English prose, keep the turn going and ask for the reply in Vietnamese
# (CLAUDE-huykrito.md, "Reply in Vietnamese in chat"). Code blocks and inline code do not count.
#
# Wiring: hooks.Stop (see hooks/settings-snippet-reply-language.json).
# Output on a miss: {"decision": "block", "reason": "<rewrite the last reply in Vietnamese>"}
# Always exits 0; a malformed payload or a missing transcript prints nothing.
set -uo pipefail

HOOK_INPUT="$(cat)" python3 - <<'PY'
import json, os, re

MIN_PROSE_CHARS = 200
# Skip flags match skills/retro/scripts/extract.mjs. Unlike it, slash-command args count as the ask and
# <bash-input> is injected.
INJECTED_PREFIXES = ("<local-command-", "<system-reminder>", "<task-notification>", "<bash-input>",
                     "<bash-stdout>", "<bash-stderr>", "base directory for this skill", "stop hook feedback")
SKIPPED_FLAGS = ("isMeta", "isCompactSummary", "isVisibleInTranscriptOnly")
COMMAND_ARGS = re.compile(r"<command-args>(.*?)</command-args>", re.S)
VIETNAMESE = re.compile(r"([ăâđêôơưàáảãạèéẻẽẹìíỉĩịòóỏõọùúủũụỳýỷỹỵ]|[\u1ea0-\u1ef9])")

try:
    data = json.loads(os.environ.get("HOOK_INPUT") or "")
    if not isinstance(data, dict) or data.get("stop_hook_active") is not False:
        raise SystemExit(0)
    transcript = data.get("transcript_path")
    if not isinstance(transcript, str) or not os.path.isfile(transcript):
        raise SystemExit(0)
    lines = open(transcript, encoding="utf-8").read().splitlines()
except (Exception, SystemExit):
    raise SystemExit(0)


def text_of(content):
    if isinstance(content, str):
        return content
    if not isinstance(content, list):
        return ""
    return "\n".join(p.get("text", "") for p in content if isinstance(p, dict) and p.get("type") == "text")


ask, reply = None, []
for raw in lines:
    try:
        entry = json.loads(raw)
    except ValueError:
        continue
    if not isinstance(entry, dict) or any(entry.get(flag) for flag in SKIPPED_FLAGS) or "toolUseResult" in entry:
        continue
    text = text_of((entry.get("message") or {}).get("content"))
    if entry.get("type") == "user":
        stripped = text.strip()
        if stripped.lower().startswith("<command-"):
            match = COMMAND_ARGS.search(stripped)
            stripped = match.group(1).strip() if match else ""
        if stripped and not stripped.lower().startswith(INJECTED_PREFIXES):
            ask, reply = stripped, []
    elif entry.get("type") == "assistant" and ask is not None:
        reply.append(text)

if ask is None or not VIETNAMESE.search(ask.lower()):
    raise SystemExit(0)
prose = re.sub(r"(```.*?```)", " ", "\n".join(reply), flags=re.S)
prose = re.sub(r"(`[^`\n]*`)", " ", prose)
if len(prose.strip()) < MIN_PROSE_CHARS or VIETNAMESE.search(prose.lower()):
    raise SystemExit(0)

reason = ("Reply language: the user wrote in Vietnamese and your reply is in English. "
          "Rewrite the last reply in Vietnamese (CLAUDE.md, Reply in Vietnamese in chat), keeping code, "
          "commands, and technical terms as they are.")
print(json.dumps({"decision": "block", "reason": reason}))
PY
exit 0
