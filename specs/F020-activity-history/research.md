# Research: F020 Activity history

All decisions favour the simplest design that meets the spec (constitution IX). No open questions.

## R1 – Where the user's time zone lives and how it arrives

- **Decision**: Nullable column `users.time_zone` (IANA id, ≤ 64). The UI sends it with `PUT /api/v1/users/{userId}/time-zone` at session start (sign-in and the silent refresh on page load) and again when the tab becomes visible with a different device zone. The backend writes only when the value changed. Last write wins (two devices: the most recent one wins).
- **Rationale**: "Today" is needed on many requests that already load the `User`; a column costs no extra query. The midnight job can group users by zone with one query. An explicit PUT keeps GETs free of writes (constitution III).
- **Alternatives**: a `user_setting` key (extra query on every "today" lookup, and it isn't a user choice); an `X-Time-Zone` header on every request (would make GETs write); storing "last seen" (no consumer; F023 owns last visit).

## R2 – One source of "today"

- **Decision**: Pure rule `funcs/UserZoneRules` (`zoneOf(storedZone, fallback)`, `today(clock, storedZone)`) and a thin `service/UserTimeService` (`today(User)`, `today(UUID)`, `zone(User)`). Null or unparsable stored zone → the `Clock`'s zone (server). Every current `LocalDate.now(clock)` used for "today" or past/future rules switches to it: `DailyRoutineController` (default date), `DailyRoutineService` (get-or-create, reset, spawn), `ReflectionService.requireNotFuture`, `AIController` (reflection chat), `DailyRoutineAiTools`, `GeminiAiChatService`, `GeminiReflectionAiService`.
- **Rationale**: FR-002 in one place; tests keep the injected `Clock`.
- **Mid-day zone change**: the new zone applies from the moment it is received. Stored days never move; the Today page follows the device date anyway. Delaying the new zone to "the next day" would need an extra effective-from field and would make the backend's today differ from the page's today. Spec edge case updated to match.

## R3 – Midnight job in the user's zone

- **Decision**: `DailyTaskSpawningJob` runs every 15 minutes (`app.plan-sweep.cron`, default `0 */15 * * * *`, covers :30/:45 offsets and DST). Per run: `select distinct time_zone from users`; for each zone compute local today; one query finds users in that zone (null = server zone) **without** a `daily_routine` on that date; create each user's day from the routine in its own transaction; failures logged with SLF4J (replaces `System.err`) and the loop continues.
- **Rationale**: correct local midnight for every zone; work per run is "users missing today" only (index `daily_routine(user_id, date)`), not every user one by one.
- **Alternatives**: hourly cron (misses half-hour zones); per-user scheduled tasks (over-engineering).
- **Accepted risk**: a sweep and a concurrent Today load can still create the same day twice; unchanged from today's midnight job and fixed by B015 after E002.

## R4 – Recording plan changes (actor, atomicity)

- **Decision**: Table `activity_record`. `DailyRoutineService` write methods take an `ActivityActor` (`USER` | `BUDDY`): REST controllers pass `USER`, `DailyRoutineAiTools` (and the unused legacy `AiRoutineFunctions`, deleted in F021) pass `BUDDY`. A `service/activity/ActivityRecorder` saves records with `@Transactional(propagation = MANDATORY)`, so a change and its records commit or roll back together (FR-004). `user_id` and `day` come from the task's stored routine, never from the request or model.
- **What is recorded**: ADDED, CHANGED, DONE, NOT_DONE, REMOVED per task; one DAY_RESET per reset (no per-task rows). Pure rule `funcs/ActivityChangeRules` compares a before/after snapshot: completion change → DONE/NOT_DONE; any of name, description, start, duration, colour, overlay → one CHANGED with a short `detail` (e.g. `start 06:00→07:00; duration 30→45`), so F021 can describe "Buddy moved Run". A no-op update records nothing. Creating a day from the routine (view, ensure, job) is not a change and is not recorded. Default-routine edits are out of scope (spec FR-003 is about the day plan); F021 may extend.
- **Alternatives**: thread-local actor context (hidden coupling); Hibernate listeners/Envers (new dependency, no actor info, harder to test).

## R5 – Day outcome: computed on read, not stored

- **Decision**: No outcome table. `ActivityHistoryService.dayOutcomes(user, from, to)` loads, in one query, the tasks of the user's routines in range (date, name, completed, routine_item_id) and a pure rule `funcs/DayOutcomeRules` builds: per finished day `PLANNED` (done list, dropped list) or `NO_PLAN` (no routine row or zero tasks); per routine item `planned/done/dropped` counts and its latest task name.
- **Range**: `from ≤ to`, at most 90 days, else 400. Clipped to `[account's first local day, yesterday]` in the user's zone; days before the account existed have no outcome.
- **Rationale**: FR-006/FR-007 hold by construction: removed tasks are gone from the plan (not dropped), reset copies replace the old ones, past-day completion edits show up at once, and each task keeps its own name. One indexed query (~≤ 90 × tasks/day rows).
- **Alternatives**: a nightly snapshot table (needs re-compute on past-day edits, extra job, drift).

## R6 – Routine item link

- **Decision**: `daily_task.routine_item_id` UUID, nullable, plain column without FK (same as `reflection_task.planned_task_id`), set when a day is copied from the routine (`copyTemplateTasks`). `@JsonIgnore`: never read from or written by clients (a client-sent id could point at another user's item). Tasks added by hand or by Buddy have no link. An undo that restores a deleted task creates a new task without the link (accepted: rare, only loses one count).

## R7 – Account's first day

- **Decision**: `users.created_at` (timestamptz) set on insert. Null for existing dev users (no backfill) → no lower bound for them.
- **Rationale**: without it, days before registration would show as "no plan" and trip F021's no-plan pattern for new users.

## R8 – Retention (FR-009)

- **Decision**: `ActivityRetentionJob`, daily (`app.activity.retention-cron`, default `0 30 3 * * *`), one bulk delete of `activity_record` with `occurred_at < now − app.activity.retention-days` (90). Day outcomes need no retention (they are read from the plan, capped to 90 days per query). `CronSupportController` gets a trigger (local/fast/test only) so a component test can run it.

## R9 – Read endpoint for outcomes

- **Decision**: `GET /api/v1/users/{userId}/activity/days?from&to` (read-only, `CurrentUserGuard`). F021/F023 call the service in-process; the endpoint lets the main flow be tested through the public API (constitution II) and validated in quickstart. The UI does not use it (no history screen in scope).

## R10 – Today page at local midnight (SC-002)

- **Decision**: `useSelectedDate` follows the new local date when the page was showing today and the date changes (timer to next local midnight + `visibilitychange`). Pure helper `followToday(selected, previousToday, currentToday)`.

## R11 – Indexes (only what F020 queries)

`activity_record(user_id, occurred_at)` (F021 reads by user and time), `activity_record(occurred_at)` (retention), `daily_routine(user_id, date)` non-unique (outcomes, sweep; the unique constraint is B015, after E002), `daily_task(daily_routine_id)` (outcomes join). No index on `users.time_zone` (distinct over a small table every 15 min).
