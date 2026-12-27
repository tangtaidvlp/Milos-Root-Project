# Tasks: To-do List

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/todos-api.md](contracts/todos-api.md)

**Tests**: Required by the constitution. No deployment; everything runs locally.

Paths: `BE` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager`, `BT` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager`, `FE` = `ui-personal-routine-manager`, `FT` = `FE/src/features/todo`.

## Phase 1: Setup

- [x] T001 Create branch `feat/F030-todo-list` in the worktree and both submodules

## Phase 2: Foundational

- [x] T002 [P] Migration `ms-personal-routine-manager/src/main/resources/db/migration/V5__todo.sql` exactly as in data-model.md (`todo`, `todo_step`, `daily_task.todo_id` unique, FK on delete set null)
- [x] T003 [P] Entities `BE/model/Todo.java`, `TodoStep.java` (embeddable), `TodoPriority.java`; `todoId` on `BE/model/DailyTask.java`, ignored when read from JSON
- [x] T004 [P] `BE/repository/TodoRepository.java` (all lookups by owner; steps fetched without N+1); `findByTodoIdIn` with its day in `BE/repository/DailyTaskRepository.java`
- [x] T005 [P] `BE/config/TodoProperties.java` and `app.todos.max-open: 500` in `application.yml`
- [x] T006 `BE/funcs/TodoRules.java`: title ≤ 255 required, notes ≤ 1000, duration 1–1440, ≤ 50 steps of ≤ 255, messages from the contract; `BT/unit/TodoRulesTest.java`

## Phase 3: US1 Keep a to-do list (P1), MVP

**Independent test**: create by title, tick, edit, delete; survives reload.

- [x] T007 [US1] DTOs `BE/dto/Todo*.java` per contract
- [x] T008 [US1] `BE/service/TodoLinkService.java`: set done with the open-to-do cap (user-row lock on reopen)
- [x] T009 [US1] `BE/service/TodoService.java`: list, done page, get, create (cap 500 under lock), replace, done, delete
- [x] T010 [US1] `BE/api/TodoController.java` CRUD and done routes, `CurrentUserGuard` on each; `TaskCategoryService.delete` clears `todo.category_id`
- [x] T011 [US1] `BT/component/TodoComponentTest.java`: happy paths, 400, 403, 404 (other owner), 409 cap on create and reopen, category delete
- [x] T012 [P] [US1] `FT/types/todo.ts`, `FT/api/todos.ts`, `FT/utils/todoRules.ts` + tests
- [x] T013 [US1] `FT/hooks/useTodos.ts`, `FT/components/TodoQuickAdd.tsx`, `TodoRow.tsx`, `FT/pages/TodoPage.tsx`; "To-do" in `FE/src/components/layout/navEntries.ts` after Today; route `/todos` in `FE/src/app/App.tsx`

## Phase 4: US2 Put a to-do on the timeline (P1)

**Independent test**: schedule, tick the block, to-do is done; remove a block, to-do is unscheduled.

- [x] T014 [US2] `BE/service/TodoScheduleService.java` and schedule routes, rules in data-model.md
- [x] T015 [US2] `BE/service/DailyRoutineService.java`: linked block null → false, done sync on update and task-changes, relink on create (R8), flush deletes before inserts; `todoId` in `DailyTaskView` and `RoutineTaskInput`
- [x] T016 [US2] `BT/component/TodoScheduleComponentTest.java`: schedule, move, past day, unplanned day, full slot, sync both ways, delete/reset/undo/redo, stale relink, other owner's `todoId`, `todoId` ignored on add and update, never auto-done in day outcomes
- [x] T017 [US2] `FE/src/features/undo` snapshot carries `todoId` (create only) + tests
- [x] T018 [US2] `EditingBoard` drop target with ghost and time, link mark; `BoardProps.dropDraft`; `TaskEditModal` "Open to-do" link
- [x] T019 [US2] `FT/components/TodoPanel.tsx`, `ScheduleDialog.tsx`; `DailyRoutinePage` shows the panel (not in reflection or on unplanned days); plan-changing actions run through `useDailyPlan`'s `change`

## Phase 5: US3 Details and finding (P2)

**Independent test**: views, search and sort over mixed due dates.

- [x] T020 [P] [US3] `FT/utils/todoViews.ts` (FR-007 views, search, category filter, sort) + tests
- [x] T021 [US3] `FT/components/TodoEditDialog.tsx` (all optional fields, steps with reorder buttons); views, search, filter and sort in `TodoPage.tsx`; paged Done

## Phase 6: US4 Buddy (P2)

**Independent test**: every tool through `BuddyTurn`; deletion only proposes.

- [x] T022 [US4] `BE/service/aitools/TodoAiTools.java` per contract; `BuddyChange.Scope.TODO`; proposal on `BuddyTurn`; `todoDeletion` in `BuddyMessageResponse`; wire in `GeminiBuddyAiService`; prompts in `BuddyBaseRules`, `BuddyRolePrompt`
- [x] T023 [US4] `BT/component/BuddyTodoComponentTest.java`: every tool, invalid input changes nothing, other owner's id, deletion proposes only, no user in context
- [x] T024 [US4] FE: parse `TODO` and `todoDeletion`; `FT/components/TodoDeletionCard.tsx` through a `BuddyChat` render prop; to-do views reload on `TODO` and `DAY`

## Phase 7: Polish

- [x] T025 `FE/e2e/todo.spec.ts`: add, tick, schedule by drag, tick the block, undo
- [x] T026 [P] Docs: `FT/CLAUDE.md`, touched FE `CLAUDE.md` files, BE `.claude/rules/todos.md` and touched rules, `docs/test-flows.md`
- [x] T027 Verify locally: BE H2 and Postgres suites; FE lint, test, build, e2e
- [x] T028 Review `git diff` against spec, plan and constitution; fix critical, high and medium findings

## Dependencies

T002–T006 → US1 → US2 → US4. US3 needs US1 only. FE work starts from the contract in parallel with BE.

## Parallel

BE US1+US2 alongside FE US1+US3; then BE US4 alongside FE US2; then FE US4.

## Strategy

US1 is the MVP; US2 completes the main request.
