---
description: "Tasks for F018 Undo and redo routine changes"
---

# Tasks: Undo and redo routine changes

**Input**: `specs/F018-undo-action/` (spec.md, plan.md, research.md, data-model.md, contracts/, quickstart.md)

**Tests**: Required (constitution II; the user asked for proper testing). Write each test task before the code it covers and see it fail.

**Paths**: `BE` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/`, `BT` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/`, `FE` = `ui-personal-routine-manager/src/`, `E2E` = `ui-personal-routine-manager/e2e/`.

## Phase 1: Setup

No new dependencies, config or schema. Nothing to do.

---

## Phase 2: Foundational (blocks every story)

**Purpose**: the atomic "apply task changes" endpoints, and the frontend undo building block (history, hook, shortcuts, buttons, messages).

### Backend: contract `contracts/task-changes-api.md`

- [X] T001 [P] Create records in `BE/dto/`:
  - `RoutineTaskInput(UUID id, String name, String description, @JsonFormat(pattern = "HH:mm") LocalTime startTime, Integer durationMinutes, String color, Boolean overlay, Boolean completed)`.
  - `TaskChangesRequest(List<RoutineTaskInput> create, List<RoutineTaskInput> update, List<UUID> delete)`, whose compact constructor turns null lists into `List.of()`.
  - `TaskChangesResult(List<UUID> createdIds)`.
  - Javadoc per data-model.md: "`id` required on update, ignored on create; null `overlay` = false on create / keep on update; `completed` daily only (null = false on create / keep on update)".
- [X] T002 [P] Write `BT/unit/TaskChangeRulesTest.java` (plain JUnit 5) for `TaskChangeRules.requireValid(request, routineTaskIds)`. Cases:
  - null lists count as empty (valid);
  - "at most 500 items in total": 500 ok, 501 → 400;
  - "`name` required, ≤ 255": null → 400, 255 ok, 256 → 400;
  - "`description` ≤ 255": 256 → 400, null ok;
  - "`startTime` required";
  - duration null/0/1441 → 400 and 1/1440 ok;
  - update without id → 400;
  - null element in `delete` → 400;
  - "an id at most once across `update` + `delete`": in update+delete or twice in update → 400;
  - update/delete id not in `routineTaskIds` → 404 "Task not found";
  - a 400 problem wins over a 404 one.

  Assert `ResponseStatusException` status + reason.
- [X] T003 Implement `BE/funcs/TaskChangeRules.java` (final class, private ctor, pure) so T002 passes:
  - Constants `MAX_CHANGES = 500`, `MAX_TEXT_LENGTH = 255`.
  - All 400 checks over every item first, then the 404 ids check.
  - Durations via `TaskTimeFunctions.requireValidDuration` after a null check.
  - Short messages: "Too many changes in one request.", "Task name is required.", "Task name is too long.", "Task description is too long.", "startTime is required.", "Every updated task needs an id.", "Every deleted task needs an id.", "A task can only be changed once per request.", "Task not found".
- [X] T004 Add `public List<UUID> applyTaskChanges(User user, LocalDate date, TaskChangesRequest request)` (`@Transactional`) to `BE/service/DailyRoutineService.java`:
  - Find the routine with `dailyRoutineRepository.findByUserAndDate(user, date)`, else 404 "Daily routine not found".
  - Map its tasks by id, then run `TaskChangeRules.requireValid(request, ids)`.
  - Run `taskColorService.requireValid` on every non-null colour in create+update.
  - **Delete**: remove each listed task from `routine.getTasks()` and `dailyTaskRepository.deleteAll(...)`, as `deleteDailyTasks` does.
  - **Update**: set name, description, startTime and durationMinutes. Set color, overlay and completed only when non-null. Remember the tasks whose start or duration changed.
  - **Create**: new `DailyTask` with name, description, startTime, duration, `completed = Boolean.TRUE.equals(...)`, the colour as sent (may be null; no `TaskColorService.assign`, cursor untouched), and the overlay as sent (`@PrePersist` defaults null to false). Link it to the routine.
  - `TaskTimeFunctions.requireOverlapCap(routine.getTasks(), created + time-changed, DailyTask::getStartTime, DailyTask::getDurationMinutes)`.
  - `dailyTaskRepository.saveAll(created)` and return their ids in request order.
