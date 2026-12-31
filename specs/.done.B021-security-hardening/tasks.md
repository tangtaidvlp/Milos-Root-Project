# Tasks: Security hardening

**Input**: [plan.md](plan.md), [spec.md](spec.md). Each story is its own backend PR; tests are written first and must fail.

- [x] T001 [US1] `RoutineOwnershipComponentTest`: every legacy endpoint with another user's id → 403, data unchanged; unknown id → 404; mixed batch → nothing changed; an existing id in a create body leaves that row alone (FR-001, FR-002, FR-003, FR-012)
- [x] T002 [US1] Ownership checks in `RoutineViewService`, deletes routed through it (R1, R2)
- [x] T003 [US1] Clear ids on created tasks and routines (R3)
- [x] T004 [US1] `.claude/rules/routines-and-tasks.md`, `docs/test-flows.md`; PR
- [x] T005 [US2] Sign-out ends the session; cookie path; daily clean-up; unused code removed (FR-004 to FR-007; R4, R5); PR
- [x] T006 [US3] Password of at least 8 characters at sign-up (FR-008, R6); PR
- [x] T007 [US4] Address limits and the global Buddy cap (FR-009, FR-010; R7, R8); PR
- [x] T008 [US5] `JWT_SECRET` (FR-011, R9); compose files, `.env.example`, Railway notes, `AI-project-docs/VPS-DEPLOYMENT.md`; PR
- [x] T009 Full browser suite on the result (SC-007); root pin; close the spec
