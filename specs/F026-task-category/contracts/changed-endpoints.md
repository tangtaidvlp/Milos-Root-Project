# Changed endpoints

## Task shapes (default routines, daily routines, task-changes)
- `RoutineTaskView`, `DailyTaskView`: + `categoryId: uuid | null`.
- `RoutineTaskInput` (create/update in task-changes): + `categoryId: uuid | null`. Always applied; null = uncategorised. Not the owner's category → `400`.

## Analytics `GET /api/v1/users/{userId}/analytics?days=7|30`
```json
{
  "...": "F025 fields unchanged",
  "categoryTotals": [ { "categoryId": "uuid|null", "name": "Work & Study|Uncategorised", "color": "blue|null", "minutes": 1800 } ],
  "days": [ { "...": "F025 fields", "categories": [ { "categoryId": "uuid|null", "minutes": 120 } ] } ]
}
```
- Done tasks only (not marked not done). `categoryTotals` sorted by minutes desc, zero-minute categories left out. `categories` per day: same rule.

## Buddy tools (not HTTP)
- Daily and default routine add/update inputs: + optional `category` (name). Unknown → the tool returns an error and changes nothing. Update: null keeps the stored category.
