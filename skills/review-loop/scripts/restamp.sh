#!/usr/bin/env bash
# Restamps the review marker (and the PR body's Self-review sha) after a rebase that left
# every reviewed patch unchanged. See review-loop SKILL.md, "Restamp after a rebase".
# Usage: bash restamp.sh <base-ref> [pr-number]     e.g. bash restamp.sh origin/develop 654
# Exit 0: restamped. Exit 1: some patch changed, was added, or was dropped - nothing written.
# Exit 2: usage or setup error (no reviewed sha, base not fetched, gh view/edit failed, PR body without the sha line) - nothing written.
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
  pr_body="$(gh pr view "$pr" --json body -q .body)" || { echo "gh pr view $pr failed; nothing written" >&2; exit 2; }
  reviewed="$(printf '%s\n' "$pr_body" | sed -n 's/.*<!-- pr-review: sha=\([0-9a-f]*\) -->.*/\1/p' | head -1)"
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

if ! diff="$(git range-diff --no-color "$base" "$reviewed" HEAD 2>&1)"; then
  echo "$diff" >&2
  echo "range-diff failed for base $base; fetch it or run a review round" >&2
  exit 2
fi
echo "$diff"

# Status column of each range-diff header line: '=' same patch, '!' changed, '<' dropped, '>' new.
not_same="$(printf '%s\n' "$diff" | grep -E '^ *([0-9]+|-): +[0-9a-f-]+ ([!<>]) ' || true)"
if [ -n "$not_same" ]; then
  echo
  echo "not restamped - these patches differ from the reviewed ones:"
  echo "$not_same"
  exit 1
fi

body_file="$(mktemp)"
trap 'rm -f "$body_file"' EXIT
if [ -n "$pr" ]; then
  body="$(gh pr view "$pr" --json body -q .body)" || { echo "gh pr view $pr failed; nothing written" >&2; exit 2; }
  printf '%s\n' "$body" | sed "s/<!-- pr-review: sha=[0-9a-f]* -->/<!-- pr-review: sha=$head -->/" > "$body_file"
  if ! grep -q "<!-- pr-review: sha=$head -->" "$body_file"; then
    echo "PR #$pr body has no replaceable <!-- pr-review: sha=<lowercase hex> --> line; nothing written" >&2
    exit 2
  fi
fi

if [ -n "$pr" ]; then
  gh pr edit "$pr" --body-file "$body_file" >/dev/null || { echo "gh pr edit $pr failed; nothing written" >&2; exit 2; }
  echo "PR #$pr Self-review sha -> $head"
fi

mkdir -p "$root/.claude"
echo "$head" > "$marker"
echo "marker: $reviewed -> $head"
