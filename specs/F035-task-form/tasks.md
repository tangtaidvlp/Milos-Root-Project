# Tasks: Task form

**Input**: [plan.md](plan.md), [spec.md](spec.md). Paths are inside `ui-personal-routine-manager/src/`.

## Phase 1: Frame

- [ ] T001 `components/FormDialog.tsx` + css + test, sharing its base with `PhoneCard`; `hooks/useKeyboardInset.ts` (FR-004, FR-005); commit
- [ ] T002 `components/ConfirmDialog.tsx` on the same frame (FR-007); `components/Switch.tsx`; commit

## Phase 2: Form (US1, US2, US3)

- [ ] T003 [P] [US1] `features/board/utils/clockText.ts` (`parseClock`, `formatClock`) + test
- [ ] T004 [P] [US2] `features/board/utils/taskClash.ts` + test
- [ ] T005 [US1] `TimeField` and `LengthPicker` (FR-002) + test; commit
- [ ] T006 [US1] `CategoryPills` as an equal grid and `PaletteSwatches` as one row of dots with + (FR-001, FR-006); commit
- [ ] T007 [US1] [US2] [US3] `TaskEditModal` on the new parts: overlap line, Delete, kept notes, to-do link, Enter saves (FR-001, FR-003); component test; commit
- [ ] T008 Delete the old modal CSS and helpers nobody uses

## Phase 3: Close

- [ ] T009 E2E: update journeys; add overlap refusal, custom length, notes kept, phone card
- [ ] T010 `CLAUDE.md` files match
- [ ] T011 Build, lint, unit tests, e2e; screenshots compared with Web 2, Phone 2, Phone 3 (SC-002)