- [X] T005 [P] Add `public List<UUID> applyTaskChanges(User user, DefaultRoutine.RoutineTypeEnum type, TaskChangesRequest request)` (`@Transactional`) to `BE/service/DefaultRoutineService.java`. Same steps as T004 with `RoutineTaskTemplate`, `findByUserAndRoutineType` (else 404 "Default routine not found") and `routineTaskTemplateRepository`. `completed` is ignored.
- [X] T006 Add the endpoints, each returning `200 TaskChangesResult`:
  - `POST /daily-routine/{userId}/{date}/task-changes` in `BE/api/DailyRoutineController.java` (`@DateTimeFormat(iso = DATE) LocalDate date`, `@RequestBody TaskChangesRequest`, `userGuard.requireUser(userId)`).
  - `POST /users/{userId}/task-changes` in `BE/api/DefaultRoutineController.java` (`@RequestParam(name = "type", defaultValue = "DAILY") DefaultRoutine.RoutineTypeEnum type`).
  - One-line Javadoc each pointing to `specs/F018-undo-action/contracts/task-changes-api.md`.
- [X] T007 Write `BT/component/TaskChangesComponentTest.java` (extends `BaseComponentTest`, real sign-in via `newUser()`/`as(...)`; every refusal uses `andExpect(error(HttpStatus.X))`). Seed tasks with the existing task endpoints.
  - (a) **Daily success**: one request with create (done, colour, `overlay: true`, description) + update (moves task A) + delete (task B) → 200 with 1 created id. GET shows B gone, A moved, and the new task with exactly those fields.
  - (b) **All or nothing**: a delete of B plus a create that makes a 4th task in one minute → 409 "A time slot can hold at most 3 tasks.". B still exists and nothing was created.
  - (c) **Ownership**: another user's `{userId}` → 403. An update id from another user's routine → 404 "Task not found", with nothing changed. A date with no saved plan (e.g. today + 5) → 404.
  - (d) **400s**: duration 0, colour "not-a-colour", same id in update and delete.
  - (e) **Default WEEKEND success**: create/update/delete applied exactly; a sent `completed` is ignored; a create with null colour stays null and `nextColor` is unchanged.
  - (f) **Default**: a foreign task id → 404.

  Run `./gradlew test --tests '*TaskChangesComponentTest' --tests '*TaskChangeRulesTest'`.

### Frontend: contract `contracts/undo-ui.md`

- [X] T008 [P] Create `FE/features/undo/types/undo.ts` with `TaskSnapshot`, `TaskChange`, `UndoStep`, `RoutineHistory`, `TaskInput` (= snapshot without `id`) and `TaskChanges`, exactly as data-model.md.
- [X] T009 [P] Write `FE/features/undo/utils/undoHistory.test.ts` (Vitest, Node):
  - `undoKey`;
  - `toSnapshot`: no id → null; '' or undefined description → null; undefined colour → null; overlay defaults to false; `completed` only when boolean;
  - `diffTasks`: none / added / removed / each field changed; null equals undefined; deterministic order (removed and changed in `before` order, then added in `after` order);
  - `describeChanges`: every label in contracts/undo-ui.md (`Add`, `Delete`, `Move`, `Resize`, `Mark "X" done` / `not done`, `Edit`, `Move N tasks`, `Change N tasks`);
  - `withStep`: pushes, keeps the newest 10, clears redo;
  - `undoRequest` / `redoRequest`: added/removed/changed mapping, no `id` in create inputs;
  - `afterUndo` / `afterRedo`: move the step and remap old→new ids in request order across every step of both stacks;
  - `failureMessage`: ApiError 409 → `Couldn't undo: <message>`; status 0, 500 and non-ApiError → `Couldn't undo. Try again.`; redo variant.
