# Implementation Plan: Theme foundation

**Branch**: `feat/F031-theme-foundation` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Change the values in `tokens.css` and the shared `.ui-*` classes in `base.css`; the rest of the app follows. Add brand icons and one length formatter.

## Technical Context

**Language/Version**: TypeScript, React 19, Vite 8, plain CSS | **Dependencies**: existing only | **Storage**: N/A
**Testing**: Vitest (`contrast.test.ts`, `noRawColors.test.ts`, `formatDuration.test.ts`), Playwright | **Project Type**: frontend submodule only

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: `formatHours` and `reflection/formatMinutes` merge into one `formatDuration` |
| II Clean Architecture | Pass: tokens → `.ui-*` → modules, as today |
| III YAGNI | Pass: a token is added only for a role used by an E003 board |
| IV Security | No input, auth or data change |
| V Performance | Better: no web font request |

## Decisions

| # | Decision | Why | Alternative |
|---|---|---|---|
| R1 | Keep token names, change values | 90+ files follow without edits | Rename to the rules' names: churn for nothing |
| R2 | `--color-text-muted` = grey, not mid grey | Mid grey is 3.6:1; muted is used for real text | Mid grey: fails FR-005 |
| R3 | Dark blue `#3A6FCB` | White on it is 4.9:1. Blue text uses `--color-accent-text` | The light blue: too dark on dark panels |
| R4 | Text fields: the border never changes, the blue cursor shows focus. Every other control keeps a visible focus ring | Rules §12; WCAG 2.4.7 accepts a visible caret | Ring on fields: against the rules |
| R5 | Remove `user-scalable=no` and `touch-action: pan-x pan-y` from the page | FR-008; axe already reports it | none |

No data model. Token names: [contracts/tokens.md](contracts/tokens.md).

## Files

`index.html`, `public/favicon.svg`, `src/styles/{tokens,base}.css`, `src/styles/contrast.test.ts`, `src/components/icons/{brand.tsx,index.ts}`, `src/components/ThemeControl.tsx`, `src/utils/formatDuration*.ts`, callers of the two old formatters, `src/App.css` (only rules that override shared controls), `.claude/rules/styling.md`.
