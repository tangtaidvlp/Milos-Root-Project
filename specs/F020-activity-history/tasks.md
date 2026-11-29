# Tasks: Activity history (F020)

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: required by the constitution (II): a component test per main flow, a unit test per core rule; FE Vitest units for pure logic, Playwright for the touched journey. Write each story's tests first and see them fail.

## Format

`- [ ] T### [P?] [US#?] [BE|FE|ROOT] Description with path`

- **[BE]** = `ms-personal-routine-manager/`, **[FE]** = `ui-personal-routine-manager/`, **[ROOT]** = root repo.
- Paths: `be/` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/`, `bt/` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/`, `fe/` = `ui-personal-routine-manager/`.

## Two developers

- **BE developer**: T001–T006, then T007–T013 (US1), T020–T026 (US2), T027–T034 (US3), T035–T038.
- **FE developer**: T014–T019 (US1), then T039. Starts at once from [contracts/time-zone-api.md](contracts/time-zone-api.md); fakes `features/settings/api/userSettings.ts` in unit tests.
- **BE→FE dependency**: only `PUT /api/v1/users/{userId}/time-zone`. FE e2e T018 needs T009 + T011 running locally. FE does not use `GET …/activity/days`.

---

## Phase 1: Setup

- [X] T001 [BE] Create idempotent prod script `ms-personal-routine-manager/db/F020-activity-history.sql` (header like `db/F013-personal-goals.sql`): `ALTER TABLE users ADD COLUMN IF NOT EXISTS time_zone VARCHAR(64)`, `ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE`; `ALTER TABLE daily_task ADD COLUMN IF NOT EXISTS routine_item_id UUID` (no FK); `CREATE TABLE IF NOT EXISTS activity_record` (`id UUID PK`, `user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE`, `plan_date DATE NOT NULL` (field `day`; DAY is reserved in H2), `kind VARCHAR(16) NOT NULL`, `actor VARCHAR(8) NOT NULL`, `task_id UUID`, `task_name VARCHAR(255)`, `detail VARCHAR(255)`, `occurred_at TIMESTAMP WITH TIME ZONE NOT NULL`); indexes `ix_activity_record_user_time (user_id, occurred_at)`, `ix_activity_record_time (occurred_at)`, `ix_daily_routine_user_date (user_id, date)` (not unique), `ix_daily_task_routine (daily_routine_id)`. No backfill.
- [X] T002 [P] [BE] Add config to `ms-personal-routine-manager/src/main/resources/application.yml`: `app.plan-sweep.cron: "0 */15 * * * *"`, `app.activity.retention-days: 90`, `app.activity.retention-cron: "0 30 3 * * *"`.

## Phase 2: Foundational (BE, blocks all BE stories)

- [X] T003 [BE] Entity changes: `be/model/User.java` add `timeZone` (`@Column(name = "time_zone", length = 64)`, nullable) and `createdAt` (`Instant`, `created_at`, nullable, `@JsonIgnore`); `be/model/DailyTask.java` add `routineItemId` (`UUID`, `routine_item_id`, nullable, `@JsonIgnore`) and `@Table(indexes = @Index(name = "ix_daily_task_routine", columnList = "daily_routine_id"))`; `be/model/DailyRoutine.java` add `@Table(indexes = @Index(name = "ix_daily_routine_user_date", columnList = "user_id, date"))` (not unique).
- [X] T004 [BE] Create `be/model/ActivityKind.java` (`ADDED, CHANGED, DONE, NOT_DONE, REMOVED, DAY_RESET`), `be/model/ActivityActor.java` (`USER, BUDDY`), `be/model/ActivityRecord.java` (fields and limits per data-model §4; `user_id` plain UUID column, enums `@Enumerated(STRING)`, both indexes in `@Table`), and `be/repository/ActivityRecordRepository.java` with `@Modifying @Query` bulk `deleteByOccurredAtBefore(Instant cutoff)` returning the count.
- [X] T005 [P] [BE] Pure rule `be/funcs/UserZoneRules.java`: `parse(String)` → `Optional<ZoneId>` (blank, > 64 chars or unknown → empty), `zoneOf(String stored, ZoneId fallback)`, `today(Clock, String stored)`; with `bt/unit/UserZoneRulesTest.java` (valid id, null/invalid → fallback, +14 and −11 zones give different dates for one instant, length limit).
- [X] T006 [BE] Create `be/service/UserTimeService.java`: `zone(User)`, `today(User)`, `today(UUID userId)` (loads user), `updateTimeZone(User, String)` (`@Transactional`; invalid → 400 `Unknown time zone`; writes only when changed). Uses `Clock` + `UserZoneRules`.

