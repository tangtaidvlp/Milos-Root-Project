# Research: Undo and redo routine changes (F018)

## R1. Where the history lives
- **Decision**: A module-level store in the frontend (same pattern as `settings/hooks/useUserSettings.ts`). One history per key `"<userId>:daily:<date>"` or `"<userId>:default:<weekday|weekend>"`. `clearUndoHistory()` runs on sign-out and when the 401 refresh fails.
- **Rationale**: Clarification Q2: memory only, survives page/date/tab switches, gone on reload. The user id in the key keeps one account's steps out of another's even if a clear is missed.
- **Alternatives**: browser storage or the server (rejected in Q2).

## R2. What a step stores
- **Decision**: Only the tasks the step touched: `{ before | null, after | null }` per task, with every field (name, description, start, duration, colour, Overlay, done).
- **Rationale**: FR-005 (revert only touched tasks) and FR-007 (same rules). Small in memory.
- **Alternatives**: a whole-routine snapshot restored by "replace all". It would revert changes made elsewhere and recreate every task. Rejected.

## R3. How steps are captured
- **Decision**: Diff the routine shown before a change against the reload after it. Every change path already reloads. Buddy's send is wrapped the same way (one reply = one step; an empty diff = no step). Labels come from the diff (`Add "X"`, `Delete "X"`, `Move "X"`, `Resize "X"`, `Mark "X" done`, `Edit "X"`, `Move 3 tasks`, `Change 3 tasks`). Bulk actions and Buddy pass their own label.
- **Rationale**: One mechanism for user edits, Push-mode drags, bulk actions and Buddy, with no per-action inverse code. It also catches what Buddy really changed.
- **Alternatives**: per-action command objects. They need an inverse for each of ~10 actions and can't see Buddy's changes. Rejected.

## R4. How an undo is saved
- **Decision**: New endpoints `POST /api/routine-manager/daily-routine/{userId}/{date}/task-changes` and `POST /api/v1/default-routine/users/{userId}/task-changes?type=`. Body: `{create, update, delete}`. One transaction, so a step is all or nothing (FR-006).
- **Rationale**: The existing create, update and delete endpoints are separate transactions, so a multi-task step could half-apply. They also don't check ownership (bug-0002). The new endpoints resolve the routine from the signed-in user and reject foreign ids.
- **Alternatives**: chaining the existing endpoints (not atomic); a generic "replace routine" endpoint (see R2).

## R5. Ids of restored tasks
- **Decision**: Restored tasks are new rows with new ids. The response returns them in request order, and the client remaps the old id to the new id in every step of that routine's history.
- **Rationale**: The entities use generated UUIDs. Hibernate 6.6+ refuses to merge a detached entity whose row is missing, so re-inserting with the old id would need a custom id generator and client-chosen ids. That is more code and opens id-collision cases.
- **Consequence**: a reflection made before a task was removed no longer pairs with the restored copy, the same as after Reset day. Recorded in spec Assumptions.

## R6. Days with no saved plan
- **Decision**: Don't record a change when the routine on screen has no id (an unopened future day). When the first task is added there, show the routine that `ensureDailyRoutine` returns before saving, so the step holds only the new task.
- **Rationale**: Recording "empty → copied template" would let undo leave a saved empty day. The midnight job then skips that day, and the user loses their default routine for it.

## R7. Keyboard shortcuts
- **Decision**: A `keydown` listener on `window`, active only on pages with undo.
  - Undo = (Cmd or Ctrl) + Z. Redo = (Cmd or Ctrl) + Shift + Z, or (Cmd or Ctrl) + Y. Alt combinations are ignored.
  - Ignored when the event is already handled or composing, when focus is in a text-entry field (text-like `input`, `textarea`, `select`, contenteditable), or when an `[aria-modal="true"]` element is open.
  - A handled shortcut calls `preventDefault()`.
- **Rationale**: FR-008. Every dialog in the app (task dialog, confirm, tour, reflection pop-up) already sets `aria-modal`.

## R8. Blocking while saving
- **Decision**: Each routine hook counts the changes in flight, including the Buddy request. Undo/redo are blocked while the count is above 0 or an undo/redo runs. The board already makes its toolbar inert during a drag save.
- **Rationale**: FR-011. Without it, an undo during a save can mix two steps in one diff.

## R9. Validation style (backend)
- **Decision**: `funcs/TaskChangeRules`, a pure rule class unit-tested like `GoalRules`. Rules:
  - name required and ≤ 255 characters; description ≤ 255; start required; duration 1–1440;
  - an update needs an id; an id appears at most once across update and delete;
  - at most 500 changes per request;
  - update and delete ids must be tasks of this routine (404).
  - Colours go through `TaskColorService.requireValid`. The 3-task cap goes through `TaskTimeFunctions.requireOverlapCap` on the final state.
- **Rationale**: Consistent with the codebase; see plan Complexity Tracking.

## R10. Colours on restore
- **Decision**: Store the colour as sent (a null colour from a task made before F005 stays null). Don't advance the routine's colour cursor.
- **Rationale**: Undo must bring back the exact task. Cursor drift only changes which colour the next new task gets.

## R11. Accepted risk
- If the server commits an undo but the response is lost, the client keeps the step. A retry could then fail with 404 or duplicate re-created tasks. After any failure the client reloads, so the user sees the real state. This is rare and not worth more machinery (YAGNI).
