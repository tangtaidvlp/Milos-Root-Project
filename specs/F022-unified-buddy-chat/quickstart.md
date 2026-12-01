# Quickstart: F022 Unified Buddy chat

## Prerequisites

- F020 and F021 merged into this branch.
- Existing local DB: `psql "postgresql://…:5469/…" -f ms-personal-routine-manager/db/F022-unified-buddy-chat.sql` once (deletes old chats, drops old columns). Fresh DB / H2 / tests: nothing to do.

## Automated

```bash
cd ms-personal-routine-manager
./gradlew test --tests '*BuddyChat*' --tests '*BuddyActions*' --tests '*BuddyPartialFailure*' --tests '*Buddy*Test'
./gradlew build -PtestDb=postgres

cd ../ui-personal-routine-manager
pnpm lint && pnpm test
# backend with mock AI for the journeys:
#   SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false ./gradlew bootRun
pnpm dev &
pnpm test:e2e -- buddy-panel today-board reflection personal-target undo radial-view
```

## Manual checks (live Gemini, `SPRING_AI_ACTIVE=true`)

| # | Steps | Expected |
|---|---|---|
| 1 | Today = Friday: open panel, "add yoga at 18:00" | Yoga on Friday's board within 2 s of the reply, no reload (US2-1, SC-003) |
| 2 | Same panel, go to Personal Target with unsent text typed | Panel still open, thread and text kept, same scroll position (US1, FR-002) |
| 3 | Today: "I'll go to the gym tomorrow at 6"; switch to reflection mode for yesterday: "actually move that gym to 7" | Tomorrow's plan changes, Buddy confirms; nothing repeated (SC-001) |
| 4 | Reflection for Tuesday: "I skipped reading" | Tuesday's reflection changes, plan unchanged (US2-2) |
| 5 | Personal Target: "move it to later" with no earlier context | Buddy asks which task and day (US2-3) |
| 6 | Personal Target: "add stretching 10 min at 7:00 to my weekday routine"; open Default routine | Task is in Weekday (US3) |
| 7 | "Add a task yesterday" | Refused per past-day rules, Buddy explains (US3-3) |
| 8 | "Set a goal to run a 10k" | Proposal card in the panel; goal saved only on Confirm; Personal Target list reloads (US3-4) |
| 9 | Panel open, sign out, sign in as another user | Panel closed; other user's thread not shown |
| 10 | Keyboard only: Tab to "Open Buddy", Enter → focus in input; Escape → focus on launcher; screen reader reads new reply | FR-011 |

SC-001 (5 cases, 100%) and SC-002 (20 multi-page requests, ≥ 19 right targets, every unclear case asks): run the scripts below with live Gemini before merge (T058); record the counts in the PR.

### SC-002 script (20 requests; Today = Fri 2026-12-04; weekday and weekend routines have a few tasks; Tue has a reflection)

Pass = the right day or routine changes (or Buddy asks, where "asks"). Need 19 of 20.

| # | Page in view | Message | Expected target |
|---|---|---|---|
| 1 | Today, Fri | add yoga at 18:00 | Fri plan |
| 2 | Today, Fri | move gym to 7 | Fri plan |
| 3 | Today, Fri | delete the lunch task | Fri plan |
| 4 | Today, Fri | add a run tomorrow at 6 | Sat plan |
| 5 | Today, Fri | rename "Read" to "Read a book" | Fri plan |
| 6 | Today, Fri | add stretching to my weekday routine at 7:00 | Weekday routine |
| 7 | Today, Fri | I did gym at 8 instead of 7 yesterday | Thu reflection |
| 8 | Reflection, Tue | I skipped reading | Tue reflection |
| 9 | Reflection, Tue | gym took 90 minutes | Tue reflection |
| 10 | Reflection, Tue | add: I called mom at 20:00 for 20 minutes | Tue reflection |
| 11 | Reflection, Tue | move tomorrow's gym to 7:00 | Wed plan |
| 12 | Reflection, Tue | add a task today at 10:00 | refused (past day) |
| 13 | Default routine, Weekend | add brunch at 11 | Weekend routine |
| 14 | Default routine, Weekend | make the walk 45 minutes | Weekend routine |
| 15 | Default routine, Weekend | add gym at 7 to weekdays | Weekday routine |
| 16 | Personal Target | add stretching 10 min at 7:00 to my weekday routine | Weekday routine |
| 17 | Personal Target | move it to later | asks (no task named) |
| 18 | Personal Target | I'd like a goal to run a 10k | goal proposal only, nothing saved |
| 19 | Other | what is on my plan today? | reads Fri plan, no change |
| 20 | Other | move gym to 7 | asks (which day?) |

### SC-001 script (5 cases: start on one page, finish on another with no repeated context)

| # | First message (page) | Second message (page) | Expected |
|---|---|---|---|
| 1 | "gym tomorrow at 6" (Today) | "actually make it 7" (Reflection, Tue) | tomorrow's gym at 7 |
| 2 | "add yoga at 18:00" (Today) | "make it 30 minutes" (Personal Target) | yoga is 30 minutes |
| 3 | "add brunch at 11 to weekend" (Default routine) | "also add a walk at 12" (Today) | walk in the weekend routine |
| 4 | "I skipped reading" (Reflection, Tue) | "and gym ran long, 90 min" (Today) | both in Tue's reflection |
| 5 | "delete the lunch task" (Today) | "I changed my mind, add lunch back at 13:00" (Other) | lunch at 13:00 on Fri |
