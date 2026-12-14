#!/usr/bin/env bash
# Restamps the review marker (and the PR body's Self-review sha) after a rebase that left
# every reviewed patch unchanged. See review-loop SKILL.md, "Restamp after a rebase".
# Usage: bash restamp.sh <base-ref> [pr-number]     e.g. bash restamp.sh origin/develop 654
# Exit 0: restamped. Exit 1: some patch changed, was added, or was dropped - nothing written.
# Exit 2: usage or setup error.
set -euo pipefail

base="${1:-}"
pr="${2:-}"
if [ -z "$base" ]; then
  echo "usage: restamp.sh <base-ref> [pr-number]" >&2
  exit 2
fi

root="$(git rev-parse --show-toplevel)"
marker="$root/.claude/.pr-review-passed"
head="$(git rev-parse HEAD)"

reviewed=""
if [ -f "$marker" ]; then reviewed="$(tr -d '[:space:]' < "$marker")"; fi
if [ -z "$reviewed" ] && [ -n "$pr" ]; then
  reviewed="$(gh pr view "$pr" --json body -q .body | sed -n 's/.*<!-- pr-review: sha=\([0-9a-f]*\) -->.*/\1/p' | head -1)"
fi
if [ -z "$reviewed" ]; then
  echo "no reviewed sha: $marker is missing and no PR body sha was found" >&2
  exit 2
fi
if ! git cat-file -e "$reviewed^{commit}" 2>/dev/null; then
  echo "reviewed sha $reviewed is not in this clone; fetch it or run a review round" >&2
  exit 2
fi
if [ "$reviewed" = "$head" ]; then
  echo "HEAD $head is already the reviewed sha; nothing to restamp"
  exit 0
fi

diff="$(git range-diff --no-color "$base" "$reviewed" HEAD)"
echo "$diff"

# Status column of each range-diff header line: '=' same patch, '!' changed, '<' dropped, '>' new.
not_same="$(printf '%s\n' "$diff" | grep -E '^ *([0-9]+|-): +[0-9a-f-]+ ([!<>]) ' || true)"
if [ -n "$not_same" ]; then
  echo
  echo "not restamped - these patches differ from the reviewed ones:"
  echo "$not_same"
  exit 1
fi

mkdir -p "$root/.claude"
echo "$head" > "$marker"
echo
echo "marker: $reviewed -> $head"

if [ -z "$pr" ]; then exit 0; fi
body_file="$(mktemp)"
trap 'rm -f "$body_file"' EXIT
body="$(gh pr view "$pr" --json body -q .body)"
if ! printf '%s' "$body" | grep -q '<!-- pr-review: sha='; then
  echo "PR #$pr body has no <!-- pr-review: sha=... --> line; marker updated, body left as is" >&2
  exit 2
fi
printf '%s\n' "$body" | sed "s/<!-- pr-review: sha=[0-9a-f]* -->/<!-- pr-review: sha=$head -->/" > "$body_file"
gh pr edit "$pr" --body-file "$body_file" >/dev/null
echo "PR #$pr Self-review sha -> $head"
