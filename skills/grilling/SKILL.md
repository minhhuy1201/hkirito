---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---
<!-- vendored from mattpocock/skills@dc4eb4d (MIT), modified: tree scoped to the stated goal, side ideas listed apart, see THIRD_PARTY.md -->

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

**Side ideas** (not questions, no answer needed)
- <idea> - ➡️ <your recommendation>
```

Word each question so "yes" accepts your recommended answer.

Root the tree in the goal the user stated. The frontier holds only the decisions that goal needs. Side branches - adjacent improvements, edge cases, ideas the goal does not need - are still worth surfacing: close each round with one **Side ideas** list, one line each with your recommendation; they are not questions and need no answer. The next round goes ahead without them; the user pulls in any they want, and a pulled-in idea joins the tree.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. A reference the user already gave - a client deck, the requirement's own wording - is a fact: match it and keep its terms as written. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch the goal needs visited, every fact looked up, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.
