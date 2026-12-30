# Implementation Plan: Task form

**Branch**: `feat/F035-task-form` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

A shared `FormDialog` frame on the native `<dialog>`, and `TaskEditModal` rebuilt on it from small parts: `TimeField`, `LengthPicker`, `CategoryPicker`, `PaletteSwatches`, `Switch`.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: `.ob-modal*` CSS and hours/minutes helpers without users are deleted |
| II Clean Architecture | Pass: generic parts in `components/`, board rules in `features/board/utils` |
| III YAGNI | Pass: `FormDialog` and `Switch` have users today (to-do, schedule, goals, categories, lessons, profile) |
| IV Security | Client checks are hints; the server validates |
| V Performance | No change |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `FormDialog` and F033's `PhoneCard` share one base over `<dialog>` + `showModal()` | Same frame, focus and Escape rules |
| R2 | `useKeyboardInset` sets `--keyboard-inset` from `visualViewport` | iPhones don't resize the page for the keyboard |
| R3 | Text time fields with a pure `parseClock` (`1605`, `16:05`, `9:05`) | Rules §12 want a number keyboard, which has no colon; `type="time"` can't be styled or typed that way |
| R4 | `findClash(tasks, start, duration, ownId)` in `utils/`; checked when creating, or when time or the switch changed | User Story 2.2 |
| R5 | Category colours: `--task-*` pale value when not picked; picked = accent darkened with `color-mix` until white reads, except the exact six in rules §2 | Works for users' own categories |

## Files

New: `components/FormDialog.tsx`, `components/Switch.tsx`, `hooks/useKeyboardInset.ts`, `features/board/components/{TimeField,LengthPicker}.tsx`, `features/board/utils/{clockText,taskClash}.ts` + tests.
Changed: `TaskEditModal`, `CategoryPills`, `PaletteSwatches`, `ConfirmDialog`, `BoardProps` callers (tasks for the clash check), `App.css`, e2e, `CLAUDE.md` files.
