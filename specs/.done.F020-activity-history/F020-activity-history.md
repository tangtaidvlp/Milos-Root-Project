# F020 – Activity history

**Type**: Feature
**Epic**: E002

## Summary

Record what happens to the user's plan, day by day, in the user's own time zone: tasks done, dropped, added, changed or removed, by the user or by Buddy, and days with no plan.

## Problem / Motivation

Buddy can't understand the user because nothing remembers what actually happened. Only the current state of each day is stored. A daily task doesn't know which routine item it came from, and "today" follows the server clock, not the user's.

## Users

Signed-in user. Buddy reads the result (F021, F023).

## What the user should be able to do

- Use the app as today; history is recorded without any extra step
- See "today" switch at their own local midnight, wherever the server runs

## Rules & Constraints

- A change and its history record are saved together, or neither is
- Changes by Buddy are marked as Buddy's
- Removed is not the same as dropped; a reset day is not a dropped day
- Dev phase: no backfill of past days

## Out of Scope

- A screen that shows the raw history
- Any Buddy behaviour change (F021, F023)

## How we know it works

- For any of the last 90 days the app can say which planned tasks were done and which were dropped
- A routine item skipped on 3 of the last 7 days shows exactly 3 drops

## Notes / Open Questions

Phase 1 of E002. bug-0002 and B015 are fixed after E002 (backend production v1).
