# Data model: F021 Buddy shared context

Schema: Hibernate `ddl-auto` in dev/test; prod gets `ms-personal-routine-manager/db/F021-buddy-shared-context.sql` (idempotent, additive). No backfill (dev phase). Depends on F020's schema (`users.time_zone`, `users.created_at`, `activity_record`, `daily_task.routine_item_id`).

## 1. `noticed_item` (new)

One pattern for one user. Insert/update/delete by the daily check; status change by the user's clear.

| Column | Type | Rules |
|---|---|---|
| `id` | UUID PK | generated |
| `user_id` | UUID, not null | owner; plain column (no JPA relation). Prod FK → `users(id) ON DELETE CASCADE` |
| `kind` | VARCHAR(24), not null | `REPEATED_DROP`, `NO_PLAN_DAYS`, `COMPLETION_CHANGE`, `ALWAYS_DONE` (persisted ids, never rename) |
| `subject_key` | VARCHAR(64), not null | routine item id (drop / always done), `ALL` (no plan), `UP`/`DOWN` (completion) |
| `subject_name` | VARCHAR(255), null | routine item's latest task name (F020 `routineItems[].name`); null for other kinds |
| `text` | VARCHAR(300), not null | from `NoticedItemText` templates; never from the model |
| `status` | VARCHAR(8), not null | `ACTIVE`, `CLEARED` |
| `noticed_on` | DATE, not null | user's local date when it (re)became active |
| `cleared_on` | DATE, null | user's local date of the clear; set only when `CLEARED` |

Unique `ux_noticed_item_user_kind_subject (user_id, kind, subject_key)` (also serves lookups by user).

### Lifecycle (`funcs/NoticedItemRules.reconcile`, research R8)

| Row now | Pattern today | Result |
|---|---|---|
| none | holds | insert `ACTIVE`, `noticed_on` = today |
| `ACTIVE` | holds | update `text`, `subject_name`; keep `noticed_on` |
| `ACTIVE` | gone | delete |
| `CLEARED` | holds with ≥ threshold evidence days after `cleared_on` | `ACTIVE`, `noticed_on` = today, `cleared_on` = null |
| `CLEARED` | otherwise | keep; delete once `cleared_on` < today − 7 |
| any | — user clears | `CLEARED`, `cleared_on` = user's today (already cleared: no change) |

## 2. `users` (changed)

| Column | Type | Rules |
|---|---|---|
| `noticed_checked_on` | DATE, null | user's local date of the last successful pattern check; `@JsonIgnore`. Null = never checked |

## 3. `user_setting` (new key, no DDL)

| Key | Value | Default | Validation |
|---|---|---|---|
| `showBuddyNoticed` | JSON boolean | `true` | booleans only, else 400 `showBuddyNoticed must be true or false` |

Persisted key: never rename.

## 4. F020 repositories used / extended

| Repository | Method | New? |
|---|---|---|
| `ActivityRecordRepository` (F020) | `findByUserIdAndActorAndOccurredAtGreaterThanEqualOrderByOccurredAtDesc(UUID, ActivityActor, Instant, Limit)` | new method |
| `DailyReflectionRepository` | `findByUser_IdAndFeedbackTextIsNotNullOrderByReflectionDateDesc(UUID, Limit)` | new method |
| `UserRepository` (F020 has `findDistinctTimeZones()`) | `findToCheckInZone(zone, today)` / `findToCheckWithoutZone(today)`: `noticed_checked_on is null or < :today` | new methods |
| `NoticedItemRepository` | `findByUserIdAndStatusOrderByNoticedOnDescIdAsc`, `findByUserId`, `findByIdAndUserId` | new |

## 5. Buddy context (built per call, not stored)

`BuddyPrompt(UUID userId, String systemText)`; sections and budget in [contracts/buddy-context.md](contracts/buddy-context.md).

## 6. Configuration (`application.yml`)

| Key | Default |
|---|---|
| `app.buddy.context.max-chars` | `12000` |
| `app.buddy.context.history-days` | `7` |
| `app.buddy.context.reflection-notes` | `3` |
| `app.buddy.context.buddy-changes` | `15` |
| `app.noticed.cron` | `0 */15 * * * *` |
| `app.noticed.drop-days` | `3` |
| `app.noticed.no-plan-days` | `2` |
| `app.noticed.completion-change-points` | `20` |
| `app.noticed.completion-min-tasks` | `5` |
| `app.noticed.always-done-days` | `5` |
