# Implementation Plan: Undo and redo routine changes

**Branch**: `feat/F018-undo-action` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F018-undo-action/spec.md`

## Summary

Users undo/redo up to 10 changes per routine (each day's plan, Weekday, Weekend), including bulk actions and Buddy's changes, with Cmd/Ctrl+Z, Cmd/Ctrl+Shift+Z, Cmd/Ctrl+Y or toolbar buttons.

Approach (details in [research.md](research.md)):
- **Capture** (frontend): every change path already ends with a reload of the routine. A step is the diff between the tasks shown before the change and the reloaded tasks, keeping only the touched tasks (before/after). Buddy's reply is wrapped the same way.
- **History** (frontend): a module-level store in memory, keyed by user + routine, cleared on sign-out and session loss.
- **Apply** (backend): one new endpoint per routine type applies a step's creates, updates and deletes in one transaction, with the same rules as normal edits (duration, colour, 3-task cap) plus ownership. Restored tasks get new ids; the client remaps them in the history.

## Technical Context

**Language/Version**: Java 25 (backend); TypeScript strict + React 19 (frontend)

**Primary Dependencies**: Spring Boot 4.1 (Web MVC, Data JPA, Security); React Router 7, Vite 8. No new libraries.

**Storage**: PostgreSQL; no schema change. The undo history is client memory only.

**Testing**: JUnit 5 component and unit tests (H2; `-PtestDb=postgres`); Vitest unit tests; one Playwright journey.

**Target Platform**: Browser SPA (320px phone to desktop) + Spring Boot API

**Project Type**: Web application (two subprojects)

**Performance Goals**: An undo shows the earlier state within 1 s (SC-001): one request plus one reload.

**Constraints**: All or nothing per step (FR-006); history never leaves the tab (FR-012); WCAG 2.2 AA.

**Scale/Scope**: At most 10 steps × routines touched in one session; a step holds only the tasks it touched.

## Constitution Check

*Gate before Phase 0; re-checked after Phase 1 design.*

| Principle | Status | How |
|---|---|---|
| I. Contract-first | ✅ | [contracts/task-changes-api.md](contracts/task-changes-api.md) is written first. Request/response are records (no entities). Errors use `ApiError`. The change is additive and backward compatible. Backend and UI ship in this feature. |
| II. Testing | ✅ | Component test `TaskChangesComponentTest` (success, all-or-nothing, 400/403/404/409 with `error(...)`). Unit test `TaskChangeRulesTest`. Vitest for every pure unit (diff, labels, ops, id remap, shortcuts) and the undo hook. Playwright journey `e2e/undo.spec.ts`. |
| III. Data | ✅ | No schema change and no `db/` script. The new writes are `@Transactional`. Reads stay read-only. |
| IV. Security | ⚠️ see table | The routine is looked up by (user from `CurrentUserGuard`, date/type). Every update/delete id must belong to that routine (404). History is keyed by user id and cleared on sign-out/session loss. Nothing goes in browser storage. Input is validated server-side by a pure rule class, not Bean Validation (Complexity Tracking). |
| V. AI | ✅ | No AI change. Buddy's changes become undoable, which strengthens "prior state kept". |
| VI. Frontend | ✅ | New building-block feature `features/undo/` (no page). HTTP goes through the feature `api/` modules. The only effect is the window `keydown` listener. Buttons have names, 32px targets and token colours; notices use `role=status`/`alert`. |
| VII. Pipeline | n/a | Deferred (local phase). |
| VIII. Observability | ✅ | No task names or personal content in logs. |
| IX. Simplicity | ✅ | No new library or layer. One endpoint per routine type. The store follows the existing settings-store pattern. |

Post-design re-check: unchanged; the only deviation is the one in Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/F018-undo-action/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md
├── contracts/task-changes-api.md   # new endpoints
├── contracts/undo-ui.md            # buttons, shortcuts, messages, module API
└── tasks.md                        # /speckit-tasks
```

### Source Code

