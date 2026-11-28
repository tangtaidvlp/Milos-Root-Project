# F018 – Undo action

**Type**: Feature
**Epic**: <!-- optional: E### of the parent epic -->

<!--
  Describe the feature you want in plain language, then run `/speckit-specify F###` (this file's ID),
  or `/speckit-specify` with no arguments. The command reads this file as the feature description,
  writes `spec.md` next to this file in the same `specs/F###-<slug>/` folder.
  Put mockups, screenshots and other reference files in this folder's `resources/` subfolder; Claude reads them as part of the request.
  Claude asks up to 5 questions about open decisions and records the answers under "Clarifications" in spec.md.
  Focus on WHAT and WHY. Leave HOW (tech stack, APIs, code) to `/speckit-plan`.
  Delete any section you have nothing to say about. Only "Summary" is required.
-->

## Summary

<!-- One or two sentences: what do you want to build? -->
User are allowed to undo their action up to 10 times  
## Problem / Motivation

<!-- What pain point or need does this address? Why now? -->
User may miss adjustment/Our feature got bugs

## Users

<!-- Who uses this? (e.g., signed-in user, guest, admin) -->
End user

## What the user should be able to do

<!-- Main flows, one per bullet, most important first. -->
Undo their routine update (default, daily routine) by pressing Cmd+Z or Undo button  
Redo their routine update (default, daily routine) by pressing Cmd+Y or Redo button
- 

## Rules & Constraints

<!-- Business rules, limits, validations, things that must or must not happen. -->
maximum 10 times undo
stored in local storage (or any better place)
- 

## Out of Scope

<!-- What this feature explicitly does NOT include. -->

- 

## How we know it works

<!-- Observable outcomes or acceptance examples. -->

- 

## Notes / Open Questions

<!-- Anything else: references, mockups, ideas, unknowns. -->

