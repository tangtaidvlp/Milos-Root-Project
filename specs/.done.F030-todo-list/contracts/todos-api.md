# API: To-dos

Base `/api/v1/users/{userId}/todos`. JWT; `CurrentUserGuard` (404 unknown user, 403 someone else's). Errors are `ApiError`. Another user's or a missing to-do → 404 `To-do not found`.

| Method | Path | Body | Reply |
|---|---|---|---|
| GET | `` | | 200 `{ todos: Todo[], limit }`, all open, newest first |
| GET | `/done?page=0` | | 200 `{ todos: Todo[], hasMore }`, 50 per page, last completed first |
| GET | `/{id}` | | 200 `Todo` |
| POST | `` | `TodoRequest` | 201 `Todo`; 409 at the limit |
| PUT | `/{id}` | `TodoRequest` (replaces every field and all steps) | 200 `Todo` |
| PUT | `/{id}/done` | `{ done: boolean }` | 200 `Todo`; 409 when reopening at the limit |
| PUT | `/{id}/schedule` | `{ date: "yyyy-MM-dd", startTime: "HH:mm" }` | 200 `Todo`; 400 past day; 409 done, unplanned day or a full time slot |
| DELETE | `/{id}/schedule` | | 200 `Todo`; removes the linked block, no-op without one |
| DELETE | `/{id}` | | 204 |

```text
TodoRequest { title, notes?, dueDate?, priority?, durationMinutes?, categoryId?, steps?: [{ text, done }] }
Todo        { id, title, notes, dueDate, priority, durationMinutes, categoryId, steps: [{ text, done }],
              done, completedAt, createdAt, scheduled: { taskId, date, startTime, durationMinutes } | null }
```

`scheduled` is the linked block, also when its day has passed.

## Messages (mirrored in `todoRules.ts`)

`Title is required.` · `Title must be 255 characters or fewer.` · `Notes must be 1000 characters or fewer.` · `Duration must be between 1 minute and 24 hours.` · `Priority must be HIGH, MEDIUM or LOW.` · `A to-do can have up to 50 steps.` · `Step text is required.` · `Step text must be 255 characters or fewer.` · `You can have up to {limit} open to-dos.` · `Past days can't be scheduled.` · `Plan this day first.` · `Reopen the to-do before scheduling it.`

An unreadable body (any endpoint) → 400 `Malformed request body`. A negative `page` counts as 0.

## Changed shapes

- `DailyTaskView` + `todoId: string | null`. Ignored when sent to the add and update task endpoints.
- `task-changes` `create[]` + `todoId?`: relinks when the to-do is the user's and has no block; else an ordinary task. A relinked block takes the to-do's done state. Ignored on `update[]`.
- `BuddyMessageResponse` + `todoDeletion: [{ id, title }]` (empty when none). Not stored. Confirming calls `DELETE /{id}` for each.
- `changes[]` + `{ scope: "TODO" }`.

## Buddy tools (`TodoAiTools`)

| Tool | Does |
|---|---|
| `listTodos(done)` | open to-dos, or the last 50 done |
| `addTodos(todos)` | all or nothing |
| `updateTodo(id, fields, clearFields)` | null or blank keeps a field; `clearFields` empties optional ones |
| `setTodosDone(ids, done)` | all or nothing |
| `scheduleTodo(id, date, startTime)` / `unscheduleTodo(id)` | same rules as the API |
| `proposeTodoDeletion(ids)` | records the proposal, deletes nothing |

The user comes from the tool context, never from the model.
