# Implementation Plan: F027 UX Enhance

**Branch**: `feat/F027-ux-enhance` (FE only) | **Date**: 2026-12-12 | **Spec**: [spec.md](spec.md)

## Summary

Frontend-only display work in `ui-personal-routine-manager`:
1. New day category overview bar inside `RadialBoard` (above the clock), computed from the tasks and categories the board already has.
2. Analytics charts: day/month labels, more spacing, new titles, rounded bar tops.
3. Personal Setting: full content width and no extra scroll.
4. Circle view Done badge: existing dark green + white text.

No backend or API change.

## Technical Context

**Language/Version**: TypeScript 5, React 19

**Primary Dependencies**: Vite 8, CSS modules + `App.css`, existing palette helpers (`usePalette`, `resolveTaskColor`)

**Storage**: N/A

**Testing**: Vitest + Testing Library (`pnpm test`), `pnpm build` (tsc), `pnpm lint`

**Target Platform**: Browser SPA (GitHub Pages)

**Project Type**: Web frontend

**Performance Goals**: Bar math is O(tasks) per render (≤ tens of tasks); no extra requests

**Constraints**: Light and dark themes; widths 320–1440 px

**Scale/Scope**: ~8 files changed, 3 new

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass. Share math is a pure util; the two copies of the analytics date label move into one util. |
| II Clean Architecture | Pass. New code stays in `features/radial-view/` and `features/analytics/`; no HTTP. |
| III Simplicity | Pass. No new dependency; reuses palette colour helpers and tokens. |
| IV Security | No impact: display only, no input or data change. |
| V Performance | No impact: no new requests; O(tasks) math per render. |
| Constraints | API shapes unchanged; tests updated; done = test + build + lint pass. |

Post-design re-check: Pass, no violations.

## Project Structure

### Documentation

```text
specs/F027-ux-enhance/
├── plan.md, research.md, data-model.md, quickstart.md
├── contracts/ui.md
└── tasks.md (next: /speckit-tasks)
```

### Source Code (`ui-personal-routine-manager/`)

```text
src/features/radial-view/
├── utils/dayCategoryShare.ts          # NEW pure: tasks + categories -> shares, free, planned
├── utils/dayCategoryShare.test.ts     # NEW
├── components/DayCategoryBar.tsx      # NEW card: title, summary, bar, legend
├── components/DayCategoryBar.module.css  # NEW
├── components/RadialBoard.tsx         # render DayCategoryBar between toolbar and rv-body
└── CLAUDE.md                          # document the bar
src/features/analytics/
├── utils/dayLabel.ts                  # NEW: tooltip label + axis label (moved from both charts)
├── components/CategoryTime.tsx        # title "How your time went", axis label
├── components/DayBars.tsx             # title "How tasks going", axis label
├── components/Analytics.module.css    # spacing, rounded .stack top, 2-line label
├── pages/AnalyticsPage.test.tsx       # update "Day by day" text
└── CLAUDE.md                          # new title name
src/App.css                            # .pt-page width/scroll fix; .rv-badge green
```

**Structure Decision**: Existing feature folders; the bar belongs to `radial-view` because only the Circle view shows it.

## Complexity Tracking

None.
