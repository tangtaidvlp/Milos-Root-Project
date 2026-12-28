# Implementation Plan: To-do List

**Branch**: `feat/F030-todo-list` | **Date**: 2026-12-28 | **Spec**: [spec.md](spec.md)

## Summary

A per-user to-do list with its own page and a panel beside the Today board. A to-do is scheduled by creating a normal day task that points back to it (`daily_task.todo_id`). Buddy gets tools over the same services.

## Technical Context

**Language/Version**: BE Java 25 / Spring Boot 4.1; FE TypeScript, React 19, Vite 8

**Primary Dependencies**: Existing only

**Storage**: PostgreSQL, Flyway `V5__todo.sql`

**Testing**: BE unit + component (H2 and Testcontainers Postgres); FE Vitest + Playwright

**Target Platform**: Local only; no deployment in this feature

**Project Type**: Web application (BE + FE submodules)

**Performance Goals**: View switch, search and sort under 1 s with 500 open to-dos

**Constraints**: `app.todos.max-open` = 500

**Scale/Scope**: 1 page, 1 panel, 9 endpoints, 2 tables, 1 column, 7 Buddy tools

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: one owner for done sync (`TodoLinkService`); existing done rules reused (R2) |
| II Clean Architecture | Pass: DTO records at the API, rules in `funcs/TodoRules`, logic in services, `todo` feature folder |
| III YAGNI | Pass: no new dependency, no step endpoints, no server-side filters |
| IV Security | New user data: `CurrentUserGuard`, owner-scoped lookups, server-side validation, plain-text render. `todoId` can't be set through the task endpoints. Buddy input is validated like user input and deletion needs confirmation |
| V Performance | Open list ≤ 500, fetched in at most 3 queries (to-dos, steps, blocks); Done is paged; indexed |
| Constraints | `ApiError`, FE/BE shapes together, new Flyway `V5` |

Post-design re-check: Pass.

## Project Structure

```text
ms-personal-routine-manager/src/main/
├── resources/db/migration/V5__todo.sql, application.yml
└── java/.../routinemanager/
    ├── api/TodoController.java
    ├── config/TodoProperties.java
    ├── dto/Todo{Request,StepView,View,ListView,DonePage,DoneRequest,ScheduleRequest,Ref}.java
    ├── funcs/TodoRules.java
    ├── model/Todo.java, TodoStep.java, TodoPriority.java
    ├── repository/TodoRepository.java
    └── service/
        ├── TodoService.java            # CRUD, done, views
        ├── TodoScheduleService.java    # schedule, unschedule
        ├── TodoLinkService.java        # done sync and relinking, used by DailyRoutineService
        └── aitools/TodoAiTools.java

ui-personal-routine-manager/src/features/todo/
├── CLAUDE.md
├── api/todos.ts   types/todo.ts   hooks/useTodos.ts
├── utils/todoRules.ts, todoViews.ts
├── components/TodoQuickAdd, TodoRow, TodoEditDialog, ScheduleDialog, TodoPanel, TodoDeletionCard
└── pages/TodoPage.tsx
```

Touched: BE `DailyTask`, `DailyTaskView`, `RoutineTaskInput`, `DailyRoutineService`, `TaskCategoryService`, Buddy wiring and prompts. FE `EditingBoard`, `TaskEditModal`, `DailyRoutinePage`, `useDailyPlan`, undo snapshot, Buddy reply and changes, nav.

## Complexity Tracking

None.
