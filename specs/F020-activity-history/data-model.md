# Data model: F020 Activity history

Schema: Hibernate `ddl-auto` in dev/test; prod gets `ms-personal-routine-manager/db/F020-activity-history.sql` (idempotent, additive). No backfill: existing rows keep nulls (dev phase).

## 1. `users` (changed)

| Column | Type | Rules |
|---|---|---|
| `time_zone` | VARCHAR(64), null | IANA zone id accepted by `ZoneId.of`. Null = never received → server zone. Written only by `PUT …/time-zone`, only when changed |
| `created_at` | TIMESTAMPTZ, null | Set once at registration by `UserService` from the injected `Clock` (not `@PrePersist`: tests run on `MutableClock`). Null for users created before F020 |

## 2. `daily_task` (changed)

| Column | Type | Rules |
|---|---|---|
| `routine_item_id` | UUID, null, no FK | Id of the `routine_task_template` the task was copied from; set only by `copyTemplateTasks` (day created from routine, reset). `@JsonIgnore`: not in API input or output. Kept when the item is renamed or deleted |

Index: `ix_daily_task_routine (daily_routine_id)`.

## 3. `daily_routine` (index only)

Index: `ix_daily_routine_user_date (user_id, date)`, **not unique** (unique is B015, after E002).

## 4. `activity_record` (new)

One plan change. Insert-only; deleted by retention after 90 days.

| Column | Type | Rules |
|---|---|---|
| `id` | UUID PK | generated |
| `user_id` | UUID, not null | owner of the routine the task belongs to (server-side, never from input). Prod FK → `users(id) ON DELETE CASCADE`; JPA plain column, no relation |
| `day` | DATE, not null | the plan's date (`daily_routine.date`) |
| `kind` | VARCHAR(16), not null | `ADDED`, `CHANGED`, `DONE`, `NOT_DONE`, `REMOVED`, `DAY_RESET` (persisted ids, never rename) |
| `actor` | VARCHAR(8), not null | `USER`, `BUDDY` (persisted ids, never rename) |
| `task_id` | UUID, null, no FK | null for `DAY_RESET` |
| `task_name` | VARCHAR(255), null | task name at that moment (after the change); null for `DAY_RESET` |
| `detail` | VARCHAR(255), null | `CHANGED` only: what changed, e.g. `start 06:00→07:00; duration 30→45; name Run→Jog; colour; description; overlay`. Truncated to 255 |
| `occurred_at` | TIMESTAMPTZ, not null | `clock.instant()` |

Indexes: `ix_activity_record_user_time (user_id, occurred_at)`, `ix_activity_record_time (occurred_at)`.

### Which change produces which records (`funcs/ActivityChangeRules`)

| Change | Records |
|---|---|
| Task created (REST add, Buddy add, undo create) | 1 `ADDED` |
| Update with completed false→true / true→false | `DONE` / `NOT_DONE` |
| Update changing name, description, start, duration, colour or overlay | 1 `CHANGED` with `detail` |
| Update changing both | `CHANGED` + `DONE`/`NOT_DONE` |
| Update with no field changed | none |
| Task deleted (REST delete, Clean up, Buddy delete, undo delete) | 1 `REMOVED` |
| Reset day | 1 `DAY_RESET` (no per-task rows) |
| Day created from routine (Today view, ensure, midnight job) | none |

All records of one request are saved in the same transaction as the change (`ActivityRecorder`, `propagation = MANDATORY`).

## 5. Day outcome (computed, not stored)

Built by `funcs/DayOutcomeRules` from the user's daily tasks in range:

- Range = `[max(from, firstDay), min(to, today − 1)]` in the user's zone; `firstDay` = local date of `users.created_at` (none when null).
- For each date in range: no routine row or zero tasks → `NO_PLAN`; else `PLANNED` with `done` (completed) and `dropped` (not completed) task lists `{name, routineItemId}`.
- Per routine item (tasks with `routine_item_id`): `planned`, `done`, `dropped` counts and `name` = name of its latest task in range.

## 6. Configuration (`application.yml`)

| Key | Default |
|---|---|
| `app.plan-sweep.cron` | `0 */15 * * * *` |
| `app.activity.retention-days` | `90` |
| `app.activity.retention-cron` | `0 30 3 * * *` |
