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

### SC-002 script (excerpt; T041 completes the 20 rows and adds the 5 SC-001 cases)

| Page in view | Message | Expected target |
|---|---|---|
| Today, Fri | add yoga at 18:00 | Fri plan |
| Today, Fri | move gym to 7 | Fri plan |
| Reflection, Tue | I skipped reading | Tue reflection |
| Personal Target | move it to later | asks |
| Default routine, Weekend | add brunch at 11 | Weekend routine |
| Reflection, Tue | move tomorrow's gym to 7:00 | tomorrow's plan |
