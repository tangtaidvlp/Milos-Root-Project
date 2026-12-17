# Tasks: Ahead Planning

**Input**: `specs/F028-ahead-planning/` (spec, plan, research, data-model, contracts/api.md, quickstart)
**Tests**: included (project rule: nothing is done until tests pass; BE test strategy in `ms-personal-routine-manager/CLAUDE.md`).
Paths: `BE` = `ms-personal-routine-manager/`, `J` = `BE/src/main/java/com/tom/payment/routinemanager`, `T` = `BE/src/test/java/com/tom/payment/routinemanager`, `FE` = `ui-personal-routine-manager/src/features`.

## Phase 1: Setup

None: worktree and branches exist; no new dependency or schema.

## Phase 2: User Story 1 - Start a future day's plan (P1) 🎯 MVP

**Goal**: future day with no plan → blank board with centred "Plan this day"; pressing it creates the day from the default routine.
**Independent test**: open tomorrow → button (Timeline and Circle); press → default tasks shown; reload keeps them.

- [x] T001 [P] [US1] Create `FE/daily/components/PlanAheadPrompt.tsx`: blank area filling the board space, centred content. Props `{ limitReached: boolean; aheadPlanDays: number | null; isPlanning: boolean; failed: boolean; onPlan: () => void }`. Within limit: `ui-btn ui-btn-primary` button "Plan this day" (disabled + "Planning..." while `isPlanning`). `limitReached`: text "You've reached the limit of future days planning ({aheadPlanDays} days ahead)." and no button. `failed`: `<p role="alert">Couldn't plan this day. Nothing was changed.</p>`. Styles next to existing `dr-*` page CSS (see FE `.claude/rules/styling.md`).
- [x] T002 [P] [US1] In `FE/daily/hooks/useDailyPlan.ts` add `planDay()`: sets `isPlanning`, clears `planFailure`, calls `ensureDailyRoutine(userId, date)` and `show(result)`; on error logs and sets `planFailure` to `date`. No undo step. Return `planDay, isPlanning, planFailure`.
- [x] T003 [US1] In `FE/daily/pages/DailyRoutinePage.tsx`: `unplanned = isFuture && plan.routine && !plan.routine.id && !plan.loadError`. When `unplanned` (single layout), render `PlanAheadPrompt` instead of `<Board>`; hide `+ Add task`, the FAB and Reset day. Keep header, date nav and board view switch. `limitReached=false` for now (US2 sets it).
- [x] T004 [US1] Tests in `FE/daily/pages/DailyRoutinePage.test.tsx`: future day with `id: null` routine → button shown, no Add task; click → `ensureDailyRoutine` called with that date and tasks render; failure → alert text; future day with an id → board shown, no prompt; today/past unchanged.

**Checkpoint**: `cd ui-personal-routine-manager && pnpm lint && pnpm build && pnpm test` green.

## Phase 3: User Story 2 - Limit on how far ahead (P1)

**Goal**: only today+1..today+N can be planned (N = `app.ahead-planning.days`, default 7); server refuses beyond; UI shows the limit message.
**Independent test**: N=7: today+7 → button; today+8 → message; POST for today+8 → 400, no row.

- [x] T005 [P] [US2] Create `J/config/AheadPlanningProperties.java`: `@ConfigurationProperties("app.ahead-planning") record AheadPlanningProperties(int days)` (javadoc like `ReflectionProperties`). Add to `BE/src/main/resources/application.yml` under `app:` with comment `# F028: days ahead a plan can be created; env APP_AHEAD_PLANNING_DAYS` → `ahead-planning: days: 7`.
- [x] T006 [P] [US2] In `J/funcs/DayRules.java` add `static boolean isBeyondPlanningLimit(LocalDate date, LocalDate today, int days)` = `date.isAfter(today.plusDays(days))`. Unit cases in `T/unit/DayRulesTest.java`: today, today+N (false), today+N+1 (true), past (false), N=0.
- [x] T007 [US2] In `J/service/DailyRoutineService.java` `createDailyRoutineFromDefault`: first statement, if `DayRules.isBeyondPlanningLimit(date, userTimeService.today(user), aheadPlanning.days())` → `throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Days more than " + days + " days ahead can't be planned")`. Inject `AheadPlanningProperties`. Don't touch other methods.
- [x] T008 [US2] `J/dto/AppConfigView.java` add `int aheadPlanDays`; `J/api/AppConfigController.java` fills it from `AheadPlanningProperties`.
- [x] T009 [US2] Component tests: `T/component/DailyRoutineComponentTest.java` — POST `/api/routine-manager/daily-routine/{userId}?date=` for today+7 → 200 with template tasks; today+8 → 400 ApiError message as above and no row stored. Reset (`POST .../{date}/reset`) for missing today+8 → 400. `T/component/AppConfigComponentTest.java` — body has `aheadPlanDays: 7`. Use the test clock/today the existing tests use.
- [x] T010 [US2] FE: `FE/app-config/api/appConfig.ts` `AppConfig` adds `aheadPlanDays: number`; `FE/app-config/hooks/useAppConfig.ts` returns `{ reflectionEnabled, aheadPlanDays: config?.aheadPlanDays ?? null }` (update doc comment); update `useAppConfig.test.ts` and the `useAppConfig` mock in `DailyRoutinePage.test.tsx`.
- [x] T011 [US2] `FE/daily/pages/DailyRoutinePage.tsx`: `limitReached = aheadPlanDays !== null && daysBetween(todayValue, selectedDate) > aheadPlanDays` (whole calendar days, via `parseDateInputValue`; put `daysBetween` in `FE/daily/utils/dateInput.ts`). Pass to `PlanAheadPrompt`. Test in `DailyRoutinePage.test.tsx`: today+8 with N=7 → message, no button; today+7 → button.

**Checkpoint**: `cd ms-personal-routine-manager && ./gradlew test` and FE commands green.

## Phase 4: Polish

- [x] T012 [P] `BE/.claude/rules/routines-and-tasks.md` "Creating days": add F028 line (any create of a missing day beyond `today + app.ahead-planning.days` → 400; existing days unaffected; spec `../specs/F028-ahead-planning/`). `BE/.claude/rules/reflection.md`: app-config returns `{reflectionEnabled, aheadPlanDays}`.
- [x] T013 Run quickstart.md automated checks (BE `./gradlew test`; FE `pnpm lint && pnpm build && pnpm test`).

## Dependencies

- US1: T001, T002 [P] → T003 → T004.
- US2: T005, T006 [P] → T007 → T008 → T009 (BE); T010 → T011 (FE, after T003).
- BE (T005–T009) and FE US1 (T001–T004) can run in parallel.
- Polish after both stories.

## Implementation Strategy

MVP = US1 (FE only, uses existing endpoint). Then US2 (limit, BE + FE). Two Sonnet agents in parallel: BE (T005–T009, T012) and FE (T001–T004, T010–T011).