- [X] T010 Implement `FE/features/undo/utils/undoHistory.ts` (pure, typed) so T009 passes. Exports: `MAX_UNDO_STEPS = 10`, `EMPTY_HISTORY`, `undoKey`, `toSnapshot`, `diffTasks`, `describeChanges`, `withStep`, `undoRequest`, `redoRequest`, `afterUndo`, `afterRedo`, `failureMessage(direction: 'undo' | 'redo', error: unknown)`. No React. `BoardTask` comes from `features/board/types/board.ts` and `ApiError` from `lib/api.ts`.
- [X] T011 [P] Write `FE/features/undo/utils/undoShortcut.test.ts` (`// @vitest-environment jsdom`):
  - `undoShortcutFor`: Meta+z and Ctrl+z → undo; Meta+Shift+Z/z, Ctrl+Shift+z, Meta+y and Ctrl+y → redo; any Alt combination, no modifier, Shift+y and other keys → null.
  - `isTextEntry`: input text/email/time/number → true; checkbox/radio/button/submit/range/color → false; textarea, select, contenteditable → true; button, div and null → false.
- [X] T012 Implement `FE/features/undo/utils/undoShortcut.ts` (`undoShortcutFor`, `isTextEntry`) so T011 passes.
- [X] T013 Write `FE/features/undo/hooks/useUndoRedo.test.ts` (`// @vitest-environment jsdom`, `renderHook`/`act` from `@testing-library/react`; `apply`/`reload` are `vi.fn()`):
  - `recordUndoStep` ignores a null key, a `before` without id and an empty diff, and records with the derived label or the given one;
  - undo success → `apply` gets `undoRequest(step)`, the step moves to redo, notice `Undone: <label>`, `reload` called;
  - undo failure (ApiError 409) → error `Couldn't undo: …`, history unchanged, `reload` called;
  - `blocked: true` → `apply` not called;
  - redo success with created-id remap;
  - two keys stay separate;
  - `clearUndoHistory()` empties everything.

  Clear the store in `afterEach`.
- [X] T014 Implement `FE/features/undo/hooks/useUndoRedo.ts` so T013 passes. It is a module store, like `features/settings/hooks/useUserSettings.ts`:
  - **Store**: `Map<string, RoutineHistory>` plus listeners. Exports: `recordUndoStep(key, before, after, label?)` (contracts/undo-ui.md rules) and `clearUndoHistory()`.
  - **Hook**: `useUndoRedo(key, { apply, reload, blocked })` reads the history with `useSyncExternalStore` and returns `UndoRedoControls`: `canUndo`, `canRedo`, `undoLabel`, `redoLabel`, `busy`, `blocked`, `undo`, `redo`, `notice`, `error`, `dismissNotice`, `dismissError`.
  - **Run**:
    - guard with a ref against double presses; return when `blocked`, busy, no key or no step;
    - `apply` the request. On failure: set the error, `await reload()`, keep the history.
    - On success: commit `afterUndo`/`afterRedo` on the latest history, set the notice, `await reload()`.
- [X] T015 [P] Implement `FE/features/undo/hooks/useUndoShortcuts.ts`: `useUndoShortcuts(controls, enabled)`.
  - Keep `controls` in a ref and add one `window` `keydown` listener while `enabled`.
  - Skip when `defaultPrevented`, `isComposing`, a text-entry target, or `document.querySelector('[aria-modal="true"]')`.
  - Otherwise `preventDefault()` and call `undo`/`redo`.
- [X] T016 [P] Add `UndoIcon` and `RedoIcon` (stroke icons on the 24×24 grid, curved arrows) to `FE/components/icons/Icons.tsx` and export them from `FE/components/icons/index.ts`.
- [X] T017 Create `FE/features/undo/components/UndoRedoButtons.tsx` (+ `UndoRedoButtons.module.css`, tokens only: `.group { display: inline-flex; gap: var(--space-1); }`):
  - a `role="group"` `aria-label="Undo and redo"` with two `ui-icon-btn` buttons;
  - `aria-label` "Undo"/"Redo" and `title` `Undo: <label>` (or "Undo");
  - disabled when nothing to do, `busy` or `blocked`; icons at size 16.
