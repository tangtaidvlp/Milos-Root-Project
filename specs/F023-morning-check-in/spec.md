# Feature Specification: Morning check-in

**Feature Branch**: `F023-morning-check-in`

**Created**: 2026-11-30

**Status**: Draft

**Input**: Draft [F023-morning-check-in.md](F023-morning-check-in.md), epic [E002](../E002-ai-context-enhancement/E002-ai-context-enhancement.md)

## Clarifications

### Session 2026-11-30

- Q: When should Buddy reach out first? → A: A morning check-in on the first visit of the user's local day, in-app only. Push or email notifications would be a later feature.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Buddy greets the user on the first visit of the day (Priority: P1)

The first time the user opens the app on a new local day, the Buddy panel opens with a short message from Buddy: how yesterday went (kindly naming dropped tasks), what today looks like, and one nudge toward a goal or something Buddy noticed. The user can reply in the same conversation.

**Why this priority**: "Give user attention at the start of the day when Buddy sees him" (epic summary).

**Independent Test**: Drop 2 tasks yesterday, open the app today: one check-in appears, names both tasks, mentions today's first tasks and includes one nudge.

**Acceptance Scenarios**:

1. **Given** yesterday had 2 dropped tasks and today has a plan, **When** the user first opens the app today, **Then** Buddy's check-in names the 2 tasks, gives today's first tasks, and includes one nudge.
2. **Given** the check-in has been shown, **When** the user opens the app again the same day, **Then** no second check-in appears.
3. **Given** the check-in, **When** the user replies, **Then** Buddy answers in the same conversation with the full context.

---

### User Story 2 - No plan for today (Priority: P1)

If today has no tasks, the check-in asks whether the user wants help planning, and offers to copy their routine or build a plan together.

**Why this priority**: "No planning" is one of the behaviours the epic wants Buddy to act on.

**Independent Test**: Empty today's plan, open the app on a new day: the check-in offers to plan; answering "copy my routine" fills today.

**Acceptance Scenarios**:

1. **Given** today has no tasks, **When** the check-in appears, **Then** it offers to plan and suggests copying the routine.
2. **Given** the user answers "yes, copy my routine", **When** Buddy acts, **Then** today gets the routine's tasks.

---

### User Story 3 - Turn it off (Priority: P2)

In their settings the user can turn the morning check-in off. It is on by default. Off means no check-in and the panel doesn't open by itself.

**Why this priority**: Proactive messages must be the user's choice.

**Independent Test**: Turn it off; on the next new day no check-in appears.

**Acceptance Scenarios**:

1. **Given** the check-in is off, **When** the user first opens the app on a new day, **Then** no check-in appears and the panel stays closed.

---

### User Story 4 - Back after a break (Priority: P3)

When the user returns after 2 or more days away, the check-in welcomes them back. It gives one short line about the gap instead of a list of everything missed, then today.

**Why this priority**: Avoids a wall of "missed" items, which would feel like blame.

**Independent Test**: Skip the app for 4 days, then open it: the check-in has a welcome-back line and no list of 4 days of drops.

**Acceptance Scenarios**:

1. **Given** the last visit was 4 days ago, **When** the user opens the app, **Then** the check-in welcomes them back in one line and moves on to today.

---

### Edge Cases

- A brand-new user (first day): no recap; a welcome and today only.
- The first visit of the day is in the evening: the check-in still comes, in an evening style (time of day already shapes Buddy's style).
- Two devices open at the same time: still exactly one check-in.
- Buddy can't produce the check-in (service down): no error is shown. It is tried again on the next visit the same day.
- The user's time zone changes overnight: the new local day decides "first visit of the day" (F020).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: On the user's first visit of each local day, the system MUST post one check-in message from Buddy into the user's conversation and open the Buddy panel.
- **FR-002**: There MUST be at most one check-in per user per local day, across devices and tabs.
- **FR-003**: The check-in MUST include yesterday's outcome (dropped tasks named, praise for done ones), today's plan in short, and exactly one nudge toward a goal or a noticed item. It is at most 5 sentences.
- **FR-004**: When today has no tasks, the check-in MUST offer to plan, including copying the routine.
- **FR-005**: After a gap of 2 or more days (the last visit was 2 or more days before today), the check-in MUST welcome the user back in one line and MUST NOT list the missed days.
- **FR-006**: The check-in MUST follow the user's chosen tone and Buddy's no-blame rules.
- **FR-007**: The check-in MUST be a normal message the user can reply to.
- **FR-008**: Each user MUST have a "Morning check-in" on/off setting, on by default, saved per user.
- **FR-009**: If the check-in cannot be produced, the user MUST see no error, and it MUST be tried again on the next visit that day.
- **FR-010**: Check-ins MUST NOT count toward the user's message limits.

### Key Entities

- **Check-in**: one per user per local day: date, posted or not, the message.
- **"Morning check-in" setting**: per user, on/off, default on.
- **Last visit**: the user's last visit day, used for "first visit of the day" and "back after a break".

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Over a scripted 7-day test, users with the setting on get exactly one check-in on each day they visit (7/7), and users with it off get none.
- **SC-002**: The check-in is visible within 5 seconds of opening the app on at least 95% of days.
- **SC-003**: With 2 dropped tasks yesterday, the check-in names both in 100% of scripted runs.
- **SC-004**: 0 check-ins contain a word from Buddy's blame list, across 30 scripted runs in all tones.

## Assumptions

- Needs F020 (local day, day outcomes), F021 (shared context, noticed items), F022 (one conversation and panel on every page).
- "Visit" means the user opens any signed-in page after onboarding (onboarding itself is not a visit).
- In-app only; notifications are out of scope.
