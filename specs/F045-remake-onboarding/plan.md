# Implementation Plan: Remake onboarding with one daily routine

**Branch**: `feat/F045-remake-onboarding` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Technical Context

BE: Spring Boot 4.1, Java 25, JUnit. FE: React 19, CSS Modules, Vitest, Playwright. No new dependency, endpoint, table or migration, so no research, data model or contracts files.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: the walkthrough feature, tab state and weekend rule are deleted, not hidden behind flags |
| II Clean Architecture | Pass: the template choice stays in `DefaultRoutineService`; the steps stay in `features/onboarding` |
| III YAGNI | Pass: step state is one `useState`; no generic tour |
| IV Security | Pass: no new input; ownership checks unchanged |
| V Performance | Pass: one routine request instead of two, one template lookup |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | The "Daily routine" type is the existing `DAILY` value | No migration, and current users keep their tasks |
| R2 | `resolveTemplateFor(user)` always returns `DAILY`; `RoutineTemplateRules` is deleted | The one place that decides (FR-001) |
| R3 | `WEEKEND`, its rows, `type=WEEKEND` and `copy-weekday-to-weekend` stay in the API, unused by the UI | FR-003, and an open old frontend keeps working during a deploy |
| R4 | Buddy's `getDefaultRoutine` has no type; texts say "daily routine" | FR-004 |
| R5 | `features/walkthrough` is deleted; `features/onboarding` gets `SetupSteps` (panel or bar) and `setupSteps.ts` (texts) | FR-008 |
| R6 | Panel from 1200 px, bar below; the phone's Schedule/Buddy switch up to 760 px | Three panels need 1200 px |
| R7 | Dimming = one overlay under the bright parts; dimmed parts get `inert` | FR-006 without a focus trap |
| R8 | "Add your first task" is a board prop (`firstTaskCard`), used by both setup boards | Replaces the "tap an empty time" hint on the timeline; the Circle keeps the hint |
| R9 | `BuddyChat` takes `greeting: string[]` and an optional `suggestion` | Two bubbles and the example, as drawn |
| R10 | `BuddyChange.routineType` keeps `WEEKEND` in its type | Shape of the API reply; the page ignores it |

## Files

BE: `service/{DefaultRoutineService,DailyRoutineService,UserService}`, `service/aitools/{BuddyReadTools,DefaultRoutineAiTools}`, `service/cronjobs/DailyTaskSpawningJob`, `funcs/RoutineTemplateRules` (deleted), their tests, `docs/test-flows.md`, `.claude/rules/routines-and-tasks.md`.

FE: `features/{onboarding,default-routine,buddy-chat,board,undo,walkthrough}`, `components/layout/{AppShell,Sidebar,MorePage,shellContext}`, `components/MenuButton`, `utils/routineTypeForDate` and `types/routineType` (deleted), `styles/{tokens.css,contrast.test.ts}`, e2e, the matching `CLAUDE.md` files.