**Checkpoint**: BE foundation ready.

---

## Phase 3: User Story 1 – The day follows the user's clock (P1) 🎯 MVP

**Goal**: "today", past/future rules and the day's plan creation use the user's zone (FR-001, FR-002).

**Independent test**: user zone `Pacific/Kiritimati`, clock at `2026-11-18T12:00:00Z`: GET Today without date returns 2026-11-19 with routine tasks; reset of 2026-11-18 → 400.

### Tests (BE)

- [X] T007 [US1] [BE] `bt/component/TimeZoneComponentTest.java`: PUT valid zone → 204 and stored; same zone again → 204; blank / unknown / 65 chars → 400 `ApiError` message `Unknown time zone`; another user → 403; unknown user → 404; no token → 401. With clock `2026-11-18T12:00:00Z`: zone `Pacific/Kiritimati` → `GET /api/routine-manager/daily-routine/{id}` (no date) returns date 2026-11-19 with the routine's tasks; reset of 2026-11-18 → 400 `Past days can't be reset`; reflection on 2026-11-19 allowed; zone `Pacific/Pago_Pago` → reflection POST for 2026-11-19 → 400 (future). User with no zone keeps server-zone behaviour (existing tests stay green).
- [X] T008 [US1] [BE] `bt/component/PlanSweepComponentTest.java`: users in `Pacific/Kiritimati`, `Pacific/Pago_Pago` and no zone; clock `2026-11-18T12:00:00Z`; `POST /api/support/cron/spawn-daily-task` → each user has a daily routine for its own local date (2026-11-19 / 2026-11-18 / server date) with the routine's tasks; a second trigger creates no second routine.

### Implementation (BE)

- [X] T009 [US1] [BE] `be/dto/TimeZoneRequest.java` (record `timeZone`) and `PUT /time-zone` in `be/api/UserSettingsController.java` → `currentUserGuard.requireUser` then `UserTimeService.updateTimeZone`, 204 (contract [time-zone-api.md](contracts/time-zone-api.md)).
- [X] T010 [US1] [BE] `be/service/UserService.java`: inject `Clock`; `createUserAndDefaultRoutine` sets `createdAt = clock.instant()`.
- [X] T011 [US1] [BE] Replace every "today" `LocalDate.now(clock)` with `UserTimeService.today(...)`: `be/api/DailyRoutineController.java` (default date), `be/service/DailyRoutineService.java` (`getOrCreateDailyRoutine`, `resetToDefault`), `be/service/reflection/ReflectionService.java` (`requireNotFuture` takes the user), `be/api/AIController.java` (reflection chat), `be/service/aitools/DailyRoutineAiTools.java` (past-day rule), `be/service/GeminiAiChatService.java` and `be/service/reflection/GeminiReflectionAiService.java` ("Today's date"). Leave `AiRateLimiter` and `CronSupportController.triggeredAt` on the server clock.
- [X] T012 [US1] [BE] Zone-aware sweep: `be/repository/UserRepository.java` add `findDistinctTimeZones()` and two queries for users without a `DailyRoutine` on a date (`timeZone = :zone` / `timeZone is null`, `not exists` subquery); `be/service/DailyRoutineService.java` `spawnDailyRoutineForUser(User, LocalDate)`; rewrite `be/service/cronjobs/DailyTaskSpawningJob.java`: `@Scheduled(cron = "${app.plan-sweep.cron}")`, per zone compute local today with `UserZoneRules`, spawn each missing user in its own transaction, catch and `log.warn` per user (SLF4J, remove `System.err`).
- [X] T013 [US1] [BE] Run `./gradlew test` (H2): T005, T007, T008 and all existing tests pass.

### Frontend (FE, parallel with all BE work)

- [ ] T014 [P] [US1] [FE] `fe/src/lib/timeZone.ts`: `deviceTimeZone()` (`Intl.DateTimeFormat().resolvedOptions().timeZone`, `''` → `null`) and `shouldSendTimeZone(current, lastSent)`; unit tests `fe/src/lib/timeZone.test.ts`.
- [ ] T015 [US1] [FE] `saveTimeZone(userId, timeZone)` in `fe/src/features/settings/api/userSettings.ts`: `PUT /api/v1/users/${userId}/time-zone` with `{ timeZone }` via `apiRequest`.
- [ ] T016 [US1] [FE] `fe/src/features/settings/hooks/useTimeZoneSync.ts`: `syncTimeZone(userId)` (sends when `shouldSendTimeZone`, remembers the value only on success, logs and swallows errors), `resetTimeZoneSync()`, and `useTimeZoneSync(userId)` (on `visibilitychange` → visible, calls `syncTimeZone`). Unit tests `useTimeZoneSync.test.ts` with `vi.mock('../api/userSettings.ts')`: sends once, skips unchanged, resends after device zone change, retries after a failed send, resets on `resetTimeZoneSync`.
- [ ] T017 [US1] [FE] `fe/src/features/auth/hooks/useAuthSession.ts`: in `startSession` await `syncTimeZone(id)` in parallel with `fetchOnboardingStatus` before the user is set; call `resetTimeZoneSync()` on sign-out and when the refresh fails; call `useTimeZoneSync(user?.id)` inside `useAuthSession` (it owns the user). Update `useAuthSession.test.ts`.
- [ ] T018 [P] [US1] [FE] `fe/src/features/daily/hooks/useSelectedDate.ts`: export pure `followToday(selected, previousToday, currentToday)` (moves to the new today only when `selected === previousToday`); re-read today on a timer to the next local midnight and on `visibilitychange`. Tests in `useSelectedDate.test.ts` (on today → follows; on another date → stays).
- [ ] T019 [US1] [FE] `fe/e2e/today-board.spec.ts`: new test with `test.use({ timezoneId: 'Pacific/Kiritimati' })`: after sign-in the app sent `PUT …/time-zone` with `Pacific/Kiritimati`, and Today shows the device-local date with the routine's tasks. **Needs BE T009 + T011.**

**Checkpoint**: US1 done on both sides.

---

## Phase 4: User Story 2 – Every plan change is remembered (P1)

**Goal**: one record per plan change with actor, saved with the change (FR-003, FR-004, FR-009, FR-010).

**Independent test**: one change of each kind by the user and by Buddy → one record each with the right actor; a refused change → none.

### Tests (BE)

- [X] T020 [P] [US2] [BE] `bt/unit/ActivityChangeRulesTest.java`: completion false→true `DONE`, true→false `NOT_DONE`; time change → `CHANGED` with `detail` `start 06:00→07:00; duration 30→45`; name change `name Run→Jog`; colour/description/overlay listed by name; time + completion → `CHANGED` + `DONE`; no change → empty; `detail` truncated to 255.
- [X] T021 [US2] [BE] `bt/component/ActivityHistoryComponentTest.java` (check rows via `ActivityRecordRepository`): REST add (`ADDED`), PUT done / not done / time change / no-op (no row), DELETE (`REMOVED`), `task-changes` (delete + update + create), reset (`DAY_RESET`, `task_id` null) — each with actor `USER`, correct `day`, `task_name`, `user_id` = routine owner. 4th task in one slot → 409 and no new row; invalid duration → 400 and no row. Buddy: ensure tomorrow's routine, call `DailyRoutineAiTools.addDailyTasks` with 2 tasks → 2 `ADDED` rows actor `BUDDY`; Buddy update and delete → `BUDDY`. Retention: seed a row 91 days old and one 89 days old, `POST /api/support/cron/activity-retention` → only the old one is gone.

### Implementation (BE)

- [X] T022 [P] [US2] [BE] Pure rule `be/funcs/ActivityChangeRules.java`: record `TaskSnapshot(name, description, startTime, durationMinutes, completed, color, overlay)` with `of(DailyTask)`; `changes(before, after)` → `List<Change(ActivityKind kind, String detail)>` per data-model §4 table.
- [X] T023 [US2] [BE] `be/service/activity/ActivityRecorder.java` (`@Transactional(propagation = MANDATORY)`, uses `Clock`): `added(DailyTask, actor)`, `removed(DailyTask, actor)`, `changed(TaskSnapshot before, DailyTask after, actor)`, `dayReset(User, LocalDate, actor)`; `user_id`/`day` from `task.getDailyRoutine()`; batch via `saveAll`.
- [X] T024 [US2] [BE] `be/service/DailyRoutineService.java`: add `ActivityActor actor` to `addDailyTasks`, `updateDailyTasks`, `deleteDailyTasks`; record in those and in `applyTaskChanges` (actor `USER`: deletes → `REMOVED`, updates → snapshot before `applyUpdate`, creates → `ADDED` after save) and `resetToDefault` (`DAY_RESET`, also when the day is created by the reset). Day creation from the routine records nothing.
- [X] T025 [US2] [BE] Pass the actor: `be/api/DailyRoutineController.java` → `USER`; `be/service/aitools/DailyRoutineAiTools.java` → `BUDDY`; `be/config/AiRoutineFunctions.java` → `BUDDY` (signature only; deleted in F021).
- [X] T026 [US2] [BE] Retention: `be/service/cronjobs/ActivityRetentionJob.java` (`@Scheduled(cron = "${app.activity.retention-cron}")`, deletes `occurred_at < clock.instant() − retention-days`, logs the count); trigger `POST /api/support/cron/activity-retention` in `be/api/CronSupportController.java` (same response shape as `spawn-daily-task`).

**Checkpoint**: US2 done; T020, T021 pass.

---

## Phase 5: User Story 3 – Each finished day has an outcome (P1)

**Goal**: per-day done/dropped/no plan and per-routine-item counts for ≤ 90 days (FR-005–FR-008, FR-010).

**Independent test**: 7 simulated days, "Run 6:00" skipped on 3, one empty day → 3 drops and 1 `NO_PLAN`.

### Tests (BE)

- [X] T027 [P] [US3] [BE] `bt/unit/DayOutcomeRulesTest.java`: done/dropped split; missing routine and zero tasks → `NO_PLAN`; range clipped to `[firstDay, yesterday]`, empty when nothing left; null `firstDay` → no lower bound; per item `planned/done/dropped` and latest name; unlinked tasks not in `routineItems`; ordering (days by date, items by dropped desc then name).
- [X] T028 [US3] [BE] `bt/component/DayOutcomesComponentTest.java`: set clock to 2026-11-11 before registering; routine "Run 6:00" + "Read"; for 7 days (`clock.setToday`) open Today (plan created) and mark tasks done by script: "Run 6:00" left undone on 3 days, one day cleaned up (all tasks deleted) → `NO_PLAN`, one day a task removed (not dropped), one day reset (copies count). Then rename "Run 6:00" in the routine and delete "Read" from it. On 2026-11-18 `GET /api/v1/users/{id}/activity/days?from=2026-11-11&to=2026-11-18` → 7 days, `Run 6:00` dropped 3 with the day's name, 1 `NO_PLAN`; mark a past task done → outcome updates. Refusals: `from > to` and 91-day range → 400 `ApiError`; another user → 403; no token → 401.

### Implementation (BE)

- [X] T029 [US3] [BE] `be/service/DailyRoutineService.java` `copyTemplateTasks`: set `routineItemId = source.getId()`.
- [X] T030 [US3] [BE] `be/repository/DailyTaskRepository.java`: one JPQL projection query `(date, name, completed, routineItemId)` for tasks of the user's routines (`dailyRoutine.user.id = :userId`) with `date between :from and :to`. A date with no rows is `NO_PLAN` (missing routine and zero tasks are the same outcome), so no routine query is needed.
- [X] T031 [P] [US3] [BE] Pure rule `be/funcs/DayOutcomeRules.java` and DTO records `be/dto/DayOutcomesView.java` (`from, to, days[date, status, done[name, routineItemId], dropped[…]], routineItems[routineItemId, name, planned, done, dropped]`) per [activity-days-api.md](contracts/activity-days-api.md).
- [X] T032 [US3] [BE] `be/service/activity/ActivityHistoryService.java` `dayOutcomes(User, LocalDate from, LocalDate to)` (`@Transactional(readOnly = true)`): 400 when missing, `from > to` or > 90 days (`Range must be at most 90 days`); clip with `UserTimeService.today(user)` and `createdAt` in the user's zone; query; `DayOutcomeRules`. Public for F021/F023.
- [X] T033 [US3] [BE] `be/api/ActivityController.java`: `GET /api/v1/users/{userId}/activity/days` with `@DateTimeFormat(iso = DATE)` params; `CurrentUserGuard.requireUser`.
- [X] T034 [US3] [BE] Run `./gradlew test`: T027, T028 and all tests pass.

**Checkpoint**: all stories done.

---

## Phase 6: Polish

- [X] T035 [P] [BE] Update `ms-personal-routine-manager/docs/test-flows.md` (new classes, flows, `activity-retention` trigger).
- [X] T036 [P] [BE] Update `ms-personal-routine-manager/CLAUDE.md`: user time zone + "today" rule, activity history (kinds, actor, recorder), day outcomes endpoint, routine item link, 15-min sweep, retention, `db/F020-activity-history.sql` in the schema list, new endpoints in the table.
- [X] T037 [BE] `./gradlew build -PtestDb=postgres` green.
- [X] T038 [BE] Check SC-005: run `DailyRoutineComponentTest` and `TaskChangesComponentTest` on Postgres on `main` and on this branch, 3 runs each; the branch's median must be within 10% (else batch the record inserts, e.g. `hibernate.jdbc.batch_size`). Note the result in the PR. **Result (Postgres, 3 runs each, summed test time of both classes): main 6.8–7.1 s, branch 6.4–6.7 s, no slowdown.**
- [ ] T039 [FE] Update `ui-personal-routine-manager/CLAUDE.md` (time zone sync at session start and on tab visible; Today follows local midnight); run `pnpm build && pnpm lint && pnpm test` and `pnpm test:e2e -- today-board`.
- [ ] T040 [ROOT] After BE and FE merge, update the submodule pointers on the root branch and run [quickstart.md](quickstart.md) manual checks 1–3.

---

## Dependencies

- T001–T002 → T003–T006 → BE stories. US1 (T007–T013), US2 (T020–T026) and US3 (T027–T034) can run in that order or US2/US3 in parallel after T006; US3's T028 relies on T011 (today in user zone) and T029.
- Within DailyRoutineService, T011 → T012 → T024 → T029 touch the same file: do them in order.
- FE T014–T018 depend on nothing in BE; T019 needs T009 + T011; T039 after T019.
- T040 after T037, T038 and T039.

## Parallel examples

- BE: T005 ‖ T002; T020 ‖ T022 ‖ T027 ‖ T031 (different files).
- FE: T014 ‖ T018, then T015 → T016 → T017.
- BE dev on US2/US3 while FE dev does T014–T018.

## Implementation strategy

MVP = US1 (time zone on both sides): fixes the day boundary the rest depends on. Then US2 (recording), then US3 (outcomes). Each story ends with its tests green.
