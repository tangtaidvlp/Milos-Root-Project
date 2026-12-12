# Tasks: B019 Buddy can't change a task's category

**Input**: [bugfix.md](bugfix.md), [plan.md](plan.md), [research.md](research.md)
**Project root**: `ms-personal-routine-manager/` (paths below are relative to `src/main/java/com/tom/payment/routinemanager/` or `src/test/java/com/tom/payment/routinemanager/` as marked)
**Tests**: Required (constitution: a bug fix starts with a failing test). Mock AI only, no live LLM.

## Phase 1: Setup

- [X] T001 In `ms-personal-routine-manager/`, create branch `fix/B019-fix-ai-task-category` from `main`

## Phase 2: User Story 1 - Buddy changes a task's category (P1)

**Goal**: Buddy can see each task's category and knows its add/update tools set category.
**Independent test**: T002–T004 fail before T005–T008 and pass after.

### Tests first (must fail)

- [X] T002 [P] [US1] In test `component/TaskCategoryComponentTest.java`, add a case after `buddyToolsSetCategoryByNameAndRefuseUnknownNamesWithoutWriting`: add a default-routine task via `defaultTools.addDefaultRoutineTasks` with no category, then `defaultTools.updateDefaultRoutineTasks(uid, routineId, List.of(new DefaultRoutineAiTools.TaskUpdateInput(taskId, null, null, null, null, null, "Work & Study")))` → stored `categoryId` = Work & Study id; then `BuddyReadTools.getDefaultRoutine(uid, "DAILY")` JSON task has `"category":"Work & Study"`, and `BuddyReadTools.getDayPlan` on a day task with a category shows its name too (inject `BuddyReadTools` with `@Autowired`, as `component/BuddyActionsComponentTest.java` does)
- [X] T003 [P] [US1] In test `unit/BuddyToolSchemaTest.java`, add a case: the tool descriptions of `addDefaultRoutineTasks`, `updateDefaultRoutineTasks`, `addDailyTasks`, `updateDailyTasks` (from `ToolCallbacks.from(...)` with null deps, as `noToolInputSchemaHasAUserId` does) each contain "category" (case-insensitive)
- [X] T004 [P] [US1] In test `component/BuddyChatComponentTest.java` near line 191 (`routinePage(weekend)` case): give "Long walk" a category (Buddy tool or task-changes API with `categoryId`) and assert the Default routine prompt contains that category name; same for one Today task via `todayPage(...)`
- [X] T005 [US1] Run `./gradlew test --tests '*TaskCategoryComponentTest' --tests '*BuddyToolSchemaTest' --tests '*BuddyChatComponentTest'`; confirm the new cases fail for the expected reason

### Implementation

- [X] T006 [P] [US1] In `service/aitools/DefaultRoutineAiTools.java` and `service/aitools/DailyRoutineAiTools.java`, add category to the `@Tool` descriptions of the add and update tools, e.g. update: "Can change name, time, duration, color (palette id) or category (exact name of one of the user's categories; empty keeps it)." Add: "Set category to the best-fitting category name, or leave it empty when none fits." No signature change
- [X] T007 [US1] In `service/TaskCategoryService.java`, add `public Map<UUID, String> namesById(UUID userId)` built from `list(userId)` with `Collectors.toMap(TaskCategory::getId, TaskCategory::getName)` (a `HashMap`, so `get(null)` returns null; never `Map.copyOf`/`Map.of`)
- [X] T008 [US1] In `service/BuddyContextService.java`, add `String category` as the last field of the private `TaskLine` record; in `pageText` (Today and DefaultRoutine cases) load `taskCategoryService.namesById(user.getId())` once and pass `names.get(t.getCategoryId())` (null when uncategorised)
- [X] T009 [US1] In `service/aitools/BuddyReadService.java`, same as T008 for its `TaskLine` record and both `dayPlan` and `defaultRoutine`; inject `TaskCategoryService` via the existing `@RequiredArgsConstructor` constructor. Update any test that constructs `BuddyReadService`/`BuddyReadTools` with explicit args if the constructor change breaks it
- [X] T010 [US1] Run T005's command; all pass

## Phase 3: Polish

- [X] T011 In `ms-personal-routine-manager/.claude/rules/routines-and-tasks.md`, F026 "Tasks carry a plain `UUID categoryId`" bullet: add "Buddy sees each task's category name in its page text and read tools; the add/update tool descriptions name category (B019)."
- [X] T012 Run full suite `./gradlew test` and `./gradlew build -x test` in `ms-personal-routine-manager/`; all green
- [X] T013 Update `specs/B019-fix-ai-task-category/bugfix.md` §5–7 with the test names, before/after result and verification ticks; Status → Fixed

## Dependencies

T001 → T002–T004 (parallel) → T005 → T006 ∥ T007 → T008 ∥ T009 → T010 → T011 → T012 → T013

## Parallel

- Tests: T002, T003, T004 (different files)
- Impl: T006 with T007; then T008 with T009

## Strategy

Single story = MVP. One Sonnet agent does T001–T012; Opus reviews `git diff`.
