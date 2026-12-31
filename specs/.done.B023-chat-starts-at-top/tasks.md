# Tasks: Buddy chat starts at the top

**Input**: [spec.md](spec.md), [plan.md](plan.md). Paths are under `ui-personal-routine-manager/`.

## Phase 1: User Story 1 - A short conversation starts at the top (P1)

**Independent Test**: `pnpm exec playwright test buddy-panel`

- [x] T001 [US1] Failing test in `e2e/buddy-panel.spec.ts` at 1440 and 390 px: the greeting is at the top and does not move when messages are added (FR-001, FR-002, FR-005)
- [x] T002 [US1] Remove the bottom alignment from `.rows` in `src/features/buddy-chat/components/ChatThread.module.css` (R1)
- [x] T003 [US1] In the B022 long-conversation test, check the thread is at its end (FR-003)

## Phase 2: Checks

- [x] T004 Journey line in `.claude/rules/e2e.md`
- [x] T005 Long thread (21 messages, the per-minute limit) opens at the newest and loading earlier ones keeps the position (FR-003, FR-004, SC-002); lint, unit, build, full e2e

**Order**: T001 → T002 → T003, T004 → T005.
