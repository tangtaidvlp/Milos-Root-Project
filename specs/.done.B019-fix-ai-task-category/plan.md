# Implementation Plan: B019 Buddy can't change a task's category

**Branch**: `fix/B019-fix-ai-task-category` (BE only) | **Date**: 2026-12-12 | **Spec**: [bugfix.md](bugfix.md)

## Summary

Buddy's tool path already saves categories; the model just isn't told it can, and can't see current categories. Fix: name category in the add/update tool descriptions, and show each task's category name in what Buddy reads.

## Technical Context

- **Stack**: Java 25, Spring Boot 4.1, Spring AI (Gemini); JUnit 5, H2 / Postgres tests
- **Project**: `ms-personal-routine-manager` only. No API, FE, schema or migration change.
- **Performance**: +1 bounded query (user's categories, max 30) per page-text build and per read-tool call; no N+1.
- **Security**: Output only: category names are the user's own, already in the prompt's `categories` data. Input path unchanged (`findByName` scoped by owner, unknown name refused).

## Constitution Check

| Gate | Result |
|---|---|
| I. Clean code: root cause fixed in shared place | Pass: one helper in `TaskCategoryService`, used by both task-line builders |
| II. Layers | Pass: services only |
| III. YAGNI | Pass: no new tool, no new param |
| IV/V. Security / performance notice | Stated above |
| Bug fix starts with failing test; offline tests | Pass: component + unit tests, mock AI |
| Behaviour in `.claude/rules` updated | `routines-and-tasks.md` F026 bullet |

Post-design re-check: unchanged, pass.

## Changes

| # | File | Change |
|---|---|---|
| 1 | `service/aitools/DefaultRoutineAiTools.java` | Add/update `@Tool` descriptions mention category (exact name of a user category, empty = keep / none) |
| 2 | `service/aitools/DailyRoutineAiTools.java` | Same for `addDailyTasks` / `updateDailyTasks` |
| 3 | `service/TaskCategoryService.java` | `Map<UUID, String> namesById(UUID userId)` from `list(userId)` |
| 4 | `service/BuddyContextService.java` | `TaskLine` + `String category`; Today and Default routine page text fill it from #3 |
| 5 | `service/aitools/BuddyReadService.java` | Same for `dayPlan` / `defaultRoutine` |
| 6 | `.claude/rules/routines-and-tasks.md` | F026 bullet: Buddy sees task category names; tool descriptions name category |

`category` is null when uncategorised (Jackson writes null; fine for the model).

## Tests (write first, see them fail)

| Test | Kind | Asserts |
|---|---|---|
| `component/TaskCategoryComponentTest` new case | Component | `updateDefaultRoutineTasks` with category name → stored `categoryId`; `getDefaultRoutine` output has `"category":"<name>"` (fails before #5) |
| `unit/BuddyToolSchemaTest` new case | Unit | Descriptions of the 4 add/update tools contain "category" (fails before #1–2) |
| Page-text assertion where `Page in view: Default` is already tested | Component | Task line has the category name (fails before #4) |

No new test class → `docs/test-flows.md` unchanged.

## Verification

```bash
cd ms-personal-routine-manager
./gradlew test --tests '*TaskCategoryComponentTest' --tests '*BuddyToolSchemaTest'
./gradlew test
./gradlew build -x test
```

## Out of scope

- Category list cut by prompt budget (bugfix.md H4): revisit only if the bug persists.
- Duplicate `TaskLine` records in two services: existing, low impact, not refactored.
