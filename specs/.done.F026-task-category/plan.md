# Implementation Plan: Task category

**Branch**: `F026-task-category` | **Date**: 2026-12-12 | **Spec**: [spec.md](spec.md)

## Summary

Users own task categories (name, includes, purpose), seeded with 5 defaults at sign-up and managed on the Personal Target page, renamed "Personal Setting". Routine items and daily tasks link to a category by id; deleting a category nulls the link in the database. The user picks a category in the task editor; Buddy picks one by name using the includes text from its context. Analytics adds hours per category per finished day and in total, counting done tasks only.

## Technical Context

**Language/Version**: Java 25 (BE), TypeScript 5 / React 19 (FE)

**Primary Dependencies**: Spring Boot 4.1, Spring Data JPA, Flyway, Spring AI tools; Vite 8, React Router 7

**Storage**: PostgreSQL. New table `task_category`; nullable `category_id` on `routine_task_template` and `daily_task` (V3)

**Testing**: JUnit 5 + Testcontainers (`./gradlew test`); Vitest (`pnpm test`), `pnpm build`, `pnpm lint`

**Target Platform**: BE on EC2 (Docker), FE on GitHub Pages

**Project Type**: Web app (BE submodule + FE submodule)

**Performance Goals**: Analytics stays well under 2 s (F025 SC-002); one extra small query

**Constraints**: No AI call for categories or Analytics; Buddy context stays within `app.buddy.context.max-chars`

**Scale/Scope**: Single-digit users; ≤30 categories per user; ≤60 days of tasks per Analytics load

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass. Time-per-category is a pure function in `funcs/AnalyticsRules` |
| II Clean Architecture | Pass. `TaskCategoryController → TaskCategoryService → TaskCategoryRepository`; DTO records; FE `features/task-category`, HTTP via `apiRequest` |
| III Simplicity | Pass. Link is a plain `UUID categoryId` column (same style as `routineItemId`); service nulls links on delete (DB FK is the backstop); Analytics reuses `findDayTaskRows`. No new dependency |
| IV Security | Owner from `CurrentUserGuard`; every `categoryId` on a task checked against the owner's categories (400); Buddy names resolved only within the owner's categories; text fields length-checked and rendered as plain text |
| V Performance | Category list bounded (30) and loaded once per request that needs it; Analytics adds one indexed query; no N+1 |
| Constraints | V3 migration, no backfill; FE/BE shapes change together; tests offline |

Re-check after design: still passes, no Complexity Tracking needed.

## Design

### Categories (FR-008–011, 013)
- Table `task_category` (see [data-model.md](data-model.md)); unique `(user_id, lower(name))`.
- API `/api/v1/users/{userId}/task-categories` GET/POST/PUT/DELETE (see [contracts/categories-api.md](contracts/categories-api.md)).
- `TaskCategoryService`: list (by name), create/update (trim; name 1–40, includes/purpose ≤300; duplicate → 409; 31st → 400), delete (two bulk updates null task links first; the DB FK `on delete set null` is the Postgres backstop, since H2 tests build the schema from entities); duplicate check in the service (the unique index is a Postgres-only backstop), `requireOwned(userId, Set<UUID>)` for task writes, `findByName(userId, name)` for Buddy.
- Colour: `color` palette id (`TaskPaletteProperties.byId`, no hex); null on create → `TaskColorService.nextColor(count)`; unknown → 400. Column in V3.
- Defaults: constant list in `TaskCategoryService.DEFAULTS`, seeded by `UserService.createUserAndDefaultRoutine`.

### Task link (FR-001–007)
- `RoutineTaskTemplate`, `DailyTask`: `UUID categoryId`. Views and `RoutineTaskInput` gain `categoryId` (see [contracts/changed-endpoints.md](contracts/changed-endpoints.md)).
- REST task changes: `categoryId` **always replaces** (null = uncategorised), unlike colour. The FE always sends the full task, and undo must be able to restore null.
- Copy points take the source's `categoryId`: `DailyRoutineService.copyTemplateTasks` (spawn + reset) and `DefaultRoutineService` copy (line ~157).
- `ActivityChangeRules.TaskSnapshot` gains `categoryId`; a change adds `"category"` to the detail.

