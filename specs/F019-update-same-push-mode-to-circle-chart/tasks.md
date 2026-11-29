# Tasks: Same drag rules (Push mode) on the Circle chart (F019)

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [contracts/board-drag.md](contracts/board-drag.md)
All paths are under `ui-personal-routine-manager/`. Tests: unit (Vitest) and e2e (Playwright), as the draft asks.

## Phase 1: Setup

- [X] T001 Confirm branch `feat/F019-update-same-push-mode-to-circle-chart` in the root repo and the `ui-personal-routine-manager` submodule; `pnpm lint && pnpm test` green before changes

## Phase 2: Foundational (shared drag session — blocks all stories)

- [X] T002 [P] Write failing unit tests in `src/features/board/utils/dragSession.test.ts` for `toTimedTasks`, `breaksCap` (only changed tasks count; 4th at one moment → true), `ranOutOfRoom` (Push move down / grow with no gap left → true; up/free → false), `dropUpdates` (dragged + pushed tasks only, save shape `{id,name,description,color,startTime 'HH:mm',durationMinutes,completed}`)
- [X] T003 Implement `src/features/board/utils/dragSession.ts` (moved from `EditingBoard`: `capIsBroken`, the no-room checks, the `tasksToUpdate` mapping) so T002 passes
- [X] T004 Implement `src/features/board/hooks/useTaskDrag.ts` per `contracts/board-drag.md` (pushMode from props else own state; `move`, `drop`, `cancel`, `positionOf` incl. the Normal-mode Overlay-off "follows the pointer" rule, `blocked`, `pending`, `notice`; messages unchanged)
- [X] T005 Refactor `src/features/board/components/EditingBoard.tsx` to use `useTaskDrag` (keep pixels, hold-to-drag, resize; remove the moved logic); add `onTogglePushMode?` to `BoardProps` in `src/features/board/types/board.ts` and use it when given
- [X] T006 Rename `boardTools` → `showZoom` in `src/features/board/components/BoardToolbar.tsx` (Push mode always shown); update callers
- [X] T007 Checkpoint: `pnpm lint && pnpm test` and `pnpm test:e2e e2e/today-board.spec.ts` pass unchanged (refactor safety)

## Phase 3: User Story 1 — Push mode on the Circle (P1)

**Independent test**: Circle, Push mode on, drag 09:00 → 09:30 pushes 10:00 live; drop saves both; no-room message near 24:00.

- [X] T008 [US1] `src/features/radial-view/components/RadialDayChart.tsx`: replace `onMoveTask`/own `dropped` state with `positionOf`, `onDragMove`, `onDrop`, `onDragCancel`, `dragDisabled`, `blockedId`; draw every task at `positionOf(task)`; minutes from total turn without wrapping when the task may not cross midnight (research R3); click < 4 px still opens the task
- [X] T009 [US1] `src/features/radial-view/components/RadialBoard.tsx`: wire `useTaskDrag` (tasks, `pushMode`, `onTogglePushMode`, `onPersistTaskChange`, `onPersistError`); toolbar with `showZoom={false}`, real `pushMode`/toggle; render `<BoardNotice placement="center" tone="error">` outside the toolbar
- [X] T010 [US1] Pages own Push mode so it survives Timeline ↔ Circle: `src/features/daily/pages/DailyRoutinePage.tsx` and `src/features/default-routine/components/DefaultRoutineEditor.tsx` hold `useState(false)` and pass `pushMode` + `onTogglePushMode`; check `src/features/reflection/components/CompareBoards.jsx` still drives the plan board (Reality keeps `pushMode={false}`)
- [X] T011 [US1] E2E in `e2e/radial-view.spec.ts`: Circle + Push mode push (times saved), no-room message, Push mode kept after switching to Timeline and back

## Phase 4: User Story 2 — Normal-mode rules on the Circle (P2)

**Independent test**: Push mode off, Overlay-off tasks swap on the Circle; a 4th task at one moment is refused.

- [X] T012 [US2] Style `data-blocked` on the dragged Circle arc in `src/features/radial-view/components/RadialDayChart.module.css` (tokens only, same meaning as the Timeline's)
- [X] T013 [US2] E2E in `e2e/radial-view.spec.ts`: Overlay-off swap on the Circle; 4th task refused with "A time slot can hold at most 3 tasks."

## Phase 5: User Story 3 — One rule set (P3)

- [X] T014 [US3] Verify no drag-rule logic remains in `RadialBoard`/`RadialDayChart` or `EditingBoard` beyond input handling (grep for `previewPositions`/`breaksOverlapCap`: only `dragSession`/`useTaskDrag`)

## Phase 6: Polish

- [X] T015 [P] Update `ui-personal-routine-manager/CLAUDE.md` (radial view: Push mode and drag rules shared via `useTaskDrag`; `showZoom`; Board API `onTogglePushMode`)
- [X] T016 Full gates: `pnpm lint`, `pnpm test`, `pnpm build`, full `pnpm test:e2e`
- [X] T017 Code review (Opus) and fixes until approved (commit only when the owner asks)

## Dependencies

Phase 2 blocks everything. US1 (T008–T011) before US2 (T012–T013, same files). T014–T017 last.
MVP = Phases 1–3.
