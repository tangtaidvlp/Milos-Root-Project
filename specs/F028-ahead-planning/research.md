# Research: Ahead Planning

## R1 Create endpoint
- Decision: reuse `POST /api/routine-manager/daily-routine/{userId}?date=` (`ensureDailyRoutine`).
- Rationale: already creates any date from the template, idempotent, user-locked (B017).
- Alternatives: new `/plan-ahead` endpoint — duplicate behaviour.

## R2 Where to enforce the limit
- Decision: `createDailyRoutineFromDefault` (the only method that persists a new day).
- Rationale: one place covers POST, Reset day, Buddy copy-routine, cron.
- Alternatives: controller check — misses Reset day and Buddy.

## R3 How the UI learns N
- Decision: add `aheadPlanDays` to `GET /api/v1/app-config` (F024 pattern).
- Alternatives: `VITE_*` env — drifts from the server value.

## R4 "Unplanned" detection
- Decision: GET returns a transient routine with `id: null` for non-today missing days; FE treats `isFuture && !id && !loadError` as unplanned.
- Alternatives: new flag in `DailyRoutineView` — not needed.

## R5 Undo
- Decision: planning a day is not an undo step.
- Rationale: undo applies task changes to an existing day; it can't un-create a day.
