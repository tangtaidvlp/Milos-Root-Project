# Contract: changed behaviour of existing endpoints

No breaking change: the deployed UI keeps working without an update.

| Endpoint | Change |
|---|---|
| `POST /api/ai/chat/default-routine/{userId}` | Body becomes a record: only `defaultRoutine.id`, `message`, `localTime` are read; other fields (the whole routine the UI sends) are ignored. Buddy reads the routine from the database by (user, id); not the user's → 404 `Default routine not found` (unchanged) |
| `POST /api/ai/chat/daily-routine/{userId}` | Only `date`, `message`, `localTime` are read; `dailyRoutine` is ignored. Buddy reads the day's saved tasks by (user, date) |
| `POST /api/ai/chat/daily-reflection/{userId}`, `POST /api/ai/chat/personal-target/{userId}`, `POST /api/routine-manager/daily-reflection/{userId}/{date}/feedback` | No shape change; Buddy now gets the shared context ([buddy-context.md](buddy-context.md)) |
| `GET/PATCH /api/v1/users/{userId}/settings` | New key `showBuddyNoticed` (boolean, default `true`). PATCH with a non-boolean → 400 `showBuddyNoticed must be true or false`, nothing written |
| `POST /api/support/cron/noticed-check` (new; `local`, `fast`, `test` only) | Runs the pattern check now; 200 `{ok, triggeredAt, message}` like `spawn-daily-task` |

Response of every chat endpoint is unchanged: `{reply, goalProposal}`; 429 / 503 rules unchanged.

## Buddy tools (internal, the model's interface)

`addDailyTasks`, `updateDailyTasks`, `deleteDailyTasks`, `addDefaultRoutineTasks`, `updateDefaultRoutineTasks`, `deleteDefaultRoutineTasks`, `addReflectionTasks`, `updateReflectionTasks`, `deleteReflectionTasks` lose their `userId` parameter. The user comes from `ToolContext` (key `BuddyToolContext.USER_ID`), set by the server on every call; missing → the tool returns `Not done: no signed-in user.` and changes nothing.
