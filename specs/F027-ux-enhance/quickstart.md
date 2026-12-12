# Quickstart: F027

## Automated
```bash
cd ui-personal-routine-manager
pnpm test && pnpm lint && pnpm build
```
Expected: all pass. `dayCategoryShare.test.ts` covers the spec examples (Work 8 h / Health 1 h / 2 h uncategorised → 33/4/8%, 13 h free), over 24 h, no tasks, and unknown category → Uncategorised.

## Manual (BE :8080, FE :5173, light and dark theme)
1. Today → Circle: the overview card shows above the clock. Segments and legend match the tasks. Move a task's category and the bar updates.
2. Default routine and Reflection compare in Circle view: the card shows there too.
3. Mark a task done: the Done badge is green with white text.
4. Analytics 7 days: labels read `Sat` / `6/12`; titles are "How your time went" and "How tasks going"; bar tops are rounded; spacing is visible. At 30 days, labels don't overlap at 320 px.
5. Personal Setting at 1440 px and 375 px: content fills the width like Analytics, and scrolling stops at the Buddy tone card.

Contract: [contracts/ui.md](contracts/ui.md).
