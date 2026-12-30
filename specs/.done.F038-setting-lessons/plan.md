# Implementation Plan: Personal setting and Lessons

**Branch**: `feat/F038-setting-lessons` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Restyle both pages; inline forms move into `FormDialog`. Data code stays.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

All pass. I: `.pt-*` CSS leaves `App.css`. III: a tiny shared `PageSection` (title, note, action) because Analytics (F040) and Profile (F041) use it too. IV: text stays plain.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | Lined paper is a repeating CSS gradient at the line height, not an image | Any length, both themes, tokens only |
| R2 | Paper colours are tokens: `--color-paper`, `--color-paper-line`, `--color-paper-ink` | One place, both themes |
| R3 | `ui-serif, 'New York', Georgia, serif` | No download |
| R4 | The write button is ink on paper, as on the board, the one floating button in the app | Rules §4 allow a shadow only on menus; the board is newer and specific to this page |
