# Tasks: F027 UX Enhance

**Input**: `specs/F027-ux-enhance/` (spec, plan, research, data-model, contracts/ui.md, quickstart)
**Repo**: all paths are under `ui-personal-routine-manager/` (FE only). Branch `feat/F027-ux-enhance`.
**Tests**: unit test for the new share math (non-trivial logic); update existing tests the change breaks.
**Verify**: `pnpm test && pnpm lint && pnpm build`

## Phase 1: Setup

- [X] T001 Create branch `feat/F027-ux-enhance` from `main` in `ui-personal-routine-manager/`

## Phase 2: Foundational

None. The stories are independent.

## Phase 3: User Story 1 - Day category overview bar (P1) 🎯 MVP

**Goal**: The Circle view shows a card above the clock with a bar splitting 24 h by category, plus a summary and a legend.
**Independent test**: Today → Circle with tasks in 2+ categories; the segments, summary and legend match the durations (quickstart steps 1–2).

- [X] T002 [P] [US1] Create pure `dayCategoryShare(tasks: BoardTask[], categories?: TaskCategory[]): DayCategoryOverview` in `src/features/radial-view/utils/dayCategoryShare.ts`. Use the types in data-model.md. Group by `categoryId`. A null id, or an id not in `categories` (deleted / not loaded / undefined list), goes to one Uncategorised share (`categoryId: null`, name "Uncategorised", `color: null`). `plannedMinutes = Σ durationMinutes`, `scaleMinutes = max(1440, planned)`, `freeMinutes = max(0, 1440 − planned)`, `percent = minutes / scaleMinutes * 100`. Sort by minutes desc with Uncategorised last; drop zero-minute shares.
- [X] T003 [P] [US1] Unit tests in `src/features/radial-view/utils/dayCategoryShare.test.ts`: the spec example (Work 480, Health 60, uncategorised 120 → 33.3/4.2/8.3%, free 780, planned 660). Also: over 24 h (planned 1560 → free 0, scale 1560); no tasks (free 1440, shares []); a deleted category id → Uncategorised; `categories` undefined → all Uncategorised; ordering.
- [X] T004 [US1] Create `src/features/radial-view/components/DayCategoryBar.tsx` + `DayCategoryBar.module.css` per contracts/ui.md. A `ui-card` with title "Day overview" on the left. On the right, a summary: `"<h> of 24 h planned"`, or `"<h> planned"` when planned > 1440 (use `formatHours` from `src/features/analytics/utils/categoryTime.ts`).
  - Bar: a pill (fully rounded, `overflow: hidden`) with 2px gaps. Category segments are sized `flex: minutes` (`flex-grow`, min-width 2px) and coloured via `usePalette` + `resolveTaskColor(color, palette)` with `--task-accent-light/dark` and a light/dark rule like `.seg` in `src/features/analytics/components/Analytics.module.css`. Uncategorised uses `var(--color-text-muted)`. The free segment (`flex: freeMinutes`, `var(--color-bg-muted)`) shows centred `"<h> free"` text only when free ≥ 15% of scale.
  - Segment `title`: `"<name> · <h> · <rounded %>%"`. The bar is `role="img"` with an `aria-label` listing every share plus the free time.
  - Legend: a `<ul>` with a dot and name per share, wrapping. Hidden when there are no shares.
- [X] T005 [US1] Render `<DayCategoryBar tasks={tasks} categories={categories} />` in `src/features/radial-view/components/RadialBoard.tsx` between the toolbar and `.rv-body`. `rv-body` stays `flex: 1`, so the clock takes the rest of the space. Check that Today, Default routine and Reflection compare (`DailyRoutinePage`, `DefaultRoutineEditor`) all show it.
- [X] T006 [US1] Add a "Day overview (F027)" bullet to `src/features/radial-view/CLAUDE.md`: where the bar sits, that the math is in `utils/dayCategoryShare.ts`, and that it counts planned time.

## Phase 4: User Story 2 - Clearer Analytics charts (P2)

**Goal**: Day/month labels, more spacing, new titles, rounded bar tops.
**Independent test**: quickstart step 4.

- [X] T007 [P] [US2] Create `src/features/analytics/utils/dayLabel.ts`:
  - `dayLabel(date)`: tooltip text, moved verbatim from `DayBars.tsx`/`CategoryTime.tsx`.
  - `dayMonth(date)`: unpadded `` `${d.getDate()}/${d.getMonth() + 1}` `` via `parseDateInputValue`.
  - `weekday(date)`: `toLocaleDateString('en-GB', { weekday: 'short' })`.
  Add `dayLabel.test.ts` for `dayMonth('2026-12-06') === '6/12'`.
- [X] T008 [US2] In `src/features/analytics/components/CategoryTime.tsx` and `DayBars.tsx`:
  - Use `dayLabel.ts` and delete the local `dayLabel` copies.
  - Axis label: 7 days → two lines (`weekday` then `dayMonth`); 30 days (dense) → `dayMonth` on every 5th bar, as today.
  - Titles: "How your time went" (CategoryTime), "How tasks going" (DayBars).
- [X] T009 [US2] In `src/features/analytics/components/Analytics.module.css`:
  - `.bars`: `margin-top: var(--space-3)`.
  - `.label`: `margin-top: var(--space-2)`, auto height, centred text, room for 2 lines.
  - `.legend`: `margin-top: var(--space-2)`.
  - `.stack`: `border-radius: 4px 4px 0 0; overflow: hidden`.
  - Don't change `.card` (it's shared with the stat cards). Raise `.bars` height if the 2-line label squeezes the bars.
- [X] T010 [US2] Update `src/features/analytics/pages/AnalyticsPage.test.tsx` (the `'Day by day'` query becomes `'How tasks going'`) and the title name in `src/features/analytics/CLAUDE.md` (F026 line: "How your time went").

## Phase 5: User Story 3 - Personal Setting layout (P3)

**Goal**: Full content width, no scroll past the last card.
**Independent test**: quickstart step 5.

- [X] T011 [US3] In `src/App.css` `.pt-page`: remove `max-width: 720px` and `margin: 0 auto`, and set padding to `var(--space-6)`, with `var(--space-4)` at `max-width: 760px` to match Analytics `.page`.
- [X] T012 [US3] Find the extra-scroll cause on Personal Setting in the browser (dev server, DevTools: which element overflows `.pt-page` or the shell). Fix it at its source in `src/App.css` or the owning CSS module. Record the cause in one line in the commit message.

## Phase 6: User Story 4 - Green Done badge (P3)

**Goal**: The Done badge has a green background and white text.
**Independent test**: quickstart step 3.

- [X] T013 [P] [US4] In `src/App.css` `.rv-badge`: `background: var(--color-green-dark-muted); color: var(--color-text-on-accent);` (5.2:1 contrast in both themes).

## Phase 7: Polish

- [X] T014 Run `pnpm test && pnpm lint && pnpm build` in `ui-personal-routine-manager/`; all pass.
- [X] T015 Manual check of quickstart.md steps 1–5 in light and dark theme at 375 px and 1440 px.

## Dependencies

- T001 → everything. US1–US4 are independent of each other.
- US1: T002 → T003, T004 → T005 → T006. US2: T007 → T008 → T009/T010. US3: T011 → T012.
- T014–T015 last.

## Parallel examples

- T002, T007, T011 and T013 touch different files and can run together.
- US2, US3 and US4 can run beside US1, but T011 and T013 both edit `src/App.css`: do them in sequence.

## Implementation strategy

MVP = US1 (the only new capability). Then US2, then US3 + US4 (small CSS). One commit per story is fine; push and PR only when asked.