- [X] T018 [P] Create `FE/features/undo/components/UndoNotices.tsx`: two `BoardNotice` (from `features/board/components/BoardNotice.tsx`), `tone="info"` for `notice` and `tone="error"` for `error`, with their dismiss handlers.
- [X] T019 [P] Add `applyDailyTaskChanges(userId, date, changes): Promise<string[]>` to `FE/features/daily/api/dailyRoutineTasks.ts` (`POST /api/routine-manager/daily-routine/${userId}/${date}/task-changes`, returns `createdIds`).
- [X] T020 [P] Add `applyDefaultTaskChanges(userId, type: RoutineType, changes): Promise<string[]>` to `FE/features/default-routine/api/defaultRoutineTasks.ts` (`POST /api/v1/default-routine/users/${userId}/task-changes?type=${type}`).
- [X] T021 Call `clearUndoHistory()` in `FE/features/auth/hooks/useAuthSession.ts`: in `signOut`'s `finally` and in the 401-refresh failure branch (session gone).

**Checkpoint**: `./gradlew test` and `pnpm lint && pnpm test` pass; no page uses undo yet.

---

## Phase 3: User Story 1 — Undo and redo my own task edits (P1) 🎯 MVP

**Goal**: dialog saves, drags (Timeline, Circle, Push mode), deletes and done checks can be undone and redone on Today, the Default routine page and onboarding.

**Independent test**: on Today, move a task, press Cmd+Z and it is back; reload and it is still back; Redo works before the reload.

