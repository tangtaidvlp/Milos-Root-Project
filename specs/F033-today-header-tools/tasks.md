# Tasks: Today header and tools

**Input**: [plan.md](plan.md), [spec.md](spec.md). Paths are inside `ui-personal-routine-manager/src/`.

## Phase 1: Header (US1)

- [ ] T001 [US1] `features/daily/components/DateNav.tsx`, `pages/DailyRoutinePage.tsx`: date first, arrows, "Today" only when away, no routine name (FR-001, FR-003); commit
- [ ] T002 [US1] `features/board/components/DayCategoryBar.tsx` + css per rules §9; two columns of names on phone; commit

## Phase 2: Tools (US2)

- [ ] T003 [US2] `components/PhoneCard.tsx` + css + test; commit
- [ ] T004 [US2] `features/board/components/BoardToolbar.tsx`: one box, history as data, "…" through `ToolsMenu.tsx` (replaces `ToolbarMoreMenu`) with Add a task, page actions, Reset day; test; commit
- [ ] T005 [US2] Phone: toolbar under the board with Timeline/Circle; card with undo, redo, zoom; "Back to today" pill; commit
- [ ] T006 [US2] Remove the clock readout, "+ Add task", `FabButton`, footer and their CSS and tests; setup boards use the same tools (FR-003, FR-005); commit
- [ ] T007 [US2] Tour target and text (R6)

## Phase 3: Close

- [ ] T008 E2E: update journeys; add "add a task from the menu" by keyboard and on a phone; no overflow at 320, 800 and 1100px (FR-004, SC-002)
- [ ] T009 `CLAUDE.md` files match
- [ ] T010 Build, lint, unit tests, e2e; screenshots compared with Web 1, Web 3, Phone 1, Phone 4 (SC-001)
