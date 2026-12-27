# 02: Let the implementer stop a command that waits for stdin

**What to build:** the implementer is told to wait for any command that moves to the background and never stop it, so a hung command holds the ticket forever. It checks a moved command once. When the command waits for stdin, it stops it, fixes it, and runs it again. Any other moved command keeps the current rule: wait, no second copy, no polling.

**Blocked by:** None (can start immediately)

**Model:** haiku - one line in one file, same shape as the shell rules around it

**Status:** done

- [x] The implementer's shell rules name the one check, the stdin case, and what to do in it
- [x] The rules against a second copy and against polling still hold