```text
ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/
├── dto/TaskChangesRequest.java, RoutineTaskInput.java, TaskChangesResult.java   # NEW records
├── funcs/TaskChangeRules.java            # NEW pure validation (400/404 rules)
├── service/DailyRoutineService.java      # + applyTaskChanges(user, date, changes)
├── service/DefaultRoutineService.java    # + applyTaskChanges(user, type, changes)
└── api/DailyRoutineController.java, DefaultRoutineController.java   # + POST …/task-changes
ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/
├── unit/TaskChangeRulesTest.java         # NEW
└── component/TaskChangesComponentTest.java   # NEW

ui-personal-routine-manager/src/
├── features/undo/                        # NEW building block (no page)
│   ├── types/undo.ts
│   ├── utils/undoHistory.ts (+ .test.ts)  # diff, labels, push/cap, ops, id remap, keys
│   ├── utils/undoShortcut.ts (+ .test.ts) # key combo → undo/redo; text-entry targets
│   ├── hooks/useUndoRedo.ts (+ .test.ts)  # module store + hook (like settings/useUserSettings)
│   ├── hooks/useUndoShortcuts.ts
│   └── components/UndoRedoButtons.tsx, UndoNotices.tsx
├── components/icons/Icons.tsx, index.ts  # + UndoIcon, RedoIcon
├── features/board/types/board.ts, components/BoardToolbar.tsx, EditingBoard.tsx,
│   radial-view/components/RadialBoard.tsx   # + toolbarStart slot (no undo import)
├── features/daily/api/dailyRoutineTasks.ts, hooks/useDailyPlan.ts, pages/DailyRoutinePage.tsx
├── features/default-routine/api/defaultRoutineTasks.ts, hooks/useDefaultRoutines.ts,
│   components/DefaultRoutineEditor.tsx, pages/DefaultRoutinePage.tsx
├── features/onboarding/pages/OnboardingPage.jsx   # Buddy send wrapper only (no conversion: small change)
└── features/auth/hooks/useAuthSession.ts          # clear history on sign-out / session loss
ui-personal-routine-manager/e2e/undo.spec.ts       # NEW journey
```

**Structure Decision**: Two existing subprojects. Undo is a building-block feature (`features/undo/`). Pages compose it, the board does not import it, and `features/undo` never imports `daily` or `default-routine`, so there is no import cycle. Routine-specific parts (API call, reload, Buddy send) stay in each routine hook.

## Design notes

1. **Routine hooks** (`useDailyPlan`, `useDefaultRoutines`) get one `change(action, { label?, notify? })` helper:
   - It counts saves in flight.
   - It runs the action, then a *recorded* reload: `recordUndoStep(key, shownTasks, reloadedTasks, label)`.
   - Every mutation goes through it: dialog save, drag, delete, done check, Clean up, Reset day, Copy Weekday to Weekend, and Buddy send (`sendToBuddy`).
   - The dialog's `onSaved` no longer reloads the plan or the routine (the Reality dialog still reloads the reflection), because `submitTask` already did.
   - A ref holds the routine on screen (the "before").
   - Initial loads and the reload after an undo/redo are not recorded.
2. **Not recorded**:
   - when the routine shown has no id (a day with no saved plan, research R6);
   - when the reload is for another date or tab than the one shown;
   - when the diff is empty.

   `submitTask` shows the routine returned by `ensureDailyRoutine` before it saves. So the first task added to a new day records only that task.
3. **Undo/redo** (`useUndoRedo`):
   - It builds the request from the step (undo: inverse; redo: forward), calls `apply`, remaps the created ids, moves the step to the other stack, reloads, and shows "Undone: …"/"Redone: …".
   - On failure the step stays, it shows "Couldn't undo: <4xx message>" (or a generic text) and reloads.
   - It is blocked while any change of that hook is saving or an undo is running.
4. **Pages**: Today and `DefaultRoutineEditor` pass `<UndoRedoButtons>` as the board's new `toolbarStart` (Timeline and Circle). That puts them at the left end of the toolbar, after the clock, so "More" keeps its place and its panel stays inside narrow boards. They render `<UndoNotices>` outside the toolbar, because the toolbar's container query traps fixed elements. They call `useUndoShortcuts`. Today disables all three while reflection mode is on.
5. **Backend** `applyTaskChanges`:
   - Find the routine by (user, date|type), else 404.
   - Run `TaskChangeRules.requireValid(request, routineTaskIds)` (400/404).
   - Validate non-null colours.
   - Delete, then update, then create.
   - Run `requireOverlapCap` on the final task list for created and time-changed tasks (409).
   - Save and return the created ids in request order. No colour assignment and no cursor change: tasks are stored exactly as sent.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| IV "validated with Bean Validation": the new endpoints validate in `funcs/TaskChangeRules` instead | Bean Validation is not on the classpath; every endpoint today validates in pure rule classes (`GoalRules`, `TaskTimeFunctions`) | Adding `spring-boot-starter-validation` for one endpoint creates a second validation style; the rule class is unit-tested and returns the same `ApiError` 400s |
