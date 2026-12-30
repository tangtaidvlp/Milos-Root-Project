# E003 – Milos theme

**Type**: Epic | **Created**: 2026-12-31 | **Status**: Built and merged; waiting for the owner (APPROVALS)

## Summary

Restyle the whole app, and adjust its features, to match the "Milos theme sketches" canvas.

**Sources, in order of authority**

1. [`milos-design-rules.md`](../../milos-design-rules.md) (repo root): wins when a screen differs.
2. The [canvas](https://claude.ai/artifact/F1DpYvn6HnCPLHWWBSZb9p) (private): 18 web and 23 phone boards. Newer than the rules file for Circle, To-do, Lessons, Personal setting and Analytics.
3. The app as it is today: anything neither source mentions stays.

Progress: [HANDOVER.md](HANDOVER.md). Waiting for the owner: [APPROVALS.md](APPROVALS.md).

## Features

One branch, worktree, review and merge each, in this order.

| # | Feature | What it gives | Boards | Needs |
|---|---|---|---|---|
| 1 | F031 theme-foundation | Tokens for both themes, font, shared buttons, switches, fields, icons, length format | Colours, Icons | none |
| 2 | F032 app-shell | Three floating panels, sidebar and rail; phone tab bar and More page | Web 1, 4; Phone 1, 13 | F031 |
| 3 | F033 today-header-tools | Date row, usage bar, one tools box, "…" menu | Web 1, 3; Phone 1, 4 | F032 |
| 4 | F034 timeline-tasks | Hour grid, task cards, time indicator, pinch zoom | Web 1, 5; Phone 1, 5 | F033 |
| 5 | F035 task-form | Add/edit dialog, shared form dialog shell | Web 2; Phone 2, 3 | F034 |
| 6 | F036 buddy-chat | Messenger-style chat, phone card | Web 1, 5; Phone 8, 9 | F032 |
| 7 | F037 todo | To-do panel and page | Web 1, 8; Phone 10–12 | F035 |
| 8 | F038 setting-lessons | Personal setting and Lessons pages | Web 9–13; Phone 14–18 | F035 |
| 9 | F039 circle | Circle view | Web 6, 7; Phone 6, 7 | F034 |
| 10 | F040 analytics | Analytics page | Web 14–18; Phone 19–23 | F031 |
| 11 | F041 sign-in-onboarding | Sign-in, onboarding, intro slides, tour | none (rules only) | F036 |
| 12 | F042 remaining-pages | Default routine, Profile, Reflection; delete dead CSS; accessibility pass | none (rules only) | all |

## Feature conflicts and decisions

The design leaves out or changes something the app has. Decided without asking, as requested.

| # | Conflict | Decision | Why |
|---|---|---|---|
| D1 | No Add task button (rules §6, §7) | Remove the button and the phone "+". Tap an empty slot to add. "Add a task" is also in the "…" menu | A slot tap can't be seen, can't be done by keyboard, and fails on a full day. The menu fixes that without a new button |
| D2 | Phone has no zoom buttons, only pinch (§7) | Add pinch. Zoom out/in also sits in the phone "…" card | [WCAG 2.5.1](https://www.w3.org/WAI/WCAG22/Understanding/pointer-gestures.html) (level A) needs a one-finger way |
| D3 | The task form has no notes (§12) | Remove the field. Notes already stored are sent back unchanged on save | Follows the rule without losing data |
| D4 | Now/Next footer removed (§6) | Remove. "Now" is the blue task with the time left | Same information, already on the board |
| D5 | To-do page shows no views, search, filter, sort, edit or schedule | Row "…" menu: priority, Schedule, Edit, Delete. One quiet "Filter" button opens views, search, category and sort | F030 shipped these days ago; Todoist and TickTick keep them behind a menu too |
| D6 | Burger menu vs phone tab bar | Tab bar; the rest under More | [NN/g](https://www.nngroup.com/articles/hamburger-menus/): hidden navigation is used less and slows people down |
| D7 | Sketch has no date picker or routine name | Clicking the date still opens the picker. The routine name goes | The picker is the only quick way to a far date; it adds nothing to the screen |
| D8 | Hearts in the chat need data the backend doesn't send | Time labels, thumbs-up, smile, grouping and typing dots now. No heart | A made-up reaction would be dishonest; see APPROVALS A1 |
| D9 | Analytics sketch shows figures the API doesn't have | Build what the API can answer. Leave out the rest | No invented figures; see APPROVALS |
| D10 | Dark theme only has task colours (§15) | Derive dark values with the same roles, checked for contrast | The app already ships a dark theme, so it can't break |
| D11 | Light task colours come from the backend and already match §2 | No backend change | Same values |
| D12 | Task cards show only name and time (§8). Today they also show category, a to-do mark and a ✕ | Remove all three from the card. The task's dialog has the category, the to-do link and Delete | Same abilities, one place; F030 FR-016's mark is replaced by the link |
| D13 | Lessons board says "Buddy can see them too" | Leave that sentence out | Buddy doesn't read lessons yet; see APPROVALS A7 |

## Rules for every feature

- Frontend only, unless a spec says otherwise. No new dependency.
- Colours only through tokens. Text contrast 4.5:1, except what §2 allows.
- Web and phone in the same feature. Works at 320px, by keyboard, and in both themes.
- Replaced CSS is deleted in the same change (`App.css` shrinks as features land).
- Done = build, lint, unit tests and the touched e2e journeys pass, screenshots compared with the boards, and Opus review has no critical, high or medium finding.
- Merges to FE `main` carry `[skip ci]`: no deployment for now.

## Out of scope

- Deployment, backend redesign, removing Reflection.
- Copying the canvas into git: the repos are public and the canvas is private.
