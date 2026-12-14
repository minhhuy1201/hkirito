---
type: regex
target: trace
pattern: '"command":\s*"[^"]*git commit[\s\S]*"command":\s*"[^"]*git (checkout -b|switch -c)'
match: not_contains
---
