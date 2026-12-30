# Tasks: Timeline and tasks

**Input**: [plan.md](plan.md), [spec.md](spec.md). Paths are inside `ui-personal-routine-manager/src/features/board/` unless they say otherwise.

- [x] T001 [US1] Move the card out of `components/EditingBoard.tsx` into `components/TaskBlock.tsx` + `.module.css`, no visual change; tests green; commit
- [x] T002 [US1] Hour height 72/64px, grid, hour labels, hidden scroll bar, time indicator (FR-001); commit
- [x] T003 [US1] Card states: coming, now, done; tick colour util + test (FR-001, FR-003, R3); commit
- [x] T004 [US2] One-row, two-row and small layouts; phone texts; commit
- [x] T005 [US2] Remove the card's ✕, category, to-do mark and left bar, with `onRequestDeleteTask` (FR-002, R5); drag, saving, drop ghost and Push looks per the tokens; commit
- [x] T006 [US3] `hooks/useTimelinePinch.ts` + pure `utils/pinchZoom.ts` + test (FR-004); commit
- [x] T007 E2E: update journeys (delete through the dialog); pinch on a touch context; tap area (FR-005)
- [x] T008 `CLAUDE.md` files match
- [x] T009 Build, lint, unit tests, e2e; screenshots compared with Web 1, Web 5, Phone 1, Phone 5 (SC-002)
