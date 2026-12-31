# Implementation Plan: Extra empty space below the app

**Branch**: `fix/B022-extra-page-scroll` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Root cause

Each message has a `.visually-hidden` label with `position: absolute`. The chat's scroll box (`ChatThread.module.css`, `.thread`) is not positioned, so the labels are placed against the document, not the box. They are not clipped, and the document grows to reach the last one. `PersonalTargetPage.module.css` already had the same bug and fix.

## Technical Context

React 19, CSS Modules, Playwright. No dependency, API or data change (no research, data model or contracts needed).

## Constitution Check

I–V pass: a CSS fix in the element that scrolls, failing test first, no new code paths.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `position: relative` on `.thread` | Smallest root fix; same as `PersonalTargetPage` |
| R2 | No `overflow: hidden` on the document | Hides the symptom; sign-in and setup must still scroll |
| R3 | `min-height: 100dvh` instead of `100vh` in `base.css` (`html, body`, `#root`) | On phones `100vh` is taller than the visible area, while the shell is `100dvh` |
| R4 | Playwright test in `e2e/buddy-panel.spec.ts` | Layout exists only in a real browser |
