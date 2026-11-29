# Contract: Apply task changes (F018)

Applies one undo/redo step to one routine in a single transaction: every change is saved, or none is.

## Endpoints

| Method + path | Routine |
|---|---|
| `POST /api/routine-manager/daily-routine/{userId}/{date}/task-changes` | The user's plan for `date` (ISO `YYYY-MM-DD`) |
| `POST /api/v1/default-routine/users/{userId}/task-changes?type=DAILY\|WEEKEND` | The user's default routine of that type (`type` defaults to `DAILY`) |

## Request

```json
{
  "create": [
    { "name": "Gym", "description": null, "startTime": "07:00", "durationMinutes": 60,
      "color": "green", "overlay": false, "completed": true }
  ],
  "update": [
    { "id": "6f1c…", "name": "Read", "description": "Book club", "startTime": "21:00",
      "durationMinutes": 30, "color": "#33AA77", "overlay": true, "completed": false }
  ],
  "delete": ["9b2e…"]
}
```

- Omitted or null lists count as empty. An empty request returns `200 {"createdIds": []}`.
- `create`: `id` is ignored. A null `color` stays null: no colour is assigned and the routine's colour cursor doesn't move. A null `overlay` becomes `false`, and a null `completed` becomes `false`.
- `update`: `id` is required. Every field is replaced except `color`, `overlay` and `completed`, which keep the stored value when null.
- `completed` is ignored for default routines.
- Order of work: delete, then update, then create. The 3-task cap is checked once on the result, for created tasks and tasks whose start or duration changed.

## Responses

| Status | When | Body |
|---|---|---|
| 200 | Applied | `{"createdIds": ["…", …]}` (same order as `create`) |
| 400 | Over 500 changes; an id twice across update+delete; update without id; name missing or > 255; description > 255; start missing; duration outside 1–1440; invalid colour; bad date or `type` | `ApiError` |
| 401 | No or invalid token (auth profiles) | `ApiError` |
| 403 | `{userId}` isn't the signed-in user | `ApiError` "Access denied" |
| 404 | Unknown user; no routine for that date/type ("Daily routine not found" / "Default routine not found"); an update/delete id that isn't a task of this routine ("Task not found") | `ApiError` |
| 409 | The result would put more than 3 tasks in one minute | `ApiError` "A time slot can hold at most 3 tasks." |

Every non-200 response leaves the routine unchanged.

## Compatibility

Additive: no existing endpoint changes. The UI uses these endpoints only for undo and redo.
