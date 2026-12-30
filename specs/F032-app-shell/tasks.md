# Tasks: App shell

**Input**: [plan.md](plan.md), [spec.md](spec.md). Paths are inside `ui-personal-routine-manager/src/`.

## Phase 1: Web shell (US1)

- [ ] T001 [US1] `components/MenuButton.tsx` + css + test: opens, Escape returns focus, outside click closes, picking an item closes; commit
- [ ] T002 [US1] `components/layout/AppShell.css`: three panels, 12px gaps, inner scroll (FR-001)
- [ ] T003 [US1] `components/layout/Sidebar.tsx` + test: logo, nav, theme switch, account menu (Profile, Replay tour); folded = same items as icons with name tips (FR-002, FR-006); `navEntries.ts` label "Personal setting" and icon per the board; commit
- [ ] T004 [US1] "Open Buddy" face in `components/layout/PageHeader.tsx`, launcher removed from `BuddyPanel` (FR-005, FR-007); commit

## Phase 2: Phone shell (US2)

- [ ] T005 [US2] `components/layout/TabBar.tsx` (FR-003, FR-006), shown by `AppShell` on phones; Buddy opens the panel and gets focus back
- [ ] T006 [US2] `components/layout/MorePage.tsx` + test, route `/more` in `app/App.tsx`, back arrow in `PageHeader`; commit
- [ ] T007 [US2] Remove the burger, slide-in sidebar, backdrop and their state, CSS and tests (FR-004); commit

## Phase 3: Close

- [ ] T008 Update e2e helpers and journeys that used the removed parts; add a phone journey: every page through the tab bar and More, no sideways scroll at 320px (SC-001, SC-002)
- [ ] T009 `CLAUDE.md` files match
- [ ] T010 Build, lint, unit tests, e2e; screenshots compared with Web 1, Web 4, Phone 1, Phone 13
