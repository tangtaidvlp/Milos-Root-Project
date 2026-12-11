# Data model: Usage analytics

Migration `V2__usage_analytics.sql`. Dev phase: no backfill.

## daily_task (changed)

| Column | Change |
|---|---|
| `completed` | `boolean` nullable (was `not null`). `null` untouched, `true` done, `false` marked not done |

Rules (`TaskDoneRules`):
- Finished day outcome: done ⇔ `completed IS DISTINCT FROM false`.
- Shown today: `completed ?? (task end ≤ now)`; past days: `completed ?? true`.

## app_event (new)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `user_id` | uuid not null | FK `users(id)` |
| `kind` | varchar(24) not null | CHECK in `AppEventKind` |
| `occurred_at` | timestamptz not null | server clock |
| `local_date` | date not null | user's zone at write |
| `local_time` | time not null | user's zone at write |

Index: `(user_id, occurred_at)`; `(occurred_at)` for retention.

`AppEventKind` (persisted by name): `APP_OPENED, BUDDY_MESSAGE, BUDDY_UNDONE, REFLECTION_WRITTEN, GOAL_EDITED, ROUTINE_EDITED`.

Rules: no free text column (FR-007); `APP_OPENED` skipped if one exists for the user within 30 min (FR-008); deleted after 90 days (FR-012).

## Not stored

- **AnalyticsView**: see [contracts/analytics-api.md](contracts/analytics-api.md).
- **Habits** (Buddy context, last 7 days): `usualOpenTime` (morning 6–12 / afternoon 12–18 / evening 18–22 / night 22–6, the most frequent bucket of `APP_OPENED.local_time`; null if none), `daysUsed`, `reflectionDays`, `buddyMessages`, `buddyUndone`, `lowUse` (`daysUsed < 4`, i.e. under half of 7).

## Changed enum

`NoticedKind` + `BUDDY_UNDONE` (no subject; text: "I'll ask before changing your plan.").
