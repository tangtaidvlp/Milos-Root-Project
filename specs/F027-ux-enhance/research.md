# Research: F027

## R1 Where the overview bar lives
- **Decision**: `RadialBoard` renders `DayCategoryBar` as a sibling card above the board (user feedback: not nested).
- **Rationale**: `RadialBoard` is the Circle view everywhere (Today, Default routine, Reflection compare) and already gets `routine.tasks` + `categories` (`BoardProps`). One place covers FR-001 and FR-007 (it re-renders with task changes).
- **Alternatives**: Each page renders it. Rejected: 3 call sites, same data.

## R2 Share math
- **Decision**: Pure `dayCategoryShare(tasks, categories)` returns `{ shares, plannedMinutes, freeMinutes, scaleMinutes }`. Group by `categoryId`; an id missing from `categories` (deleted, or not loaded) → Uncategorised. `scaleMinutes = max(1440, planned)`; `free = max(0, 1440 − planned)`. Sorted by minutes descending, Uncategorised last. Task `durationMinutes` is used as-is (a task crossing midnight counts in full).
- **Rationale**: Covers spec edge cases with one testable function.
- **Alternatives**: Merge overlapping intervals. Rejected: the spec says scale to the planned total.

## R3 Colours
- **Decision**: Category segment colour = `resolveTaskColor(category.color, palette)` + the `--task-accent-light/dark` pattern from Analytics `.seg`. Uncategorised = `--color-text-muted`; free = `--color-bg-muted`.
- **Rationale**: Same colours as Analytics (FR-005), both themes.

## R4 Accessibility (FR-006)
- **Decision**: Each segment gets `title` ("Work · 8.0 h · 33%"). The bar is `role="img"` with an `aria-label` listing all shares and the free time. The legend is visible text. Segments are not focusable.
- **Rationale**: Screen readers get the full data in one label. Keyboard users read the same in the legend. 4+ tab stops for a summary bar would add noise.

## R5 Analytics date label
- **Decision**: New `analytics/utils/dayLabel.ts`:
  - `dayLabel(date)`: tooltip text, moved from both charts.
  - `dayMonth(date)`: unpadded `"6/12"`, built from `getDate()`/`getMonth()+1`. `en-GB` `toLocaleDateString` pads it to `06/12`.
  - 7 days: two lines, weekday then `6/12`. 30 days: `6/12` on every 5th bar, as today.
- **Rationale**: Two short lines fit 7 bars at 320 px; one line "Sat 6/12" would crowd.

## R6 Analytics spacing and corners
- **Decision**: `.bars` gets `margin-top: var(--space-3)`. `.label` gets `margin-top: var(--space-2)` and auto height (2 lines). The legend gets `margin-top: var(--space-2)`. `.stack` gets `border-radius: 4px 4px 0 0; overflow: hidden`, so the top segment is clipped round and the joins stay straight. `.card` (shared with stat cards) is unchanged.

## R7 Personal Setting
- **Decision**: In `.pt-page`, drop `max-width: 720px; margin: 0 auto`. Match Analytics `.page` padding: `var(--space-6)`, and `var(--space-4)` at ≤ 760 px.
- **Extra scroll**: Static reading doesn't show the cause. `.pt-page` is `flex: 1` + `overflow-y: auto` inside `.pt-main`/`.pt-layout`. Implement finds the overflowing element in the browser (dev server), then fixes it at the source in `App.css`. No speculative tweaks.

## R8 Done badge
- **Decision**: `.rv-badge` for Done gets `background: var(--color-green-dark-muted)` (#2F7A5E) and `color: var(--color-text-on-accent)` (white). That's 5.2:1 contrast in both themes. `--color-success` (#10A36B) gives white only ~3.3:1. The badge only ever shows "Done" (`RadialDayChart.tsx:329`), so restyling the class is enough.
