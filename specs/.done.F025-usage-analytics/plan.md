# Implementation Plan: Usage analytics

**Branch**: `F025-usage-analytics` | **Date**: 2026-12-11 | **Spec**: [spec.md](spec.md)

## Summary

Replace the Analytics placeholder with figures computed from day outcomes, record 6 content-free app events, and give Buddy a 7-day habit summary plus one new noticed kind. Tasks become done by default: `daily_task.completed` turns nullable (null = untouched), a passed task shows ticked, and only an explicit `false` counts as dropped. "What Buddy noticed" moves from Personal target to Analytics.

## Technical Context

**Language/Version**: Java 25 (BE), TypeScript 5 / React 19 (FE)

**Primary Dependencies**: Spring Boot 4.1, Spring Data JPA, Flyway; Vite 8, React Router 7

**Storage**: PostgreSQL. New table `app_event`; `daily_task.completed` becomes nullable (V2)

**Testing**: JUnit 5 + Testcontainers (`./gradlew test`); Vitest (`npm test`), `npm run build`, `npm run lint`

**Target Platform**: BE on EC2 (Docker), FE on GitHub Pages

**Project Type**: Web app (BE submodule + FE submodule)

**Performance Goals**: Analytics responds well under 2 s (SC-002); event POST never blocks a user action

**Constraints**: No AI call for the page; context stays within `app.buddy.context.max-chars`

**Scale/Scope**: Single-digit users; ≤60 days of outcomes per page load; ~tens of events/user/day

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass. Rules in pure `funcs/` classes, one job each |
| II Clean Architecture | Pass. controller → service → repository; DTO records; FE `features/analytics`, `features/app-events`, HTTP via `apiRequest` |
| III Simplicity | Pass. Reuses `DayOutcomeRules`, `CurrentUserGuard`, `UserTimeService`, `BuddyNoticedSection`, retention job. One new table; no new dependency |
| IV Security | Events carry a kind only (no text); owner from `CurrentUserGuard`; kind validated server-side (400). Only the 7-day digest reaches the AI provider |
| V Performance | One analytics request over the existing indexed day-task query (≤60 days) + one indexed `app_event` query. Event POST is fire-and-forget; `APP_OPENED` throttled to 1/30 min server-side |
| Constraints | V2 migration, no backfill; FE/BE shapes change together; tests offline |

Re-check after design: still passes, no Complexity Tracking needed.

## Design