### Buddy (FR-005, US3)
- `BuddyContextPrompt.Data` gains `categories` (name + includes); one short section, cut before goals.
- Tool inputs (`DailyRoutineAiTools`, `DefaultRoutineAiTools`, add + update) gain optional `category` (a name). Resolved case-insensitively within the owner's categories; unknown → "No tasks added/updated. Unknown category …" (same as colour). On update, null keeps the stored category.

### Analytics (FR-014, US4)
- `DayTaskRow` gains `durationMinutes`, `categoryId`; `findDayTaskRows` selects them.
- `AnalyticsService` loads the owner's categories once; `AnalyticsRules` sums minutes of done tasks (`TaskDoneRules.outcomeDone`) per category per day and in total. Uncategorised = `categoryId` null.
- `AnalyticsView` gains `categoryTotals`, and each `Day` gains `categories` (see [contracts/changed-endpoints.md](contracts/changed-endpoints.md)).
- FE: new `CategoryTime` card on the Analytics page: per-day stacked bars + totals list (hours, 1 decimal), coloured by each category's palette colour; Uncategorised neutral.

### Personal Setting (FR-008, 012)
- `PersonalTargetPage` title and nav label → "Personal Setting"; route `/personal-target` → `/personal-setting` (App.tsx, navEntries, GoalProposalCard link). Folder name kept.
- New `CategorySection` on that page: list, add, inline edit, delete with confirm ("Tasks in it become uncategorised").

### Task editor and views (FR-004)
- `TaskEditModal`: category pills (radio group, 3-col grid, palette bg/accent via `resolveTaskColor`) with "No category"; above Overlay.
- `CategorySection`: colour swatches per category (`PaletteSwatches` with `allowCustom={false}`).
- Board task card and radial task label show the category name (small muted text).
- `TaskSnapshot` (undo) and routine/day/board types gain `categoryId: string | null`.

## Project Structure

### Documentation

```text
specs/F026-task-category/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md
└── contracts/ categories-api.md, changed-endpoints.md
```

### Source Code

```text
ms-personal-routine-manager/src/main/
├── resources/db/migration/V3__task_category.sql             # new
└── java/com/tom/payment/routinemanager/
    ├── api/        TaskCategoryController                     # new
    ├── dto/        TaskCategoryRequest, TaskCategoryView      # new; RoutineTaskInput, RoutineTaskView, DailyTaskView, AnalyticsView  # changed
    ├── model/      TaskCategory                               # new; RoutineTaskTemplate, DailyTask  # changed
    ├── repository/ TaskCategoryRepository                     # new; DailyTaskRepository  # changed
    ├── funcs/      DayTaskRow, AnalyticsRules, ActivityChangeRules, BuddyContextPrompt  # changed
    └── service/    TaskCategoryService                        # new
                    UserService, DailyRoutineService, DefaultRoutineService, AnalyticsService, BuddyContextService,
                    aitools/DailyRoutineAiTools, aitools/DefaultRoutineAiTools  # changed

ui-personal-routine-manager/src/
├── features/task-category/{api,types,hooks,components}/       # new: api, useTaskCategories, CategorySection
├── features/personal-target/{pages/PersonalTargetPage.tsx, components/GoalProposalCard.tsx}
├── features/analytics/{types, components/CategoryTime.tsx, pages}
├── features/board/{components/TaskEditModal.tsx, EditingBoard.tsx, types/board.ts}
├── features/radial-view/components/                           # label
├── features/{daily,default-routine,undo}/types/               # categoryId
└── app/App.tsx, components/layout/navEntries.ts
```

**Structure Decision**: Existing BE layers and FE feature folders; one new feature folder each side.

## Known limits (low impact, not fixed)

- Reflection tasks (F007) carry no category; Analytics uses planned tasks only.
- Overlapping tasks count in full, so a day's category total can exceed 24 h.
- Two categories may share a colour (8 palette colours); the totals list names each one.
- Review nits (2026-12-12), not fixed:
  - `CategorySection` keeps an old delete error on screen until a later delete succeeds.
  - Old `#/personal-target` bookmark lands on Today (no redirect to `/personal-setting`).
  - `TaskEditModal` prop doc says an empty `categories` list hides the field; it shows "No category" only.
