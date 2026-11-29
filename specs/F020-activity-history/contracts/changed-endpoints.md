# Contract: changed behaviour of existing endpoints

No request or response shape changes. `DailyTask` JSON is unchanged (`routineItemId` is `@JsonIgnore`).

| Endpoint | Change |
|---|---|
| `GET /api/routine-manager/daily-routine/{userId}` (no `date`) | defaults to the user's local today |
| `GET /api/routine-manager/daily-routine/{userId}?date=` | auto-creates only when `date` is the user's local today |
| `POST …/daily-routine/{userId}/{date}/reset` | "past" = before the user's local today; writes one `DAY_RESET` record |
| `POST …/daily-routine/{routineId}/tasks` | one `ADDED` record per task (actor `USER`) |
| `PUT …/daily-routine/tasks` | `CHANGED` / `DONE` / `NOT_DONE` records per real change (actor `USER`) |
| `DELETE …/daily-routine/tasks` | one `REMOVED` record per task (actor `USER`) |
| `POST …/daily-routine/{userId}/{date}/task-changes` | records for each delete, update and create (actor `USER`) |
| Reflection endpoints, `POST /api/ai/chat/daily-reflection/{userId}` | "future" = after the user's local today |
| Buddy daily tools (Today chat) | past-day rule in the user's zone; records with actor `BUDDY`; "Today's date" in the prompt is the user's local date |
| `POST /api/support/cron/activity-retention` (new; `local`, `fast`, `test` only) | runs the retention job; 200 `{ok, triggeredAt, message}` like `spawn-daily-task` |

A request that fails (400/404/409/500) stores no record.
