# Tasks: Usage analytics

**Input**: [spec.md](spec.md), [plan.md](plan.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: Included. The spec's success criteria and [quickstart.md](quickstart.md) name them; the constitution requires passing tests.

**Paths**:
- `BE` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager`
- `BT` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager`
- `FE` = `ui-personal-routine-manager/src`

**Verify**: BE `cd ms-personal-routine-manager && ./gradlew test` (H2; follow `ms-personal-routine-manager/CLAUDE.md` Testing strategy, update `docs/test-flows.md`); FE `cd ui-personal-routine-manager && npm test && npm run lint && npm run build`.

## Format: `[ID] [P?] [Story] Description`

---

## Phase 1: Setup

- [X] T001 Create branch `F025-usage-analytics` in `ms-personal-routine-manager/` and `ui-personal-routine-manager/` from `main`

---

## Phase 2: Foundational (blocks all stories)

- [X] T002 Write `ms-personal-routine-manager/src/main/resources/db/migration/V2__usage_analytics.sql`: `alter table daily_task alter column completed drop not null`; create table `app_event` (`id uuid not null primary key`, `user_id uuid not null` FK `users(id)`, `kind varchar(24) not null check (kind in ('APP_OPENED','BUDDY_MESSAGE','BUDDY_UNDONE','REFLECTION_WRITTEN','GOAL_EDITED','ROUTINE_EDITED'))`, `occurred_at timestamp(6) with time zone not null`, `local_date date not null`, `local_time time not null`); indexes `(user_id, occurred_at)` and `(occurred_at)`; replace the noticed-item `kind` CHECK (V1:144) to add `'BUDDY_UNDONE'`. No backfill
- [X] T003 [P] Create `AppEventKind` enum (comment "Persisted by name: never rename.") in `BE/model/AppEventKind.java` and `AppEvent` entity (fields per data-model.md, no text column) in `BE/model/AppEvent.java`
- [X] T004 [P] Create `AppEventRepository` in `BE/repository/AppEventRepository.java`: `existsByUserIdAndKindAndOccurredAtAfter`, `findByUserIdAndOccurredAtGreaterThanEqual`, distinct `local_date` of `APP_OPENED` for a user between two dates, bulk `deleteByOccurredAtBefore`
- [X] T005 Change `DailyTask.completed` to `Boolean` (nullable) in `BE/model/DailyTask.java`; `DailyTaskView.completed` to `Boolean` in `BE/dto/DailyTaskView.java`; `DayTaskRow.completed` to `Boolean` in `BE/funcs/DayTaskRow.java`
- [X] T006 Create `TaskDoneRules` in `BE/funcs/TaskDoneRules.java`: `outcomeDone(Boolean c)` = `!Boolean.FALSE.equals(c)`; `shownDone(Boolean c, LocalDate date, LocalTime end, LocalDate today, LocalTime now)` = `c` if non-null, else `date < today || (date == today && !end.isAfter(now))`
- [X] T007 Fix every `completed` writer/reader for nullable: `BE/service/DailyRoutineService.java` (:154 copy → `null`; :205 `getCompleted()`; :303 new task → `input.completed()`), `BE/service/aitools/DailyRoutineAiTools.java` (:78, :153), `BE/funcs/ActivityChangeRules.java` (`Objects.equals`; DONE when after is `TRUE`, NOT_DONE when `FALSE`, no record when `null`), `BE/service/BuddyContextService.java:148` and `BE/service/aitools/BuddyReadService.java:53` use `TaskDoneRules.shownDone` with the user's zone
- [X] T008 `DayOutcomeRules` (`BE/funcs/DayOutcomeRules.java` :56, :57, :74) classify done/dropped with `TaskDoneRules.outcomeDone`
- [X] T009 [P] Unit tests: `BT/unit/TaskDoneRulesTest.java` (null/true/false × past/today-passed/today-future); extend the existing `DayOutcomeRules` and `ActivityChangeRules` tests for untouched = done, `false` = dropped, `null` writes no record
- [X] T010 [P] FE: `DailyTask.completed: boolean | null` in `FE/features/daily/types/dailyRoutine.ts`; create `FE/features/daily/utils/taskDone.ts` with `shownDone(task, date, now)` and `nextCompleted(task, date, now)` (shown → passed ? `false` : `null`; not shown → `true`) + `taskDone.test.ts`
- [X] T011 FE: `FE/features/daily/hooks/useDailyPlan.ts`: board/radial tasks carry `completed = shownDone(...)`; `toggleComplete` (:123) sends `nextCompleted`; `completedOf` (:86) returns the stored value (`?? null`); create (:101) sends `null`. Keep `FE/features/undo/utils/undoHistory.ts:32` compiling with `null`

**Checkpoint**: `./gradlew test` and `npm test && npm run build` pass; a passed untouched task shows ticked.

---

## Phase 3: User Story 1 - See how my days went (P1) 🎯 MVP

**Goal**: Analytics page with figures, low-use note and "What Buddy noticed".

**Independent Test**: Seeded 30 finished days → `GET /analytics?days=7|30` and the page show the expected numbers (SC-001).

- [X] T012 [P] [US1] Create `AnalyticsView` record in `BE/dto/AnalyticsView.java` exactly as [contracts/analytics-api.md](contracts/analytics-api.md)
- [X] T013 [US1] Create pure `AnalyticsRules.compute(DayOutcomesView current, DayOutcomesView previous, int appUseDays)` in `BE/funcs/AnalyticsRules.java`: rates rounded, null when no done+dropped; mostDropped ≤3 with dropped ≥2; alwaysDone ≤3 with planned ≥3 and dropped = 0; weekdays only when every weekday has ≥2 planned finished days; no-plan excluded from rates
- [X] T014 [US1] Unit test `BT/unit/AnalyticsRulesTest.java`: seeded 30 days (every figure), 7-day case 20 done / 5 dropped → 80, empty range, weekday hidden, account younger than range
- [X] T015 [US1] Create `AnalyticsService` in `BE/service/AnalyticsService.java`: today from `UserTimeService`; `historyService.dayOutcomes` for current and previous range; app-use days from `AppEventRepository`; `@Transactional(readOnly = true)`
- [X] T016 [US1] Create `AnalyticsController` in `BE/api/AnalyticsController.java`: `GET /api/v1/users/{userId}/analytics?days=`, `CurrentUserGuard.requireUser`, 400 `ApiError` unless days ∈ {7, 30}
- [X] T017 [US1] Component test `BT/component/AnalyticsComponentTest.java` (extends `BaseComponentTest`, refusals via `error(HttpStatus.X)`): 200 shape, 400 on `days=14`, 403 for another user
- [X] T018 [P] [US1] FE types + API: `FE/features/analytics/types/analytics.ts`, `FE/features/analytics/api/analytics.ts` (`fetchAnalytics(userId, days)` via `apiRequest`)
- [X] T019 [US1] FE page `FE/features/analytics/pages/AnalyticsPage.tsx` + components in `FE/features/analytics/components/` per mockup https://claude.ai/artifact/PbqpduJyRMuPLaEUAddLEW: range toggle, stat cards (completion + delta, done·dropped + no-plan days, app use), day bars, most dropped / always done, weekday card (hidden when null), low-use note when `appUseDays * 2 < finishedDays`, empty state when `finishedDays = 0`, "Based on N finished days" when `finishedDays < days`; mount `BuddyNoticedSection` when `showBuddyNoticed` (same guard as `PersonalTargetPage.tsx:296`). Use existing `ui-card` classes and design tokens
- [X] T020 [US1] Remove `BuddyNoticedSection` from `FE/features/personal-target/pages/PersonalTargetPage.tsx` (:6, :296) and update `FE/features/personal-target/CLAUDE.md:24`; remove `badge: 'Soon'` in `FE/components/layout/navEntries.ts:17`
- [X] T021 [US1] FE test `FE/features/analytics/pages/AnalyticsPage.test.tsx`: figures, empty state, low-use note, noticed section shown/hidden by setting

**Checkpoint**: US1 works with existing data (app use shows 0 until US2).

---

## Phase 4: User Story 2 - Key app events are recorded (P1)

**Goal**: The 6 events are stored once each, never breaking the action.

**Independent Test**: Do each action once → one row per kind with correct local date/time; second app open within 30 min → no new row (SC-003).

- [X] T022 [P] [US2] Create `AppEventRequest(AppEventKind kind)` in `BE/dto/AppEventRequest.java`
- [X] T023 [US2] Create `AppEventService.record(User, AppEventKind)` in `BE/service/AppEventService.java`: local date/time from `UserTimeService.zone(user)` and `Clock`; skip `APP_OPENED` if one exists in the last 30 min
- [X] T024 [US2] Create `AppEventController` in `BE/api/AppEventController.java`: `POST /api/v1/users/{userId}/events` → 204; `CurrentUserGuard`; null/unknown kind → 400 `ApiError`
- [X] T025 [US2] `ActivityRetentionJob.deleteExpired` (`BE/service/cronjobs/ActivityRetentionJob.java:31`) also deletes `app_event` older than `retention-days`
- [X] T026 [US2] Component test `BT/component/AppEventsComponentTest.java` (extends `BaseComponentTest`, refusals via `error(HttpStatus.X)`): each kind stored once with local date/time; 30-min throttle; 400 unknown kind; 403 other user; retention deletes 91-day-old rows
- [X] T027 [P] [US2] FE `FE/features/app-events/api/appEvents.ts`: `recordAppEvent(userId, kind): void`, fire-and-forget, errors swallowed; `AppEventKind` union
- [X] T028 [US2] FE call sites (after success only): `FE/components/layout/AppShell.tsx` (`APP_OPENED` on mount + `visibilitychange` to visible), `FE/features/buddy-chat/components/BuddyChat.tsx:141` (`BUDDY_MESSAGE`), `FE/features/reflection/hooks/useReflectionMode.ts` :90/:91/:98 (`REFLECTION_WRITTEN`), `FE/features/personal-target/pages/PersonalTargetPage.tsx` :130/:140 and `FE/features/personal-target/components/GoalProposalCard.tsx:45` (`GOAL_EDITED`), `FE/features/default-routine/hooks/useDefaultRoutines.ts` :107/:112 (`ROUTINE_EDITED`)
- [X] T029 [US2] Export `BUDDY_CHANGES_LABEL = "Buddy's changes"` from `FE/features/undo/` and use it at `FE/features/daily/hooks/useDailyPlan.ts:155` and `FE/features/default-routine/hooks/useDefaultRoutines.ts:118`; `FE/features/undo/hooks/useUndoRedo.ts` `run('undo')` sends `BUDDY_UNDONE` after a successful undo of a step with that label (needs `userId`: pass via options)
- [X] T030 [US2] FE tests: `appEvents.test.ts` (failure swallowed), `useUndoRedo` test (Buddy step → one `BUDDY_UNDONE`; user step → none)

**Checkpoint**: Analytics "App use" fills in.

---

## Phase 5: User Story 3 - Buddy uses the user's habits (P2)

**Goal**: Habit summary in Buddy's context and the `BUDDY_UNDONE` noticed item.

**Independent Test**: Seed a week with 3 Buddy undos and evening opens → context holds the habit summary; noticed check adds the item.

- [X] T031 [P] [US3] Create pure `HabitSummaryRules.summarize(List<AppEvent> lastSevenDays)` in `BE/funcs/HabitSummaryRules.java` → `Habits(usualOpenTime, daysUsed, reflectionDays, buddyMessages, buddyUndone, lowUse)`; buckets morning 6–12, afternoon 12–18, evening 18–22, night 22–6; `lowUse = daysUsed < 4`
- [X] T032 [US3] `BE/funcs/BuddyContextPrompt.java`: add `Habits` to `Data` (:34) with one line telling Buddy that when `lowUse` is true it speaks about app use, not real life; `cutOne` (:85) order notes → days → habits → noticed → goals; update javadoc (:59)
- [X] T033 [US3] `BE/service/BuddyContextService.java` `data()`: load last 7 days of events via `AppEventRepository`, pass `HabitSummaryRules.summarize`
- [X] T034 [US3] Add `BUDDY_UNDONE` to `BE/model/NoticedKind.java`; `NoticedPatternRules.detect` (`BE/funcs/NoticedPatternRules.java:37`) takes the local dates of `BUDDY_UNDONE` events in the last 7 days and, when there are ≥ `buddyUndone`, adds `Pattern(BUDDY_UNDONE, "ALL", null, thoseDates, buddyUndone, NoticedItemText.buddyUndone())` like `noPlan` (:72); text "I'll ask before changing your plan." in `BE/funcs/NoticedItemText.java`; add `buddy-undone: 3` under `app.noticed` in `ms-personal-routine-manager/src/main/resources/application.yml` and `NoticedProperties`; `NoticedItemService.check` (`BE/service/noticed/NoticedItemService.java:41`) loads and passes those dates. (DB CHECK extended in T002)
- [X] T035 [US3] Unit tests: `BT/unit/HabitSummaryRulesTest.java`; extend `BuddyContextPromptTest` (cut order, habits text) and `NoticedPatternRulesTest` (3 undos → item, 2 → none, blame-word check)

**Checkpoint**: All stories done.

---

## Phase 6: Polish

- [X] T036 Run full verification in both repos (see top) and fix failures
- [ ] T037 Run [quickstart.md](quickstart.md) manual checks against BE :8080 / FE :5173; note low-impact findings in `plan.md` Known limits

---

## Dependencies

- Phase 2 blocks everything. Within it: T002 → T003/T004/T005 → T006 → T007/T008 → T009; T010 → T011.
- US1 needs T004 (app-use query) only from Phase 2 events work; it does not need US2.
- US2 is independent of US1. US3 needs T003/T004; T034 is independent of T031–T033.
- BE and FE tracks run in parallel within each story.

## Parallel examples

- Phase 2: T003 ‖ T004; T009 ‖ T010.
- US1: BE T012–T017 ‖ FE T018–T021.
- US2: BE T022–T026 ‖ FE T027–T030.
- US3: T031 ‖ T034.

## Implementation strategy

MVP = Phase 2 + US1 (done-by-default + Analytics page). Then US2 (events fill app use), then US3 (Buddy). Each phase ends green on the verify commands.
