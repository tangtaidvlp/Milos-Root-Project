# Research: Usage analytics

## R1. Tell "untouched" from "marked not done"
- **Decision**: `daily_task.completed` nullable; `null` = untouched. Outcome: done unless `false`. Board shows a passed task ticked (user choice, 2026-12-11).
- **Rationale**: Only a stored third state separates the two; one column change, no new table.
- **Alternatives**: Infer from `activity_record` NOT_DONE rows (breaks after 90-day retention, couples outcome to history); new `dropped` column (two booleans for one fact).

## R2. Where events are recorded
- **Decision**: FE posts all 6 kinds to one endpoint, fire-and-forget, after the action succeeds.
- **Rationale**: FR-009 by construction (separate request, errors swallowed); FE knows a user action from a Buddy one; one BE path.
- **Alternatives**: Server-side recording in each controller (shares the action's transaction, so a failed insert fails the action; Buddy AI-tool edits would count as user edits).

## R3. Event storage
- **Decision**: New `app_event` table, local date and time stamped at write.
- **Rationale**: `activity_record` is a day-plan history with task fields; events have none. Local time must survive a zone change (spec edge case).
- **Alternatives**: New kinds in `activity_record` (CHECK constraint rewrite, unrelated columns, plan_date ≠ event date).

## R4. "App use" days
- **Decision**: Distinct `local_date` of `APP_OPENED` events in range.
- **Rationale**: Every visit records one; no union with other tables needed.

## R5. Analytics computation
- **Decision**: BE pure `AnalyticsRules` over `DayOutcomeRules` output for 2N days (current + previous range).
- **Rationale**: Reuses the outcome rule; deterministic unit tests; one request for the page.
- **Alternatives**: FE computing from `/activity/days` (needs a second endpoint for app use anyway; rules split across repos).

## R6. Buddy undo detection
- **Decision**: FE `useUndoRedo` sends `BUDDY_UNDONE` when the undone step's label equals a shared `BUDDY_CHANGES_LABEL` constant.
- **Rationale**: The label is the only marker of a Buddy step (BE undo goes through task-changes as USER).
