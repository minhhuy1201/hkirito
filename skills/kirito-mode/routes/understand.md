# Route: understand

Read-only. Change nothing, except the notes file that `research` writes.

- **How does it work?** Run `how`.
- **Show me the flow** (business flow, data flow, screen connections, one request's path): run `flow-map` in repository mode.
- **Why is it this way?** Run `why`.
- **How does an outside system behave** (a library, a vendor API, a spec): run `research`, then read the file it writes before you answer.
- **Help me understand it** (a subsystem, a diff, a change), or both of the above: run `explain`.
- **Learn a whole new topic over several sessions:** suggest the user run `/learn`. It is user-only; do not invoke it.

End with the answer and the `file:line` evidence. If the user then wants a change, re-route with `Route:`.
