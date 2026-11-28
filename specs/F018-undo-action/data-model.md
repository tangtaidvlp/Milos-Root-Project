# Data Model: Undo and redo routine changes (F018)

No database change. The history lives in frontend memory; the backend adds request/response records.

## Frontend (`features/undo/types/undo.ts`)

| Type | Fields | Notes |
|---|---|---|
| `TaskSnapshot` | `id: string`, `name`, `description: string \| null`, `startTime` "HH:mm", `durationMinutes`, `color: string \| null`, `overlay: boolean`, `completed?: boolean` | One task as the server returned it. `description` ''/undefined → null, `color` undefined → null. `completed` only for daily tasks. Never `endTime`. |
| `TaskChange` | `before: TaskSnapshot \| null`, `after: TaskSnapshot \| null` | Added = `before` null; removed = `after` null; changed = both (same id, some field differs). |
| `UndoStep` | `label: string`, `changes: TaskChange[]` (≥ 1) | One user action or Buddy reply on one routine. |
| `RoutineHistory` | `undo: UndoStep[]` (oldest → newest, ≤ 10), `redo: UndoStep[]` (next redo last) | Immutable; replaced on every change so `useSyncExternalStore` snapshots stay stable. |
| `TaskChanges` | `create: TaskInput[]`, `update: (TaskInput & { id })[]`, `delete: string[]` | Request body (see contract). `TaskInput` = snapshot fields without `id`. |

Store: `Map<historyKey, RoutineHistory>`. Keys: `"<userId>:daily:<YYYY-MM-DD>"`, `"<userId>:default:weekday|weekend"`.

### Transitions
- **record(before, after, label?)**: diff → no changes ⇒ nothing. Otherwise push to `undo` (drop the oldest past 10) and clear `redo`.
- **undo**: top `undo` step → request = inverse:
  - added → delete `after.id`;
  - removed → create from `before`;
  - changed → update to `before`.

  On success, remap each removed task's old id to its new id in every step of this history, then move the step to `redo`. On failure the history is unchanged.
- **redo**: top `redo` step → request = forward:
  - added → create from `after`;
  - removed → delete `before.id`;
  - changed → update to `after`.

  On success, remap and move the step back to `undo`.
- **clear**: on sign-out and session loss, all keys are dropped.

## Backend (`dto/`)

| Record | Fields | Rules (`funcs/TaskChangeRules`, service) |
|---|---|---|
| `TaskChangesRequest` | `List<RoutineTaskInput> create`, `List<RoutineTaskInput> update`, `List<UUID> delete` | Null lists = empty; at most 500 items in total; an id at most once across `update` + `delete` |
| `RoutineTaskInput` | `UUID id`, `String name`, `String description`, `LocalTime startTime` ("HH:mm"), `Integer durationMinutes`, `String color`, `Boolean overlay`, `Boolean completed` | `name` required, ≤ 255; `description` ≤ 255; `startTime` required; duration 1–1440; non-null `color` must be valid; `id` required on update, ignored on create; null `overlay` = false on create / keep on update; `completed` daily only (null = false on create / keep on update) |
| `TaskChangesResult` | `List<UUID> createdIds` | Same order as `create` |

Entities (`DailyTask`, `RoutineTaskTemplate`) and tables are unchanged.
