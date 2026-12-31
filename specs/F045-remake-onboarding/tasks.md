# Tasks: Remake onboarding with one daily routine

**Input**: [spec.md](spec.md), [plan.md](plan.md). `BE` = `ms-personal-routine-manager/`, `FE` = `ui-personal-routine-manager/`.

## Phase 1: User Story 1 - One daily routine (P1)

**Goal**: every day copies the daily routine. **Test**: a Monday and a Saturday both start with its task.

- [ ] T001 [P] [US1] Tests first in BE `component/{DailyRoutineComponentTest,OnboardingComponentTest,DefaultRoutineComponentTest,BuddyActionsComponentTest,BuddyChatComponentTest}`: a Saturday copies and resets to the daily routine although a weekend routine has tasks (its tasks stay stored); sign-up makes only "Daily Routine"
- [ ] T002 [US1] BE `DefaultRoutineService.resolveTemplateFor(user)` always daily, callers updated, `RoutineTemplateRules` and its test deleted (R2, FR-001)
- [ ] T003 [US1] BE `UserService`: one routine at sign-up, named "Daily Routine" (FR-002)
- [ ] T004 [US1] BE Buddy tools: no type, "daily routine" texts (R4, FR-004)
- [ ] T005 [US1] BE `docs/test-flows.md`, `.claude/rules/routines-and-tasks.md`; full test run
- [ ] T006 [P] [US1] FE `features/default-routine`: one routine in `useDefaultRoutine`, no switch, no copy; `routineTypeForTab`, `utils/routineTypeForDate`, `types/routineType` deleted; the line under the name in `MorePage` deleted (FR-004)

## Phase 2: User Story 2 - Three guided steps (P1)

**Goal**: the setup screen of the sketches. **Test**: sign up, Next, Next, "Let's go" at both sizes.

- [ ] T007 [P] [US2] FE `features/board`: `firstTaskCard` and `isToolbarDimmed` props (R8, FR-006)
- [ ] T008 [P] [US2] FE `features/buddy-chat/components/BuddyChat.tsx`: greeting bubbles and `suggestion` (R9), with a component test
- [ ] T009 [US2] FE `features/onboarding/components/SetupSteps.tsx`, `content/setupSteps.ts`, step tokens in `styles/tokens.css` and `styles/contrast.test.ts` (R5, R6)
- [ ] T010 [US2] FE `features/onboarding/pages/OnboardingPage.tsx`: layout, steps, dimming, focus, phone switch in the tools row (R7, FR-005 to FR-007)

## Phase 3: User Story 3 - No replay (P2)

**Goal**: the old instructions are gone. **Test**: account menu and More have no "Replay tour".

- [ ] T011 [US3] FE: delete `features/walkthrough`, "Replay tour" in `Sidebar`, `MorePage`, `AppShell`, `shellContext`, and what only it used (`data-tour`, `tourId`, `--z-tour`, icon) (FR-008)

## Phase 4: Checks

- [ ] T012 FE e2e: `helpers.ts`, `sign-in-onboarding`, `radial-view`, `today-board`, `settings-persistence`, `accessibility`; axe on every step, no sideways scroll at 320 px (FR-009)
- [ ] T013 FE `CLAUDE.md` files and `.claude/rules/{e2e,styling}.md`
- [ ] T014 Lint, unit, build, BE tests, full e2e against the new backend; compare with the eight sketches in light, look at dark (SC-001 to SC-005)

**Order**: BE (T001 to T005) and FE (T006 to T013) run side by side; T014 needs both. T007 and T008 can run together. MVP: phases 1 and 2.
