# Research: Same drag rules on the Circle chart (F019)

## R1 Where the shared rules live

- **Decision**: Keep the rules where they are (`board/utils/dragPreview.ts` `previewPositions`, `board/utils/overlapCap.ts` `breaksOverlapCap`). Move the drag *session* logic that sits around them inside `EditingBoard` into one hook, `board/hooks/useTaskDrag.ts`, with its pure parts in `board/utils/dragSession.ts`. Both boards use the hook.
- **Rationale**: Today the rules are already pure, but `EditingBoard` alone holds the code that applies them: preview for the live drag, the "no room" check, the cap check on drop, which tasks to save, the saving lock, error messages and where each task is drawn. Copying that into the Circle would duplicate it (spec FR-009).
- **Alternatives**: Copy the session code into `RadialBoard` (rejected: duplication). Move pointer handling into the hook too (rejected: the Timeline works in pixels and hold-to-drag, the Circle in angles; only minutes are shared).

## R2 What the hook owns

- **Decision**: The hook takes `tasks`, `pushMode` (from the page, else its own state), `onPersistTaskChange`, `onPersistError`. It exposes: `pushMode`, `togglePushMode`, `move(drag)` (live update; sets the "no room" notice), `drop(drag)` (cap check → refuse with message; else one save of the dragged task plus every pushed task; lock while saving; error message on failure), `cancel()`, `positionOf(task)`, `blocked`, `pending`, `notice`, `dismissNotice`.
- The board keeps only its own input: pixels → minutes (Timeline), angle → minutes (Circle), hold-to-drag and click detection.

## R3 Circle drag minutes

- **Decision**: With overnight tasks off (flag), the Circle turns its total turn into minutes *without* wrapping: `original + turned`, clamped to `[0, 1440 − duration]`, exactly like the Timeline. Wrapping round midnight stays only for a task allowed to cross midnight (flag on).
- **Rationale**: Today a backwards drag past 00:00 wraps to the end of the day, which the Timeline never does; with push rules the two would give different results (FR-008).

## R4 Push mode toolbar and state

- **Decision**: `BoardToolbar`'s `boardTools` becomes `showZoom` (default true): only zoom stays Timeline-only; Push mode shows on both charts. Pages (`DailyRoutinePage`, `DefaultRoutineEditor`) hold the Push mode state and pass `pushMode` + new `onTogglePushMode` in `BoardProps`, so switching Timeline ↔ Circle keeps it (FR-010). `CompareBoards` already shares one state.
- **Alternatives**: Module-level store (rejected: would survive leaving the page; spec says it resets).

## R5 Circle display

- **Decision**: `RadialDayChart` stops keeping its own drag result. It gets `positionOf(task)` for every task (live preview, then saving result, then stored) plus `onDragMove(task, minutes)` / `onDrop(task, minutes)` / `onDragCancel()`; a click (< 4 px) still opens the task. While saving, new drags are ignored. The dragged arc gets `data-blocked` when the drop would break the cap, styled like the Timeline's.
- The board's notice (`BoardNotice placement="center"`) renders in `RadialBoard`, outside the toolbar.

## R6 Undo (F018)

- One drop = one `onPersistTaskChange` call with all moved tasks, so it stays one undo step. No change needed.