### Done by default (FR-004a)
- `daily_task.completed` → nullable. `null` = untouched, `true` = done, `false` = user marked not done.
- New pure rule `funcs/TaskDoneRules`: `outcomeDone(Boolean c)` = `c != FALSE` (finished days); `shownDone(Boolean c, date, endTime, today, now)` = `c ?? (date < today || endTime <= now)` (today's views for Buddy).
- BE writers: copy-from-routine and new tasks store `null` unless input says otherwise.
- FE `shownDone` util; board and radial show it. Toggle sends: shown → passed ? `false` : `null`; not shown → `true`. Saves of other fields keep the stored value (`null` stays `null`).

### App events (FR-006–009, 012)
- Table `app_event` (see [data-model.md](data-model.md)); local date and time stamped from the user's zone at write.
- `POST /api/v1/users/{userId}/events` (see [contracts/events-api.md](contracts/events-api.md)). All 6 kinds come from the FE, fire-and-forget, after the action succeeds. FE knows a user action from a Buddy one (a Buddy edit through AI tools is not counted as "routine edited").
- `APP_OPENED`: sent on AppShell mount and when the tab becomes visible; server drops it if one exists in the last 30 min.
- `BUDDY_UNDONE`: sent by `useUndoRedo` when an undo step's label is the shared `BUDDY_CHANGES_LABEL` constant (today a string literal in two hooks).
- Retention: `ActivityRetentionJob` also deletes `app_event` older than `retention-days` (90).

### Analytics page (FR-001–005, 004b)
- `GET /api/v1/users/{userId}/analytics?days=7|30` (see [contracts/analytics-api.md](contracts/analytics-api.md)).
- `AnalyticsService` loads `dayOutcomes(today−2N … today−1)` and distinct `APP_OPENED` dates; pure `funcs/AnalyticsRules` computes the view.
- FE `features/analytics`: page, stat cards, day bars, routine lists, weekday card, low-use note, empty state; mounts `BuddyNoticedSection` when `showBuddyNoticed`. Removed from `PersonalTargetPage`; `'Soon'` badge removed from `navEntries.ts`.
- Mockup: https://claude.ai/artifact/PbqpduJyRMuPLaEUAddLEW

### Buddy (FR-010–011)
- `BuddyContextPrompt.Data` gains `Habits` (pure `funcs/HabitSummaryRules` from the last 7 days of events). `cutOne` order becomes: reflection notes → days → habits → noticed → goals.
- Habit text tells Buddy: when `lowUse` is true, speak about app use, not real life.
- `NoticedKind.BUDDY_UNDONE`; `NoticedPatternRules.detect` takes the 7-day undo count; threshold `app.noticed.buddy-undone: 3`.

## Project Structure

### Documentation

```text
specs/F025-usage-analytics/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md
└── contracts/ analytics-api.md, events-api.md, changed-endpoints.md
```

### Source Code

```text
ms-personal-routine-manager/src/main/
├── resources/db/migration/V2__usage_analytics.sql          # new
└── java/com/tom/payment/routinemanager/
    ├── api/      AnalyticsController, AppEventController     # new
    ├── dto/      AnalyticsView, AppEventRequest              # new; DailyTaskView (completed nullable)
    ├── model/    AppEvent, AppEventKind                      # new; DailyTask (Boolean), NoticedKind (+BUDDY_UNDONE)
    ├── repository/ AppEventRepository                        # new
    ├── funcs/    AnalyticsRules, HabitSummaryRules, TaskDoneRules  # new
    │             DayOutcomeRules, DayTaskRow, ActivityChangeRules, NoticedPatternRules, BuddyContextPrompt  # changed
    └── service/  AnalyticsService, AppEventService           # new
                  DailyRoutineService, aitools/DailyRoutineAiTools, aitools/BuddyReadService,
                  BuddyContextService, noticed/NoticedItemService, cronjobs/ActivityRetentionJob  # changed

ui-personal-routine-manager/src/
├── features/analytics/{api,types,components,pages}/          # page rewritten
├── features/app-events/api/appEvents.ts                      # new
├── features/daily/{types/dailyRoutine.ts, hooks/useDailyPlan.ts, utils/taskDone.ts}
├── features/undo/hooks/useUndoRedo.ts                        # BUDDY_UNDONE
├── features/personal-target/pages/PersonalTargetPage.tsx     # noticed section removed; GOAL_EDITED
├── components/layout/{AppShell.tsx, navEntries.ts}
└── call sites: BuddyChat.tsx, useReflectionMode.ts, GoalProposalCard.tsx, useDefaultRoutines.ts
```

**Structure Decision**: Existing BE layers and FE feature folders; no new module.

## Known limits (low impact, not fixed)

- A ticked future task undone via undo stays ticked: the task-changes API reads `completed: null` as "unchanged".
- A task that passes while the page stays open shows ticked on the next render or refresh, not on the minute.
- Dev data: existing `completed = false` rows count as dropped (no backfill).
- Deleting routine or reflection tasks sends no `ROUTINE_EDITED` / `REFLECTION_WRITTEN` event (create/update only).
- A user with no events yet is `lowUse` in Buddy's context, so right after deploy Buddy hedges for everyone until they've used the app on 4 of 7 days.
- Analytics day bars have tooltips only (no screen-reader text per bar); the totals are in the stat cards.
