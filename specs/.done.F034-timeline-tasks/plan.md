# Implementation Plan: Timeline and tasks

**Branch**: `feat/F034-timeline-tasks` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Split the task card out of the 720-line `EditingBoard` into `TaskBlock`, restyle it in a CSS module, and add a small pinch hook. Drag logic isn't touched.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: `EditingBoard` loses the card markup, the delete dialog and category lookup; `.ob-board-*` task CSS moves from `App.css` to `TaskBlock.module.css` |
| II Clean Architecture | Pass: inside `features/board` |
| III YAGNI | Pass: no new option |
| IV / V | No change; `TaskBlock` adds no state that re-renders the board |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | Layout by pixel height: under 58px one row, otherwise two; under 24px small text | Same limits as the boards; follows zoom |
| R2 | The now line runs the full width below the task layer | Looks like both boards (day and night) with one rule |
| R3 | Tick colour: white, or ink when white on the accent is under 3:1 | Boards use ink on orange, grey and peach; also right for custom colours |
| R4 | `useTimelinePinch`: two active touch pointers → zoom × distance ratio, anchored at their middle; cancels a pending press | Pointer events are what the board uses already |
| R5 | `onRequestDeleteTask` leaves `BoardProps` | Its only use was the card's ✕; the dialog has its own delete |
