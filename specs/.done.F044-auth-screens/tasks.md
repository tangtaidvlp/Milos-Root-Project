# Tasks: New sign-in, sign-up and email code screens

**Input**: [spec.md](spec.md), [plan.md](plan.md). Paths are under `ui-personal-routine-manager/`.

## Phase 1: Foundational

- [x] T001 [P] `EyeIcon` and `EyeOffIcon` in `src/components/icons/Icons.tsx`, exported from `index.ts`
- [x] T002 [P] `src/features/auth/utils/authChecks.ts` with `authChecks.test.ts` (FR-004)
- [x] T003 `src/features/auth/components/AuthField.tsx` and `.module.css` (R1, FR-002, FR-003)

## Phase 2: User Story 1 - Sign in and sign up (P1)

- [x] T004 [US1] Update `src/features/auth/pages/AuthPage.test.tsx`: new names, show password, checks send nothing, server message
- [x] T005 [US1] Rebuild `src/features/auth/pages/AuthPage.tsx` and `.module.css`: top bar, headings, forms, mode link (FR-001, FR-004, FR-007)

## Phase 3: User Story 2 - Email code (P1)

- [x] T006 [US2] Extend the code tests in `AuthPage.test.tsx`: short code, new message, paste
- [x] T007 [US2] Rebuild `src/features/auth/components/VerifyEmailForm.tsx` and `.module.css` (R4, FR-005)

## Phase 4: User Story 3 - Side panel (P2)

- [x] T008 [US3] `src/features/auth/components/AboutPanel.tsx` and `.module.css`, shown from 1100 px (R2, R3, R7, FR-006)

## Phase 5: Checks

- [x] T009 New names in `e2e/helpers.ts`, `e2e/email-verification.spec.ts`, `e2e/sign-in-onboarding.spec.ts`; no sideways scroll at 320 px (FR-008)
- [x] T010 New colour pairs in `src/styles/contrast.test.ts`; `src/features/auth/CLAUDE.md`
- [x] T011 Lint, unit, build, full e2e; compare with the six sketches in light, look at dark (SC-001 to SC-003)

**Order**: T001, T002 → T003 → T004, T005 → T006, T007 → T008 → T009 → T010 → T011. MVP: phases 1 to 3.
