# Quickstart: validate F020

## Automated

```bash
cd ms-personal-routine-manager
./gradlew test --tests '*TimeZoneComponentTest' --tests '*ActivityHistoryComponentTest' \
  --tests '*DayOutcomesComponentTest' --tests '*PlanSweepComponentTest'
./gradlew test --tests 'com.tom.payment.routinemanager.unit.*'
./gradlew test -PtestDb=postgres          # full suite, like CI

cd ../ui-personal-routine-manager
pnpm lint && pnpm test
pnpm test:e2e -- today-board              # backend + pnpm dev running
```

## Manual (local profile, server in your own zone)

1. **Time zone (US1, SC-002)**: start backend and UI. In Chrome DevTools → Sensors, set location/time zone to one whose date differs from yours (e.g. `Pacific/Kiritimati`). Reload. Network shows `PUT …/time-zone` 204. Today shows the device date with the routine's tasks (not an empty day). Leave the page open over the device's midnight: it moves to the new date.
2. **History (US2, SC-004)**: add, edit, mark done, undo, delete a task, reset the day; ask Buddy to add two tasks for tomorrow. Check:
   ```sql
   select kind, actor, task_name, detail, day from activity_record order by occurred_at;
   ```
   One row per change, Buddy's two `ADDED` rows have actor `BUDDY`. A refused change (4th task in one slot → 409) adds no row.
3. **Outcomes (US3, SC-003)**: `DayOutcomesComponentTest` is the scripted check (7 simulated days, "Run 6:00" skipped on 3, one empty day). Manually, after using the app for a few days:
   ```bash
   curl "localhost:8080/api/v1/users/<id>/activity/days?from=2026-11-11&to=2026-11-17"
   ```
   Expect 3 drops for "Run 6:00" in `routineItems` and one `NO_PLAN` day. See [contracts/activity-days-api.md](contracts/activity-days-api.md).
4. **Retention**: `POST /api/support/cron/activity-retention`; rows older than 90 days are gone.

## Prod

Apply `ms-personal-routine-manager/db/F020-activity-history.sql` before the new backend image starts.
