# Tasks: Task category

**Input**: [plan.md](plan.md), [spec.md](spec.md), [data-model.md](data-model.md), [contracts/](contracts/), [research.md](research.md)

**Tests**: Required by the BE/FE CLAUDE.md: a component test per new BE flow, unit tests for new rules (BE `funcs/`, FE pure utils).

Paths: BE = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/`, BE-test = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/`, FE = `ui-personal-routine-manager/src/`.

## Phase 1: Setup

- [x] T001 Create branch `feat/F026-task-category` from `origin/main` in `ms-personal-routine-manager` and `ui-personal-routine-manager`

## Phase 2: Foundational (schema + entity)

- [x] T002 Create `ms-personal-routine-manager/src/main/resources/db/migration/V3__task_category.sql` exactly as in data-model.md: table `task_category` (`name varchar(40) not null`, `includes varchar(300)`, `purpose varchar(300)`, `user_id` FK users), unique index `(user_id, lower(name))`, nullable `category_id` FK `on delete set null` on `routine_task_template` and `daily_task`
- [x] T003 Create entity `TaskCategory` (id UUID `GenerationType.UUID`, `userId` UUID, name, includes, purpose) in BE `model/TaskCategory.java` and `TaskCategoryRepository` (findByUserIdOrderByNameAsc, findByIdAndUserId, existsByUserIdAndNameIgnoreCase, countByUserId, findByUserIdAndNameIgnoreCase) in BE `repository/TaskCategoryRepository.java`
- [x] T004 Add nullable `UUID categoryId` (column `category_id`) to BE `model/RoutineTaskTemplate.java` and `model/DailyTask.java`

## Phase 3: US2 — Manage categories (P1)

Goal: the user lists, adds, edits, deletes categories; new users get 5 defaults. Test: new user sees 5 defaults; add/rename/duplicate/delete behave per contract.

