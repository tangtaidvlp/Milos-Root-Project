# Implementation Plan: To-do

**Branch**: `feat/F037-todo` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Restyle rows, add field, panel and dialogs; move row actions into "…" and the toolbar behind Filter. Data hooks stay as they are.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

All pass. II: inside `features/todo`; the "…" uses `MenuButton` / `PhoneCard` through one `RowMenu`. IV: text stays plain. V: no new request; priority change is the existing PUT.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | New default sort `smart` in `sortTodos`: priority, due date, newest | Board order; pure and tested |
| R2 | Done folds under the open list, loading only when unfolded; the Done view goes | Same paged hook; one place |
| R3 | The web menu and phone card share one `TodoActions` content component | One list of actions |
| R4 | The panel keeps to-dos finished while it is open in local state | Undo a misclick without a new request type |
| R5 | `aria-pressed` block buttons in the panel, real checkboxes on the page | As on the boards; both are reachable by keyboard |
