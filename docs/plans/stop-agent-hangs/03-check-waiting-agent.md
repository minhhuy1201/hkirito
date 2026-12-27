# 03: Check a waiting agent without being asked

**What to build:** when an agent reports that it is waiting on its own background work, the main session checks that work at once and tells the user what runs, for how long, and whether it is hung. In three sessions it only waited, 16 to 22 minutes, until the user asked "stuck?". Healthy waits that week lasted 8 minutes or less, so a check that finds progress is repeated after 10 minutes.

**Blocked by:** None (can start immediately)

**Model:** sonnet - adds a branching rule to a route

**Status:** done

- [x] The `feature` route holds the single definition: check, report in one line, stop what is hung, book the next check
- [x] The booked check does not contradict the route's ban on `Monitor` and polling loops
- [x] `review-loop` points to that definition for both its reviewer and its batch implementer

