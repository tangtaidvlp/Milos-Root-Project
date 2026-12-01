# F022 – Unified Buddy chat

**Type**: Feature
**Epic**: E002

## Summary

Replace the four per-page chats with one Buddy conversation in one panel that is available on every page. Buddy knows the page in view and can take every action from any page.

## Problem / Motivation

Talking to Buddy is split by page: what the user says on Today is unknown on Reflection, and some actions are only possible on some pages.

## Users

Signed-in user.

## What the user should be able to do

- Open Buddy from any page and continue the same conversation
- Ask for any change (routine, any day, reflection, goal proposal) from any page
- See the page update when Buddy changes what's on it

## Rules & Constraints

- Past-day rules and goal confirmation stay as today
- Old per-page chats are removed (dev phase, no in-flight data)

## Out of Scope

- Buddy's written reflection note stays on the Reflection page
- Proactive messages (F023)

## How we know it works

- A request started on Today can be finished on Reflection without repeating context

## Notes / Open Questions

Phase 3 of E002. Needs F021.
