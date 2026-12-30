# Implementation Plan: Analytics

**Branch**: `feat/F040-analytics` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Rebuild the page's sections on today's API answer. All sentences and sums come from one pure module, so they can be tested.

## Technical Context

Frontend only: `src/features/analytics`, `src/features/buddy-noticed`. No new dependency, API or data change.

## Constitution Check

All pass. I: `StatCards` and `Highlights` are replaced, not kept. II: inside the feature. III: a small shared `components/PageSection.tsx` (title, note, action), also needed by F038 and F041. IV: item names are plain text. V: same single request per range.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `utils/analyticsStory.ts` turns `Analytics` into rows: trust bars, well-done, worth-noting, week bars, time bars | Pure, tested with a full, a sparse and an empty answer |
| R2 | Enough data = opened on at least 55% of the days; the canvas also asks for 70% marked tasks, which the API doesn't send | FR-002 |
| R3 | Well done: always-done items, then "You're finishing more" if the rate rose, then the best weekday (30 days). Worth noting: items dropped on 2+ days, days without a plan (action: Plan today → Today), then the hardest weekday (30 days) | Only what the answer holds |
| R4 | Bars are plain elements with `role="img"` and a full sentence as name | FR-003, no chart library |
| R5 | New tokens for the orange bar and pale green rows, both themes, in `tokens.css` | One place for colours |
