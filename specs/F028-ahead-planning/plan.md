# Implementation Plan: Ahead Planning

**Branch**: `feat/F028-ahead-planning` | **Date**: 2026-12-15 | **Spec**: [spec.md](spec.md)

## Summary

Users plan future days up to N days ahead (default 7, app config). The existing `POST /daily-routine/{userId}?date=` (`ensureDailyRoutine`) already creates a day from the default routine. BE adds the limit at the one shared create path and exposes N in `/api/v1/app-config`. FE: on a future day with no plan, replace the board with a blank area holding a centred "Plan this day" button, or the limit message.

## Technical Context

**Language/Version**: Java 25 (Spring Boot 4.1); TypeScript (React 19, Vite 8)

**Primary Dependencies**: existing only

**Storage**: PostgreSQL. No schema change.

**Testing**: BE JUnit unit (`DayRules`) + component (`DailyRoutineComponentTest`, app-config). FE Vitest (`DailyRoutinePage.test.tsx`, `useAppConfig.test.ts`)

**Target Platform**: Web SPA + REST API

**Project Type**: web (BE + FE submodules)

**Performance Goals**: no new queries (the user's today is already computed)

**Constraints**: limit enforced server-side on every create path (spec FR-003)

**Scale/Scope**: ~5 BE files, ~5 FE files, 2 rules docs

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: one rule in `DayRules`, one guard in the shared create method |
| II Clean Architecture | Pass: rule in funcs/service; DTO `AppConfigView`; FE HTTP via existing feature api files |
| III Simplicity | Pass: reuses `ensureDailyRoutine`, app-config endpoint, `useAppConfig`; no new endpoint, table or dependency |
| IV Security | Create stays owner-scoped (`userGuard`); limit is server-side, so a crafted request can't plan past N. `aheadPlanDays` is not user data |
| V Performance | No new query; one date comparison per create |

Post-design re-check: pass. No Complexity Tracking entries.

## Design

### BE (`ms-personal-routine-manager`)

1. `config/AheadPlanningProperties` record `(int days)` on `app.ahead-planning`; `application.yml` `app.ahead-planning.days: 7` (env `APP_AHEAD_PLANNING_DAYS`).
2. `funcs/DayRules.isBeyondPlanningLimit(date, today, days)`: `date.isAfter(today.plusDays(days))`.
3. `DailyRoutineService.createDailyRoutineFromDefault`: first line, if beyond the limit → `ResponseStatusException(400, "Days more than N days ahead can't be planned")`. Covers `ensureDailyRoutine` (POST), `resetToDefault` (Reset day, Buddy `copyRoutineIfEmpty`), cron and today's auto-create (never beyond). `ensureDailyRoutine` returns an existing day before reaching it (FR-007; days kept after N is lowered).
4. `AppConfigView` adds `int aheadPlanDays`; `AppConfigController` fills it.
5. Buddy: the copy-routine tool already catches exceptions and returns `"Failed to copy the routine: " + message`. No tool change.

### FE (`ui-personal-routine-manager`)

1. `app-config/api/appConfig.ts`: `AppConfig` adds `aheadPlanDays: number`. `useAppConfig` also returns `aheadPlanDays: number | null` (null while loading/error → button shown; server still enforces).
2. `useDailyPlan`: add `planDay()` → `ensureDailyRoutine` then `show(result)`; `isPlanning`, `planFailure` (date) like reset. No undo step (undo can't return a day to "unplanned").
3. `DailyRoutinePage`: `unplanned = isFuture && plan.routine && !plan.routine.id && !plan.loadError`. When `unplanned`: render `PlanAheadPrompt` in place of the board (both views); no `+ Add task`, FAB or Reset day. Days ahead = whole-day diff of `selectedDate` and `todayValue` (`useSelectedDate`); `> aheadPlanDays` → limit message, else button.
4. New `daily/components/PlanAheadPrompt.tsx`: blank area, centred button "Plan this day" (loading "Planning...") or text "You've reached the limit of future days planning (N days ahead)." Failure: `role="alert"` "Couldn't plan this day. Nothing was changed."

### Docs (same commit)

- BE `.claude/rules/routines-and-tasks.md` "Creating days": ahead limit + 400. `reflection.md` app-config line → `{reflectionEnabled, aheadPlanDays}`.

## Project Structure

```text
specs/F028-ahead-planning/  plan.md research.md data-model.md quickstart.md contracts/api.md
ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/
  config/AheadPlanningProperties.java (new)  funcs/DayRules.java
  service/DailyRoutineService.java  dto/AppConfigView.java  api/AppConfigController.java
ms-personal-routine-manager/src/main/resources/application.yml
ui-personal-routine-manager/src/features/
  app-config/api/appConfig.ts  app-config/hooks/useAppConfig.ts
  daily/hooks/useDailyPlan.ts  daily/pages/DailyRoutinePage.tsx  daily/components/PlanAheadPrompt.tsx (new)
```

**Structure Decision**: existing BE layers and FE feature folders.
