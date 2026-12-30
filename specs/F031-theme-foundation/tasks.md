# Tasks: Theme foundation

**Input**: [plan.md](plan.md), [spec.md](spec.md), [contracts/tokens.md](contracts/tokens.md). Paths are inside `ui-personal-routine-manager/`.

## Phase 1: Tokens (US1)

- [ ] T001 [US1] `src/styles/contrast.test.ts`: add the pairs of FR-005 (secondary on surface, page and quiet fill; ink on buddy bg; on-accent on now; accent-text on surface; placeholder 3:1). They fail first
- [ ] T002 [US1] `src/styles/tokens.css`: values, new tokens, type, radius and control height per the contract, light and dark; drop primitives nobody uses
- [ ] T003 [US1] `index.html`: no web font, zoom allowed, title "Milos"; `src/styles/base.css`: no `touch-action` on the page
- [ ] T004 [US1] Commit: `feat(F031): Milos colours, type and shape tokens`

## Phase 2: Shared controls (US2)

- [ ] T005 [US2] `src/styles/base.css`: `.ui-btn`, `.ui-icon-btn`, `.ui-segmented`, `.ui-notice`, field look per rules §5 and §12
- [ ] T006 [US2] `src/components/ThemeControl.tsx`: icons only in the sidebar (rules §6); `ThemeControl.test.tsx`
- [ ] T007 [US2] `src/App.css`: remove overrides that fight the shared controls
- [ ] T008 [US2] Commit: `feat(F031): one style for buttons, switches and fields`

## Phase 3: Brand icons (US1)

- [ ] T009 [P] [US1] `src/components/icons/brand.tsx` (`MilosLogo`, `BuddyFace`, `DefaultAvatar`) and exports; `public/favicon.svg` = logo, linked from `index.html`; commit

## Phase 4: Lengths (US3)

- [ ] T010 [P] [US3] `src/utils/formatDuration.ts` + test; replace `utils/formatHours` and `reflection/utils/formatMinutes`; `formatMinutesLeft` uses it; delete the old files; commit

## Phase 5: Close

- [ ] T011 `.claude/rules/styling.md` and `features/analytics/CLAUDE.md` match the new state
- [ ] T012 Build, lint, unit tests, e2e; screenshots of every page, both themes, 1440 and 390 px
