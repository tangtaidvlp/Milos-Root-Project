# Tasks: Buddy chat

**Input**: [plan.md](plan.md), [spec.md](spec.md). Paths are inside `ui-personal-routine-manager/src/features/buddy-chat/` unless they say otherwise.

- [x] T001 [US1] `utils/groupMessages.ts` + test; `sentAt` on `ChatItem` (R1, R2); commit
- [x] T002 [US1] `components/ChatThread.tsx` + css: groups, faces, time labels, large thumb, typing dots, history notes, proposal cards (FR-001, FR-004, FR-005); commit
- [x] T003 [US1] `components/ChatComposer.tsx` + css: field, smile, thumb or send; commit
- [x] T004 [US1] `components/BuddyPanel.tsx`: header, "Active now", sleeping face; shorter greeting; commit
- [x] T005 [US2] Phone card on the shared dialog base, 60% high, keyboard-aware, focus return, check-in (FR-002, FR-003); commit
- [x] T006 Delete the old chat CSS and tokens
- [x] T007 E2E: update Buddy, check-in and undo journeys; phone card open, close, dimmed page
- [x] T008 `CLAUDE.md` files match
- [x] T009 Build, lint, unit tests, e2e; screenshots compared with Web 1, Web 5, Phone 8, Phone 9 (SC-001, SC-002)
