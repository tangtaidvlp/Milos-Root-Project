# Implementation Plan: New sign-in, sign-up and email code screens

**Branch**: `feat/F044-auth-screens` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Technical Context

React 19, CSS Modules, Vitest, Playwright. No new dependency, API or data (no research, data model or contracts needed).

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: one `AuthField` replaces five copied inputs; the old switch and panel styles go |
| II Clean Architecture | Pass: everything stays in `features/auth` |
| III YAGNI | Pass: static sample data, no illustration framework, no form library |
| IV Security | Pass: password hidden by default, still in memory only |
| V Performance | Pass: no image or font added |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `components/AuthField.tsx`: label, input, and the eye when `type="password"` | Same field five times |
| R2 | `components/AboutPanel.tsx`: the blue panel, static, sample part `aria-hidden` | FR-006 |
| R3 | Panel colours use the existing semantic tokens | Match the sketch in light and give a dark version for free |
| R4 | The code is one transparent `<input>` over six decorative boxes | Paste, autofill and screen readers work as one field (FR-005) |
| R5 | Forms use `noValidate` and `utils/authChecks.ts` | Messages in the sketch's place, not browser bubbles (FR-004) |
| R6 | The mode link is one button outside the forms whose text changes | Keeps focus on switching; "Sign in" is unique inside its form |
| R7 | Panel from 1100 px; phone bar up to 760 px | Task rows need about 1100 px |
| R8 | `ThemeControl` unchanged | Shared with setup and Profile |

## Files (`ui-personal-routine-manager/`)

`src/features/auth/{pages/AuthPage,components/VerifyEmailForm,components/AuthField,components/AboutPanel}.{tsx,module.css}`, `src/features/auth/utils/authChecks.ts`, `src/components/icons/{Icons.tsx,index.ts}` (eye), `src/styles/contrast.test.ts`, `src/features/auth/CLAUDE.md`, e2e helpers and the two sign-in specs.