- [X] T022 [US1] Write `E2E/undo.spec.ts` test "undo and redo my own edits" (viewport 1600×900, `registerAndOnboard`):
  - Today: add "Undo walk" 09:00 30m, edit its time to 10:00 in the dialog, then `page.keyboard.press('ControlOrMeta+z')`. It is back at 09:00 (check the dialog's time input or the visible time), and `Undone: Move "Undo walk"` shows.
  - Click Redo → 10:00. Click Undo → 09:00.
  - Delete it from the dialog, click Undo → it is back.
  - Fill the Buddy input, press `ControlOrMeta+z` → the board is unchanged.
  - Reload → the Undo button is disabled.
  - Default routine: add a task, click Undo → gone, click Redo → back.

  Query by role/label/text only.
- [X] T023 [US1] Update `FE/features/daily/hooks/useDailyPlan.ts`:
  - **State**: a `shownRef` + `show(next)` that set the ref and state together; `savingCount` state; `historyKey = userId ? undoKey(userId, 'daily', date) : null`.
  - **`refresh(record?: { label?: string })`**: with `record`, and when `shownRef.current?.date === next.date`, call `recordUndoStep(historyKey, shownRef.current, next, record.label)`, then `show(next)`. The failure path also uses `show`.
  - **`change(action, { label, notify = true })`**: count up; `await action()`; `await refresh({ label })`; `if (notify) await onChanged?.()`; count down in `finally`; return the action's result.
  - Route through `change`:
    - `submitTask`: when there is no routine id, `show(await ensureDailyRoutine(...))` before saving (research R6);
    - `persistTasks`;
    - `deleteTask`: keep its catch-and-log;
    - `toggleComplete` with `notify: false`.
  - Return `history = useUndoRedo(historyKey, { apply: (c) => applyDailyTaskChanges(userId as string, date, c), reload: () => refresh(), blocked: savingCount > 0 })`.
  - Keep `afterChange` for `cleanUp`/`resetDay` until T031.
- [X] T024 [US1] Update `FE/features/daily/pages/DailyRoutinePage.tsx`:
  - `toolbarStart={inReflection ? null : <UndoRedoButtons controls={plan.history} />}`. This uses a new board slot: `BoardProps.toolbarStart`, rendered by `BoardToolbar` as `start` after the clock and passed through by `EditingBoard` and `RadialBoard`. "More" keeps its place, so its panel stays inside narrow boards (review fix).
  - Render `<UndoNotices controls={plan.history} />` once in the page root.
  - `useUndoShortcuts(plan.history, !inReflection)`.
  - The `TaskEditModal` `onSaved` for the plan target becomes a no-op (`submitTask` already reloaded); Reality still uses `reflection.refresh`.
  - Compare mode is unchanged (no undo).
- [X] T025 [US1] Update `FE/features/default-routine/hooks/useDefaultRoutines.ts`:
  - **State**: a per-tab `shownRef` mirror set wherever `routines` is set; `savingCount`.
  - **`refreshRoutine(tab, { keepError, record })`**: with `record`, call `recordUndoStep(userId ? undoKey(userId, 'default', tab) : null, shownRef.current[tab], routine, record.label)`.
  - **`change(tab, action, { label })`**: same contract as T023, without `notify`.
  - Route through `change`: `submitTask` (uses `shownRef.current[tab]?.id`), `persistTaskChange`, and `handleDeleteTask` (keeps `handleSaveError`).
  - Return `history = useUndoRedo(userId ? undoKey(userId, 'default', scheduleMode) : null, { apply: (c) => applyDefaultTaskChanges(userId as string, routineTypeForTab(scheduleMode), c), reload: () => refreshRoutine(scheduleMode), blocked: savingCount > 0 })`.
- [X] T026 [US1] Update `FE/features/default-routine/components/DefaultRoutineEditor.tsx`: Board `toolbarStart={<UndoRedoButtons controls={routines.history} />}`; render `<UndoNotices controls={routines.history} />`; `useUndoShortcuts(routines.history, true)`; `TaskEditModal` `onSaved` becomes a no-op. This covers the Default routine page and onboarding.
- [X] T027 [US1] Run `pnpm lint && pnpm test && pnpm build` and `pnpm test:e2e e2e/undo.spec.ts` (backend: `SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false ./gradlew bootRun`; `pnpm dev`). Fix failures.

**Checkpoint**: US1 works on Today, the Default routine page and onboarding.

---

## Phase 4: User Story 2 — Undo Buddy's changes (P2)

**Goal**: one Buddy reply that changes the routine on screen is one undo step; a reply that changes nothing adds no step.

**Independent test**: (real AI) ask Buddy to add two tasks, undo once → both gone; redo → both back.

- [X] T028 [US2] In `FE/features/daily/hooks/useDailyPlan.ts` add `sendToBuddy(message) = change(() => submitDailyRoutineChat(userId as string, shownRef.current as DailyRoutine, date, message), { label: "Buddy's changes", notify: false })`. In `FE/features/daily/pages/DailyRoutinePage.tsx` the plan `BuddyChat` uses `onSend={plan.sendToBuddy}`, and its `onAfterSend` drops `plan.refresh()` and keeps the mobile view logic.
- [X] T029 [US2] In `FE/features/default-routine/hooks/useDefaultRoutines.ts` add `sendToBuddy(tab, send) = change(tab, send, { label: "Buddy's changes" })`. In `FE/features/default-routine/pages/DefaultRoutinePage.tsx` and `FE/features/onboarding/pages/OnboardingPage.jsx`:
  - `onSend={(message) => sendToBuddy(tab, () => submitDefaultRoutineChat|submitOnboardingChat(...))}`;
  - `onAfterSend` drops `refreshRoutine(tab)`;
  - take `sendToBuddy` from the `renderAside` argument.
- [X] T030 [US2] Add a case to `FE/features/undo/hooks/useUndoRedo.test.ts`: a recorded step with label "Buddy's changes" covering 2 adds + 1 move undoes in one request (2 deletes + 1 update).

**Checkpoint**: Buddy's changes are one step each; lint/test pass.

---

## Phase 5: User Story 3 — Undo a bulk action (P3)

**Goal**: Clean up, Reset day and Copy Weekday to Weekend are one step each.

**Independent test**: Clean up a day with 2 tasks (1 done), then undo → both back, the same one done.

- [X] T031 [US3] In `FE/features/daily/hooks/useDailyPlan.ts`:
  - `cleanUp` → `change(() => deleteDailyTasks(ids), { label: 'Clean up' })`;
  - `resetDay` keeps its try/catch/flags and calls `change(() => resetDailyRoutine(userId as string, date), { label: 'Reset day' })`;
  - remove the now-unused `afterChange` from the hook and its return value, and check that no caller uses it.
- [X] T032 [US3] In `FE/features/default-routine/hooks/useDefaultRoutines.ts` add `copyWeekdayToWeekend = () => change('weekend', () => requestCopyWeekdayToWeekend(userId as string), { label: 'Copy Weekday to Weekend' })` (import alias). `FE/features/default-routine/components/DefaultRoutineEditor.tsx` `handleConfirmCopy` calls it, keeping the `isCopying` flag and `handleSaveError`.
- [X] T033 [US3] Add test "undo Clean up" to `E2E/undo.spec.ts`: add 2 tasks on Today, mark one done, Clean up → board empty; Undo → both back and the same one done; `Undone: Clean up` shows.

**Checkpoint**: every story works; lint/test/e2e pass.

---

## Phase 6: Polish & cross-cutting

- [X] T034 [P] Backend docs. In `ms-personal-routine-manager/CLAUDE.md`, add a "Task changes (F018)" bullet under Key service behaviors (both endpoints, all or nothing, ownership, stored exactly as sent, colour cursor untouched) and mention the endpoints in the API table. In `ms-personal-routine-manager/docs/test-flows.md`, add `TaskChangesComponentTest` and `TaskChangeRulesTest`.
- [X] T035 [P] Frontend docs. In `ui-personal-routine-manager/CLAUDE.md`:
  - add an "undo (F018)" bullet to Feature behavior: `features/undo/` building block; recorded reload via `change()`; keys per user + routine; cleared on sign-out; off in reflection; notices outside the toolbar;
  - add `features/undo/` under Shared components;
  - add `undo` to the E2E journeys list.
- [X] T036 Full gates:
  - backend: `./gradlew test`, plus `./gradlew test -PtestDb=postgres` when Docker is running;
  - frontend: `pnpm lint && pnpm test && pnpm build`, and `pnpm test:e2e` for `undo`, `today-board` and `radial-view`.

  All green.
- [X] T037 Opus review of the full diff against spec, plan, contracts and constitution (clean code, clean architecture, maintainability). Fix critical/high/medium findings and re-run T036.
- [X] T038 Commit in `ms-personal-routine-manager`, `ui-personal-routine-manager` and the root repo (specs + submodule pointers) on `feat/F018-undo-action`, using Conventional Commits. Don't merge or push. The user tests first (quickstart.md manual scenarios).

---

## Dependencies & execution order

- Phase 2 blocks everything. Within it, the backend T001→T003→(T004, T005)→T006→T007 and the frontend T008→(T009→T010, T011→T012)→(T013→T014)→T015–T021 can run in parallel with each other.
- US1 (T022–T027) needs Phase 2. US2 (T028–T030) and US3 (T031–T033) need US1's `change()` helper in the two routine hooks. Each story is still testable alone.
- Polish runs after the stories. T037 runs before T038.

## Parallel examples

```text
Phase 2: T001 + T008 + T016 + T019 + T020 (different files)
         then T002 (BE rules test) ∥ T009 (FE history test) ∥ T011 (shortcut test)
US2 ∥ US3 after US1: T028/T029 (Buddy) and T031/T032 (bulk) touch the same hook files, so run them sequentially per file
```

## Implementation strategy

MVP = Phase 2 + US1 (own edits). Then US2 (Buddy), then US3 (bulk). Each checkpoint runs lint/tests. One reviewer pass (T037) covers the whole feature before the commit.
