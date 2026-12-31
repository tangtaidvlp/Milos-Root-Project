# Tasks: Extra empty space below the app

**Input**: [spec.md](spec.md), [plan.md](plan.md). Paths are under `ui-personal-routine-manager/`.

## Phase 1: User Story 1 - The app stays in the window (P1)

**Independent Test**: `pnpm exec playwright test buddy-panel`

- [ ] T001 [US1] Failing test in `e2e/buddy-panel.spec.ts`: after a message taller than the window, the document has no extra scroll and the thread still scrolls (FR-001, FR-002)
- [ ] T002 [US1] `position: relative` on `.thread` in `src/features/buddy-chat/components/ChatThread.module.css` (R1, FR-001, FR-003)
- [ ] T003 [P] [US1] `100dvh` in `src/styles/base.css` (R3)

## Phase 2: Checks

- [ ] T004 Rule in `.claude/rules/styling.md`: a scroll box that holds `.visually-hidden` text is positioned
- [ ] T005 Measure every page at 1440 and 390 px (SC-001); lint, unit, build, full e2e

**Order**: T001 → T002, T003 → T004 → T005.
