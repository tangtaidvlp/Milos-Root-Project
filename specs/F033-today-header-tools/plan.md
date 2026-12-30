# Implementation Plan: Today header and tools

**Branch**: `feat/F033-today-header-tools` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

`BoardToolbar` becomes one tools box with a "…" menu. On phones the toolbar moves under the board and "…" opens a card. The page header holds only the date and, on web, Timeline/Circle.

## Technical Context

Frontend only. No new dependency, API or data change. Tests: Vitest components, Playwright journeys.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: the double "inline and compact" tool rendering, `ToolbarMoreMenu`, `FabButton`, the footer and `nowAndNext`'s footer use are deleted |
| II Clean Architecture | Pass: the board still knows nothing about pages; pages pass actions through `BoardProps` |
| III YAGNI | Pass: `PhoneCard` is needed by "…", Buddy (F036), forms (F035) and to-do options (F037) |
| IV / V | No change |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `components/PhoneCard.tsx`: native `<dialog>` with `showModal()`: dark layer, 16px from the edges, radius 30 | The browser gives the focus trap, Escape and the inert page for free |
| R2 | `ToolsMenu` renders the same items in `MenuButton` (web) or `PhoneCard` (phone), chosen by `useMediaQuery` | One list of actions |
| R3 | Undo/redo reach the toolbar as data (`history` controls), not as a ready-made node, so the box and the card can both show them | `toolbarStart` can't be split between two places. The board still never imports `undo`: it takes a small `{canUndo, canRedo, undo, redo}` type |
| R4 | Narrow web: container query on the toolbar hides the Push label; under that, a class moves undo and zoom to "…" | Works for any mix of open side panels |
| R5 | Usage bar parts get a minimum width that fits their text | Rules §9: the length is always inside |
| R6 | The tour's `add-task` target moves to the "…" button; its text says "tap an empty time, or use …" | FR-005 |
