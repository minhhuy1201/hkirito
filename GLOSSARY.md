# hkirito

A personal Claude Code harness: skills, agents, hooks, and rules that route and check an agent's work, and learn from past sessions.

## Learning loop

**Lesson**:
A durable fact about how the agent should work, drawn from a session where the user corrected the agent or the agent searched long for something.
_Avoid_: Learning, insight, takeaway

**Signal**:
A trace in a session that a **Lesson** may exist: the user correcting the agent, the user interrupting it, or repeated tool errors. A session with no signal has nothing to learn.
_Avoid_: Trigger, flag

**Raw note**:
An entry in auto memory, written during a session without review. It is evidence for a **Lesson**, not a **Rule**.
_Avoid_: Memory rule

**Rule**:
A reviewed instruction or check in the hkirito repo or a project repo: a skill, an agent file, a hook, a `CLAUDE.md` line, or a lint.
_Avoid_: Guideline, policy

**Promotion**:
Turning a **Lesson** into a **Rule** after the user approves it.
_Avoid_: Graduation, upgrade

**Repeat**:
A **Lesson** seen at least twice across transcripts, **Raw notes**, past **Digests**, and the **Backlog**.

**Retro**:
A user-run review of one session that proposes **Promotions**.
_Avoid_: Reflect, postmortem

**Digest**:
A dated summary of every session from one day, across all projects, that also proposes **Promotions** for **Repeats**.
_Avoid_: Daily report, recap

**Backlog**:
**Lessons** not promoted yet: seen once, or routed to something hkirito does not own.
