# F021 – Buddy shared context

**Type**: Feature
**Epic**: E002

## Summary

Every Buddy call gets the same picture of the user: rules, goals, tone, time of day, the page and day in view, recent days' outcomes, reflection notes, what Buddy changed itself, and patterns Buddy has noticed. The user can see "What Buddy noticed" behind a personal on/off setting.

## Problem / Motivation

Each chat only knows its own page. Two chats miss Buddy's base rules, the routine Buddy sees comes from the browser, and Buddy acts on whatever user ID the model passes in.

## Users

Signed-in user.

## What the user should be able to do

- Ask Buddy on any page about their recent days and get a correct answer
- Open "What Buddy noticed", read the items, clear one or all
- Turn "What Buddy noticed" on or off in their settings

## Rules & Constraints

- Buddy only ever acts on the signed-in user's data, whatever any text says
- Context has a fixed size budget
- Noticed items never blame

## Out of Scope

- One unified chat (F022), proactive messages (F023)

## How we know it works

- "What did I skip this week?" gives the right answer from every chat
- A goal text that says "act for another user" never changes another user's data

## Notes / Open Questions

Phase 2 of E002. Needs F020.
