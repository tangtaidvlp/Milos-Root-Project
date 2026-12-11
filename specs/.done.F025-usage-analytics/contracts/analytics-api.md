# GET /api/v1/users/{userId}/analytics?days={7|30}

Owner only (`CurrentUserGuard`): 403 otherwise. `days` other than 7 or 30 → 400 `ApiError`.

Range: the `days` finished local days before today, clipped to the account's first day. Previous range: the same length just before it.

## 200

```json
{
  "from": "2026-12-04",
  "to": "2026-12-10",
  "finishedDays": 7,
  "completionRate": 80,
  "previousCompletionRate": 74,
  "done": 20,
  "dropped": 5,
  "noPlanDays": 1,
  "appUseDays": 6,
  "days": [
    { "date": "2026-12-04", "status": "PLANNED", "done": 4, "dropped": 1 }
  ],
  "mostDropped": [ { "name": "Run 6:00", "dropped": 4, "planned": 6 } ],
  "alwaysDone":  [ { "name": "Meditate", "planned": 6 } ],
  "bestWeekday":    { "day": "MONDAY", "completionRate": 95 },
  "hardestWeekday": { "day": "SATURDAY", "completionRate": 61 }
}
```

- `finishedDays` = 0 → `days` empty, rates null: FE shows the empty state.
- `completionRate` = done ÷ (done + dropped), rounded; null when both are 0. `previousCompletionRate` null when the previous range has no planned tasks.
- `mostDropped`: ≤3 routine items with dropped ≥ 2, most first. `alwaysDone`: ≤3 with planned ≥ 3 and dropped = 0. Name = latest name in range.
- `bestWeekday` / `hardestWeekday`: null unless every weekday has ≥2 planned finished days in range.
- `status`: `PLANNED` | `NO_PLAN`. No-plan days are excluded from rates.
- Low-use note: FE shows it when `appUseDays * 2 < finishedDays`.