- [x] T005 [US2] Create `TaskCategoryRequest(name, includes, purpose)` and `TaskCategoryView(id, name, includes, purpose)` records in BE `dto/`
- [x] T006 [US2] Create `TaskCategoryService` in BE `service/TaskCategoryService.java`: `DEFAULTS` (5 rows, text verbatim from spec US2 table), `seedDefaults(userId)`, `list`, `create`, `update`, `delete`, `requireOwned(userId, Collection<UUID>)` (400 "Unknown category" if any id is not the owner's; nulls ignored), `findByName(userId, name)`. Rules: name trimmed "required, 1–40", includes/purpose "optional, ≤300" (blank → null), "Max 30 per user" (400), duplicate name ignoring case → 409, unknown or other user's id → 404. Delete: bulk-null `category_id` on `daily_task` and `routine_task_template` via `@Modifying` queries in `DailyTaskRepository` and `RoutineTaskTemplateRepository`, then delete. `@Transactional` on writes
- [x] T007 [US2] Create `TaskCategoryController` at `/api/v1/users/{userId}/task-categories` (GET, POST 201, PUT `/{categoryId}`, DELETE 204) using `CurrentUserGuard`, per contracts/categories-api.md, in BE `api/TaskCategoryController.java`
- [x] T008 [US2] Call `taskCategoryService.seedDefaults(savedUser.getId())` in `UserService.createUserAndDefaultRoutine` in BE `service/UserService.java`
- [x] T009 [US2] Component test `TaskCategoryComponentTest` in BE-test `component/`: defaults on register; create; rename; duplicate 409; 31st 400; name >40 400; other user's id 404; delete leaves a linked daily task with `categoryId` null
- [x] T010 [P] [US2] FE `features/task-category/types/taskCategory.ts` (`TaskCategory`, `TaskCategoryInput`) and `api/taskCategories.ts` (list/create/update/remove via `apiRequest`)
- [x] T011 [US2] FE hook `features/task-category/hooks/useTaskCategories.ts` (load, loading/error state, create/update/remove then reload)
- [x] T012 [US2] FE `features/task-category/components/CategorySection.tsx` + `CategorySection.module.css`: list name/includes/purpose; add form; inline edit; delete with confirm "Tasks in it become uncategorised"; shows server error messages; tokens only
- [x] T013 [US2] Rename to "Personal Setting": title in FE `features/personal-target/pages/PersonalTargetPage.tsx` (mount `CategorySection`), nav label + path `/personal-setting` in FE `components/layout/navEntries.ts`, route in FE `app/App.tsx`, link in FE `features/personal-target/components/GoalProposalCard.tsx`; grep for other `/personal-target` and "Personal Target" user-visible refs (incl. e2e)

## Phase 4: US1 — Give tasks a category (P1)

Goal: tasks carry a category through edit, spawn, reset, undo. Test: routine item with category → spawned day task has it; daily change doesn't touch routine item; clear works.

- [x] T014 [US1] Add `categoryId` to BE `dto/RoutineTaskInput.java`, `dto/RoutineTaskView.java`, `dto/DailyTaskView.java` (views map it); fix the 3 `new RoutineTaskInput(` calls in BE-test `unit/TaskChangeRulesTest.java`
- [x] T015 [US1] BE `service/DailyRoutineService.java` and `service/DefaultRoutineService.java`: task-changes create/update always set `categoryId` from input (null = uncategorised); validate all input ids with `taskCategoryService.requireOwned(owner, ids)` once per request before writing; copy `categoryId` from source in `copyTemplateTasks` (~line 147) and the DefaultRoutineService copy (~line 150); legacy `updateDailyTasks`/default update via entity details: set `categoryId` only when non-null (Buddy path)
- [x] T016 [US1] BE `funcs/ActivityChangeRules.java`: `TaskSnapshot` gains `categoryId`; a change adds `"category"` to the detail; extend its unit test
- [x] T017 [US1] Component test additions in existing daily/default routine component tests (BE-test `component/`): set category via task-changes; another user's category → 400; spawned/reset day copies it; null clears
- [x] T018 [P] [US1] FE types: `categoryId: string | null` in `features/undo/types/undo.ts` (`TaskSnapshot`), `features/daily/types/dailyRoutine.ts`, `features/default-routine/types/routine.ts`, `features/board/types/board.ts`; fix every place that builds these (tsc errors guide it) so undo restores `categoryId`
- [x] T019 [US1] FE `features/board/components/TaskEditModal.tsx`: labelled `<select>` "Category" with "No category" + user's categories (from `useTaskCategories`, passed via board props per `BoardProps` contract)
- [x] T020 [US1] FE: show category name as small muted text on the board task card (`features/board/components/EditingBoard.tsx` or its task card) and radial label (`features/radial-view/components/`)

## Phase 5: US4 — See where my time went (P1)

Goal: Analytics shows hours per category per day and in total. Test: seeded days give expected minutes; not-done tasks excluded; uncategorised bucket.

- [x] T021 [US4] BE `funcs/DayTaskRow.java` + `durationMinutes`, `categoryId`; update `findDayTaskRows` select in BE `repository/DailyTaskRepository.java`; fix `new DayTaskRow(` in BE-test `unit/AnalyticsRulesTest.java` and `unit/DayOutcomeRulesTest.java`
- [x] T022 [US4] BE `funcs/AnalyticsRules.java`: category minutes per finished day and range totals for done tasks (`TaskDoneRules.outcomeDone`), uncategorised = null id named "Uncategorised", totals sorted by minutes desc, zero-minute entries left out; unit tests in BE-test `unit/AnalyticsRulesTest.java`
- [x] T023 [US4] BE `dto/AnalyticsView.java` (+ `categoryTotals`, `Day.categories`) and `service/AnalyticsService.java` (load owner's categories once, map names) per contracts/changed-endpoints.md; extend the analytics component test
- [x] T024 [US4] FE `features/analytics/types` + `components/CategoryTime.tsx` (+ module css): per-day stacked bars + totals list in hours (1 decimal), accessible text totals; mount on the Analytics page; unit test for any pure formatting util

## Phase 6: US3 — Buddy sets categories (P2)

Goal: Buddy picks a category by name. Test: tool call with a known name sets it; unknown name changes nothing.

- [x] T025 [US3] BE `funcs/BuddyContextPrompt.java` + `service/BuddyContextService.java`: `Data.categories` (name + includes), short "Task categories" section telling Buddy to set `category` to the best-fitting name or leave it empty; cut before goals
- [x] T026 [US3] BE `service/aitools/DailyRoutineAiTools.java` and `service/aitools/DefaultRoutineAiTools.java`: optional `category` (name) on add and update inputs; resolve via `findByName` before any write; unknown → "No tasks added/updated. Unknown category '<x>'." ; update null keeps stored
- [x] T027 [US3] Component test of the tool methods (allowed exception): known name sets `categoryId`, unknown name writes nothing

## Phase 7: Polish

- [x] T028 [P] BE docs: matching `.claude/rules/*.md` and `docs/test-flows.md` in `ms-personal-routine-manager/`
- [x] T029 [P] FE docs: new `features/task-category/CLAUDE.md`; update `features/personal-target/CLAUDE.md`, `features/analytics` docs, `components/layout/CLAUDE.md` for the rename
- [x] T030 Verify: `./gradlew test` (BE); `pnpm lint && pnpm test && pnpm build` (FE)

## Phase 8: Category colour + pill picker (change 2026-12-12)

- [x] T031 BE: `color` column in `V3__task_category.sql` per data-model.md; `TaskCategory.color`; `TaskCategoryRequest`/`View` + `color`; `TaskCategoryService`: palette id only via `TaskPaletteProperties.byId` ("Unknown colour" 400), null on create → `TaskColorService.nextColor(count)`, update null keeps; Analytics `CategoryTotal` gains `color` (null for Uncategorised); defaults blue/green/orange/slate/purple; component tests
- [x] T032 FE: `color` on category types; `CategorySection` colour picker (`PaletteSwatches` gains `allowCustom?: boolean`, default true); pills in `TaskEditModal` (radio group, 3-col grid, "No category", palette colours via `resolveTaskColor`); Analytics `CategoryTime` uses category colours (Uncategorised neutral) and the `--color-series-*` tokens are removed; tests + docs

## Phase 9: Code review fixes (review 2026-12-12)

Found by `/code-review high` on FE PR #30. Bugs first get a failing test (constitution).

- [x] T033 FE undo after category delete: deleting a category leaves its id in stored undo/redo snapshots, so undo/redo of any step touching that task gets 400 "Unknown category" and blocks every older step. Fix: pure `withoutCategory(history, id)` in `src/features/undo/utils/undoHistory.ts` (snapshot `categoryId === id` → null, before and after) + `clearCategoryInUndoHistory(id)` in `src/features/undo/hooks/useUndoRedo.ts` over all keys; call it from `remove` in `src/features/task-category/hooks/useTaskCategories.ts` after the DELETE succeeds. Unit test in `undoHistory.test.ts`
- [x] T034 FE category save/delete reported as failed when only the reload GET fails (`useTaskCategories.ts` awaits `refresh()` inside `create`/`update`/`remove`). User retries Save → 409. Fix: write errors throw; a refresh failure falls back to `reload()` (shows the hook's error state). Hook test with `vi.mock('../api/...')`
- [x] T035 FE categories that fail to load disappear silently from the task dialog and board cards (`DailyRoutinePage.tsx:54`, `DefaultRoutineEditor.tsx:83`); breaks "never a silent empty state". Fix: when `status === 'error'` the dialog shows "Couldn't load categories" + Retry (`reload`) in place of the pills; the dialog sends no `categoryId` change in that state
- [x] T036 BE Buddy still names the "Personal Target page": rename to "Personal Setting" in `BuddyTonePrompt.java:14`, `PersonalGoalPrompt.java:20,29`, `BuddyPageLabel.java:26`, `BuddyContextService.java:177`; update any test asserting the old text
- [x] T037 FE e2e: extend `e2e/personal-target.spec.ts` (Personal Setting) with add category → assign it in the task dialog on Today → see the name on the card → delete it → card shows no category
- [x] T038 Verify: BE `./gradlew test`; FE `pnpm lint && pnpm test && pnpm build` and `pnpm test:e2e` for the touched journey (e2e passes; the 2 F025 tests below were fixed)
- Note: `e2e/personal-target.spec.ts:111` and `e2e/settings-persistence.spec.ts:42` fail; not caused by F026: F025 (on `main`) moved "What Buddy noticed" from Personal Target to Analytics; these two tests looked for it on Personal Setting. Fixed in FE `84508f7` to look on Analytics.

## Dependencies

- T001 → T002–T004 → US2 (T005–T013) → US1 (T014–T020; needs `requireOwned` and FE category hook) → US4 (T021–T024) → US3 (T025–T027) → Polish.
- BE and FE streams run in parallel inside each story (different repos); FE codes against the contracts.

## Parallel examples

- US2: T010 (FE types/api) alongside T005–T007 (BE).
- US1: T018 (FE types) alongside T014–T016 (BE).

## Strategy

MVP = US2 + US1 (categories exist and tasks carry them). Then US4 (the reason for the feature), then US3 (Buddy).
