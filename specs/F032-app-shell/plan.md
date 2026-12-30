# Implementation Plan: App shell

**Branch**: `feat/F032-app-shell` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

`AppShell` becomes three panels in a grid. The phone gets `TabBar` and a `/more` page instead of the slide-in sidebar. One shared `MenuButton` for small menus.

## Technical Context

Frontend only (React 19, TypeScript, CSS Modules). No new dependency, no data or API change. Tests: Vitest components, Playwright journeys.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: the overlay state, burger and launcher code are deleted, not kept beside the new ones |
| II Clean Architecture | Pass: all in `components/layout/`; pages still use `useShellContext()` and `<PageHeader>` |
| III YAGNI | Pass: `MenuButton` has three known users (account, "…" menu F033, to-do row F037) |
| IV Security | No change |
| V Performance | No change |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `MenuButton` = button with `aria-expanded` and a floating panel of ordinary buttons and links; no `role="menu"` | A disclosure needs no arrow-key code; same pattern as `ToolbarMoreMenu`, which F033 replaces with it |
| R2 | `useSidebar` keeps only `isMobile`, `isCollapsed`, `toggleCollapsed` | The rest served the slide-in sidebar |
| R3 | `PageHeader` gets the "Open Buddy" face (web, Buddy hidden) and the back arrow (phone, pages under More) from the shell context | One place for every page |
| R4 | `/more` is a route in the shell; wide screens redirect to `/today` | The back button and reload work |
| R5 | `navEntries.ts` says which entries are tabs (`isTab`) | Sidebar, tab bar and More share one list |

## Files

New: `components/MenuButton.tsx` + `.module.css` + test, `components/layout/TabBar.tsx` + css, `components/layout/MorePage.tsx` + css + test.
Changed: `AppShell.tsx/.css/.test.tsx`, `Sidebar.tsx/.test.tsx`, `useSidebar.ts`, `shellContext.ts`, `navEntries.ts`, `PageHeader.tsx`, `ThemeControl.tsx`, `BuddyPanel.tsx/.module.css/.test.tsx`, `App.tsx`, `App.css`, e2e helpers, `components/layout/CLAUDE.md`, `components/CLAUDE.md`, `buddy-chat/CLAUDE.md`, `walkthrough/CLAUDE.md`.
