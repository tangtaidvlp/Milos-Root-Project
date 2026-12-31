# Implementation Plan: Buddy chat starts at the top

**Branch**: `fix/B023-chat-starts-at-top` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Root cause

F036 bottom-aligned short threads on purpose: `.rows` in `ChatThread.module.css` had `justify-content: flex-end` and `min-height: 100%`.

## Technical Context

React 19, CSS Modules, Playwright. No dependency, API or data change (no research, data model or contracts needed).

## Constitution Check

I–V pass: CSS removal only, failing test first.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | Delete both declarations and their comment | Top is the default; `min-height` only served the bottom alignment |
| R2 | No script change | Opening at, and following, the newest message only acts when the thread overflows |
| R3 | Playwright test in `e2e/buddy-panel.spec.ts` | Layout exists only in a real browser |
