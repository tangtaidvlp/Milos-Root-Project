# Bugfix: Circle chart drag across midnight breaks Push mode

**Bugfix Branch**: `fix/B016-fix-radial-midnight-drag` · **Created**: 2026-12-01 · **Status**: Fixed
**Affected project(s)**: ui-personal-routine-manager · **Report**: `AI-project-docs/bugs/.done.B016.MD`

## Root cause
`RadialDayChart.minutesForTurn` wrapped a task that crosses midnight (Sleep 23:15 + 7h) round to 00:xx when dragged past 24:00.
The shared drag session (`dragPreview.previewMove`) read 23:55 → 00:05 as a 23-hour move **up**, and Push mode shifted every task after it by that much, so they went to 00:00.
Saved, this left tasks stacked at one time (4 at 23:55), and every later Push-mode drag of them broke the 3-task limit: the board looked stuck.
Separately, both boards placed error notices in the screen centre (`placement="center"`).

## Fix
- `startForTurn` (radialGeometry.ts) replaces `minutesForTurn`: the start is clamped to the day like on the Timeline (crossing task: up to 23:55; others end by 24:00). No wrap.
- Error notices use the default bottom placement; the `center` option and its CSS are removed.

## Regression test
`src/features/radial-view/utils/radialGeometry.test.ts` › `startForTurn` (failed before the fix).

## Verify
Unit 548/548 pass, typecheck clean. e2e `radial-view` + `today-board`: 11 passed, 1 skipped (overnight flag off).
Existing bad data (tasks stacked at 23:55) is not repaired: use **Reset day**, or drag them out with Push mode off.
