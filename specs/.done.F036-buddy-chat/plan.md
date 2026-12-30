# Implementation Plan: Buddy chat

**Branch**: `feat/F036-buddy-chat` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

`BuddyChat` keeps its data logic. Its thread and composer move to `ChatThread` and `ChatComposer` with CSS modules. The phone panel becomes the shared floating card, kept mounted.

## Technical Context

Frontend only. No new dependency, API or data change: the history already sends `createdAt`.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: `.ob-buddy-*`, `.ob-message*`, `.ob-typing*` leave `App.css`; `--color-ai-*` tokens go |
| II Clean Architecture | Pass: inside `features/buddy-chat` |
| III YAGNI | Pass: no reaction model |
| IV Security | Model output still goes through `ReactMarkdown`, no raw HTML |
| V Performance | Grouping is one pass over the loaded messages |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | Pure `groupMessages(items, now)` returns time labels and bubbles with first/last flags | Testable; the view only draws |
| R2 | `ChatItem` gets `sentAt`: from `createdAt` for stored ones, now for live ones | Time labels for both |
| R3 | A message that is only 👍 draws the large thumb | No new message type |
| R4 | Phone: `<dialog>` stays in the page and is opened and closed with `showModal()`/`close()` | FR-003: closing must not unmount the chat |
| R5 | One `BuddyFace` status by local hour, `isBuddyAsleep(hour)` | Used in the header, thread, tab bar |
