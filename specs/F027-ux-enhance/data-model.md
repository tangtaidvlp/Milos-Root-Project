# Data Model: F027

No stored data or API change. One derived, client-only shape (`radial-view/utils/dayCategoryShare.ts`):

```ts
type CategoryShare = {
  categoryId: string | null   // null = Uncategorised
  name: string                 // category name or "Uncategorised"
  color: string | null         // palette id; null = neutral
  minutes: number              // sum of durationMinutes
  percent: number              // minutes / scaleMinutes * 100
}

type DayCategoryOverview = {
  shares: CategoryShare[]      // minutes desc, Uncategorised last, no zero entries
  plannedMinutes: number       // sum of all task durations
  freeMinutes: number          // max(0, 1440 - planned)
  scaleMinutes: number         // max(1440, planned)
}
```

Rules: a `categoryId` that isn't in `categories` (deleted, or not loaded) counts as Uncategorised. Inputs come from `BoardProps.routine.tasks` and `BoardProps.categories`.
