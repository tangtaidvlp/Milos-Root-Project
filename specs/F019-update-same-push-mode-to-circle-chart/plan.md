# Implementation Plan: Same drag rules (Push mode) on the Circle chart

**Branch**: `feat/F019-update-same-push-mode-to-circle-chart` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

## Summary

The Circle gets the Timeline's drag rules: Push mode with live preview and the 24:00 stop, Overlay swap/stop, and the 3-task limit. The rules are already pure functions (`previewPositions`, `breaksOverlapCap`). The drag *session* code around them moves out of `EditingBoard` into one shared hook, `useTaskDrag`, which both boards use. Frontend only. Details: [research.md](research.md), [contracts/board-drag.md](contracts/board-drag.md).

## Technical Context

**Language/Version**: TypeScript strict, React 19 · **Dependencies**: Vite 8; no new library · **Storage**: none (no server change) · **Testing**: Vitest (unit), Playwright (e2e) · **Platform**: browser SPA, 320px+ · **Constraints**: identical results on both charts (FR-008); WCAG 2.2 AA · **Scale**: a day of up to ~30 tasks.

## Constitution Check

| Principle | Status | How |
|---|---|---|
| I. Contract-first | ✅ | No API change. Internal contract in `contracts/board-drag.md`. |
| II. Testing | ✅ | Unit tests for the new pure `dragSession` (+ existing `dragPreview`, `overlapCap`). E2E on the Circle: Push mode, no-room message, swap, 3-task limit. Existing Timeline e2e must stay green (refactor safety). |
| III. Data | n/a | No schema or data change. |
| IV. Security | ✅ | No new input to the server; saves go through the existing handler (ownership unchanged). |
| V. AI | n/a | — |
| VI. Frontend | ✅ | Shared code in the `board` building block; `radial-view` imports it (allowed: radial-view already imports board). Messages reuse `BoardNotice` (`role=alert/status`). Push mode button is the same accessible toggle. Drag has a non-drag way (task dialog). |
| VII. Pipeline | n/a | Deferred. |
| IX. Simplicity | ✅ | Removes logic from `EditingBoard`; one hook, no new layer or library. |

Post-design re-check: unchanged.

## Project Structure

```text
ui-personal-routine-manager/src/features/
├── board/utils/dragSession.ts (+ .test.ts)   # NEW pure: toTimedTasks, breaksCap, ranOutOfRoom, dropUpdates
├── board/hooks/useTaskDrag.ts                # NEW shared drag session (state + save)
├── board/components/EditingBoard.tsx         # uses useTaskDrag; keeps pixels + hold-to-drag
├── board/components/BoardToolbar.tsx         # boardTools → showZoom; Push mode on both charts
├── board/types/board.ts                      # + onTogglePushMode
├── radial-view/components/RadialBoard.tsx    # uses useTaskDrag; renders BoardNotice (center)
├── radial-view/components/RadialDayChart.tsx # positionOf + drag callbacks; no own drag result; no-wrap minutes (R3)
├── daily/pages/DailyRoutinePage.tsx          # owns Push mode state, passes to Board
└── default-routine/components/DefaultRoutineEditor.tsx  # same
ui-personal-routine-manager/e2e/radial-view.spec.ts      # + Circle drag rules journey
```

## Design notes

1. **Hook** (`useTaskDrag`): the board calls `move(drag)` on each pointer move with minutes, `drop(drag)` on release, `cancel()` on cancel. The hook computes the preview with `previewPositions(timed, drag, pushMode)`, sets the "no room" notice, refuses a cap-breaking drop with the cap message, otherwise saves `dropUpdates(...)` in one `onPersistTaskChange` call, showing the dropped positions and locking (`pending`) until it settles. On failure it shows the 4xx message or the generic one (and calls `onPersistError` if given).
2. **Timeline**: behaviour unchanged; `EditingBoard` keeps its pointer code and renders `positionOf(task)` and `blocked`. This is a refactor: existing e2e (`today-board`) must pass unchanged.
3. **Circle**: `RadialDayChart` turns the pointer angle into minutes (no wrap with overnight off, R3) and calls the callbacks; it draws every task at `positionOf(task)`; ignores new drags while `pending`; short click opens the task. `RadialBoard` wires the hook and renders the centred `BoardNotice`.
4. **Push mode**: pages own it (`pushMode` + `onTogglePushMode`); boards fall back to their own state when not given. Toolbar shows Push mode on both charts; zoom only on the Timeline (`showZoom`).

## Complexity Tracking

None.
