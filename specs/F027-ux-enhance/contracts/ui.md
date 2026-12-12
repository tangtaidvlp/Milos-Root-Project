# UI Contract: F027

## DayCategoryBar (`radial-view/components/DayCategoryBar.tsx`)

Props: `{ tasks: BoardTask[]; categories?: TaskCategory[] }`. Rendered by `RadialBoard` above the board: bar + legend only, no card, title or summary.

```
┌ ui-card ─────────────────────────────────────────────┐
│ Day overview                    11.0 h of 24 h planned │
│ [■■■■■■■■|■|■■|░░░░░░░ 13.0 h free ░░░░░░░░░░░░░░░░░] │  rounded pill, 2px gaps
│ ● Work   ● Health   ● Uncategorised                    │  legend wraps
└──────────────────────────────────────────────────────┘
```

- Over 24 h: no free segment; the summary reads "26.0 h planned".
- No tasks: one grey segment "24.0 h free"; no legend.
- Free text is hidden when the free segment is under ~15% wide.
- Segment `title`: `"<name> · <h> · <n>%"`. Bar: `role="img"`, `aria-label` = all shares + free.
- Segments under 1% keep a minimum width of 2px.
- Category segments show their hours inside (white text) when at least 8% of the bar.

## Analytics

| Chart | Title | 7-day label | 30-day label |
|---|---|---|---|
| CategoryTime | How your time went | `Sat` / `6/12` (2 lines) | `6/12` every 5th bar |
| DayBars | How tasks going | same | same |

Bars: 4px rounded top corners. Spacing: title → bars `--space-3`, bars → labels `--space-2`.

## Done badge

`.rv-badge`: background `--color-green-dark-muted`, text `--color-text-on-accent`.
