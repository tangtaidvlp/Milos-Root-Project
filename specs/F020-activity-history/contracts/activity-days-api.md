# Contract: day outcomes

`GET /api/v1/users/{userId}/activity/days?from=yyyy-MM-dd&to=yyyy-MM-dd` (new, `ActivityController`)

Read-only. Same data F021/F023 get in-process from `ActivityHistoryService.dayOutcomes(user, from, to)`. Not used by the UI in F020.

## Query

| Param | Rules |
|---|---|
| `from`, `to` | required ISO dates, `from ≤ to`, at most 90 days inclusive |

The answer covers `[max(from, account's first local day), min(to, yesterday)]` in the user's zone; it may be empty.

## 200 response

```json
{
  "from": "2026-11-11",
  "to": "2026-11-17",
  "days": [
    {
      "date": "2026-11-11",
      "status": "PLANNED",
      "done":    [ { "name": "Read", "routineItemId": "9b1…" } ],
      "dropped": [ { "name": "Run 6:00", "routineItemId": "4c2…" }, { "name": "Call mum", "routineItemId": null } ]
    },
    { "date": "2026-11-12", "status": "NO_PLAN", "done": [], "dropped": [] }
  ],
  "routineItems": [
    { "routineItemId": "4c2…", "name": "Run 6:00", "planned": 6, "done": 3, "dropped": 3 }
  ]
}
```

- `from`/`to` echo the effective (clipped) range; `days` ordered by date, one entry per date in it.
- `status`: `PLANNED` | `NO_PLAN` (no plan row, or zero tasks).
- `routineItems`: only items with at least one task in range, ordered by `dropped` desc then `name`; `name` = latest task name for that item in range.

## Errors (`ApiError`)

| Status | When |
|---|---|
| 400 | missing/invalid date, `from > to`, range > 90 days (message `Range must be at most 90 days`) |
| 401 | no/invalid token |
| 403 | another user |
| 404 | unknown user |
