# Implementation Plan: UI colour and layout polish

**Branch**: `feat/F046-ui-colour-polish` | **Date**: 2027-01-01 | **Spec**: [spec.md](spec.md)

## Technical Context

FE only: React 19, CSS Modules, Vitest, Playwright. No new dependency, endpoint or token, so no research, data model or contracts files.

## Constitution Check

All pass. Security: no new input or data. Performance: CSS only, no new requests.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `resolveTaskColor` also returns `--task-solid` = `--color-category-picked-<id>`; a custom or unset colour falls back to a darkened accent in CSS | One source for solid fills (current task, category buttons, picked pill); replaces the `data-shade` rules |
| R2 | Task tint = 15% accent on the surface (22% in dark theme; finished 6% and 9%), for palette and custom colours | Livelier, same for both kinds, and every text stays above 4.5:1; 28% fails |
| R3 | Left bar and own-colour current task come back from before F031; the name uses the Circle labels' OKLCH approach | FR-001, FR-002 |
| R4 | `nowLine` moves above the task layer, without an edge | Visible on every task; the user removed the edge (faint on an orange task) |
| R5 | On phones `RadialBoard` renders `DayCategoryBar` inside its scroller; the list loses its own scroll everywhere | FR-004; the scroller already exists |
