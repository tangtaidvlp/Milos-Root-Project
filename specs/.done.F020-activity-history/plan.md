# Implementation Plan: Activity history

**Branch**: `feat/F020-activity-history` | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F020-activity-history/spec.md`

## Summary

Make "today" follow the user's device time zone, record every day-plan change with its actor, link daily tasks to the routine item they came from, and answer per-day outcomes and per-routine-item drop counts for up to 90 days. Approach: a `users.time_zone` column fed by one PUT at session start; one "today" service used by every date rule; an insert-only `activity_record` table written in the same transaction as each change; outcomes computed on read from the plan (no outcome table); the midnight job becomes a 15-minute, zone-aware sweep. Details: [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/).

## Technical Context

**Language/Version**: Java 25 (backend), TypeScript 5 strict / React 19 (frontend)

**Primary Dependencies**: Spring Boot 4.1 (Web MVC, Data JPA, Security, Scheduling); Vite 8. No new libraries.

**Storage**: PostgreSQL 17; schema by Hibernate `ddl-auto` until production phase 1, prod via `db/F020-activity-history.sql`

**Testing**: JUnit 5 component tests (`BaseComponentTest`, `MutableClock`) + unit tests; Vitest unit tests; one Playwright journey update

**Target Platform**: Linux server (EC2) + browser SPA (GitHub Pages)

**Project Type**: web application (two submodules)

**Performance Goals**: task saves within 10% of today's time (SC-005): a few extra inserts in the same transaction; outcome query = one indexed query for ≤ 90 days

**Constraints**: one daily routine per (user, date) assumed (B015 after E002); no backfill; ownership bug-0002 not fixed here

**Scale/Scope**: single backend instance; small user count; ≤ 90 days × ~20 tasks per outcome query

## Constitution Check

*Pre-research and post-design: PASS.*

| Principle | Status |
|---|---|
| I. Contract-first | New `PUT …/time-zone`, `GET …/activity/days` and changed behaviour specified in `contracts/` before code. DTOs are records; errors use `ApiError`. No breaking change: `DailyTask` JSON unchanged (`routineItemId` `@JsonIgnore`) |
| II. Testing | Component tests per flow (time zone, history recording incl. Buddy, outcomes, sweep + retention via cron support), unit tests per rule (`UserZoneRules`, `ActivityChangeRules`, `DayOutcomeRules`); FE Vitest units for pure helpers; Playwright `today-board` updated. `Clock` injected everywhere |
| III. Data changes | Additive columns/table/indexes, ddl-auto + idempotent `db/F020-activity-history.sql`. No backfill (owner: dev phase). `GET …/activity/days` has no side effects; the time zone is written by an explicit PUT. Recorder runs inside the service `@Transactional` (MANDATORY) |
| IV. Security | New endpoints use `CurrentUserGuard` (404/403). Record `user_id`/`day` come from the stored routine, never from client or model. Zone validated server-side. `routine_item_id` not client-settable. bug-0002 left as owner-scheduled known gap |
| V. AI agency | Actor `BUDDY` is set by the server-side tool path, never by model output. Tool `userId` issue stays with F021 (epic) |
| VI. Frontend | TS strict, feature folders, all HTTP via `src/lib/api.ts`; no new UI |
| VIII. Ops | Job logs via SLF4J (replaces `System.err`); config in `application.yml` |
| IX. Simplicity | No outcome table, no new library, no history UI, no "last seen" field |

## Key design

1. **Time zone flow**: device `Intl` zone → `PUT /api/v1/users/{id}/time-zone` (session start; again on tab visible if changed) → `users.time_zone` → `UserTimeService.today(user)` (fallback server zone) → every today/past/future rule, Buddy's "Today's date", and the sweep.
2. **Recording**: `DailyRoutineService` write methods take `ActivityActor`; `ActivityChangeRules` turns before/after snapshots into records; `ActivityRecorder` saves them in the caller's transaction.
3. **Outcomes**: `ActivityHistoryService.dayOutcomes(user, from, to)` → one query → `DayOutcomeRules` → `DayOutcomesView` (used by the GET endpoint now, F021/F023 in-process later).
4. **Midnight sweep**: every 15 min, per distinct zone, create today's plan for users missing it.
5. **Retention**: daily bulk delete of records older than 90 days.

## Project Structure

### Documentation (this feature)

```text
specs/F020-activity-history/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/ (time-zone-api.md, activity-days-api.md, changed-endpoints.md)
└── tasks.md
```

### Source Code

```text
ms-personal-routine-manager/                       [BE]
├── db/F020-activity-history.sql                   new
├── src/main/java/com/tom/payment/routinemanager/
│   ├── api/ ActivityController (new), UserSettingsController, DailyRoutineController,
│   │        AIController, CronSupportController   (changed)
│   ├── dto/ TimeZoneRequest, DayOutcomesView (new records)
│   ├── funcs/ UserZoneRules, ActivityChangeRules, DayOutcomeRules (new, pure)
│   ├── model/ ActivityRecord, ActivityKind, ActivityActor (new); User, DailyTask, DailyRoutine (changed)
│   ├── repository/ ActivityRecordRepository (new); UserRepository, DailyTaskRepository (changed)
│   ├── service/ UserTimeService (new); DailyRoutineService, GeminiAiChatService (changed)
│   ├── service/activity/ ActivityRecorder, ActivityHistoryService (new)
│   ├── service/aitools/ DailyRoutineAiTools (changed); config/AiRoutineFunctions (signature only)
│   ├── service/reflection/ ReflectionService, GeminiReflectionAiService (changed)
│   └── service/cronjobs/ DailyTaskSpawningJob (changed), ActivityRetentionJob (new)
├── src/main/resources/application.yml             new keys
└── src/test/java/.../ component/, unit/           new tests; docs/test-flows.md

ui-personal-routine-manager/                       [FE]
├── src/lib/timeZone.ts (+ test)                   new: deviceTimeZone, shouldSendTimeZone
├── src/features/settings/api/userSettings.ts      saveTimeZone
├── src/features/settings/hooks/useTimeZoneSync.ts new: syncTimeZone + visibility re-sync
├── src/features/auth/hooks/useAuthSession.ts      call syncTimeZone in startSession; reset on sign-out
├── src/features/daily/hooks/useSelectedDate.ts    follow the new local day (+ followToday helper/test)
└── e2e/today-board.spec.ts                        time-zone case
```

**Structure Decision**: existing two-submodule web app; backend packages and frontend feature folders as above.

## Parallel work

- **BE** and **FE** proceed in parallel from the contracts. The only BE→FE dependency is `PUT /api/v1/users/{userId}/time-zone` ([contract](contracts/time-zone-api.md)): FE codes against it with its API module faked in unit tests; the FE e2e task needs the BE endpoint running locally. FE does not use the outcomes endpoint.

## Analysis (2026-11-30)

`/speckit-analyze`: no constitution issues, FR coverage 100%. Fixed: SC-001 wording (saved tasks, 7-day test), mid-day zone change edge case, "last seen" dropped, days before the account have no outcome, "visit" defined, SC-005 check task (T038), task numbering and wording.

## Complexity Tracking

None.
