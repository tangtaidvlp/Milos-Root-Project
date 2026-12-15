# Feature Specification: Ahead Planning

**Feature Branch**: `feat/F028-ahead-planning`

**Created**: 2026-12-15

**Status**: Draft

**Input**: User description: "Allow ahead planning - We can have user to plan for their future days (has limit, 7 future dates, configurable), at the moment, we have a cronjob to spawn daily routine for user, but I want user could actively create their plan in the future date - How? When user inspect new day, UI will have a button in the middle of the screen to init that day, when reach limit, tell user we've reached limit of future days planning. For the Timeline chart/Radial 24h chart, if the selected date is future date, the UI should show blank space and the button to init day as I said above."

## Clarifications

### Session 2026-12-15

- Q: Window or count limit? → A: Window: only today+1..today+N can be planned.
- Q: Who sets N? → A: App owner, one config setting for all users.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Start a future day's plan (Priority: P1)

The user browses to a future day that has no plan yet. The board (Timeline or Radial 24h) is blank, with a "Plan this day" button in its middle. Pressing it creates that day's plan from the user's default routine (weekday or weekend, as today's plan is made), and the board shows the tasks, ready to edit.

**Why this priority**: This is the feature. Today a plan only appears when its day arrives.

**Independent Test**: Open tomorrow (no plan). The board is blank with the button. Press it. Tomorrow shows the default-routine tasks; reload keeps them.

**Acceptance Scenarios**:

1. **Given** a future day within the limit with no plan, **When** the user opens it in either board view, **Then** the board shows no tasks and a centred "Plan this day" button.
2. **Given** that state, **When** the user presses the button, **Then** the day's plan is created from the default routine and shown.
3. **Given** a future day that already has a plan, **When** the user opens it, **Then** the plan is shown as usual, with no button.
4. **Given** a future day was planned ahead, **When** that day becomes today, **Then** the daily job keeps the user's plan and does not create a second one.

---

### User Story 2 - Limit on how far ahead (Priority: P1)

The user can only plan a set number of days ahead (default 7). Past the limit, the blank board shows a message that the future-planning limit has been reached instead of the button.

**Why this priority**: The limit is part of the request; without it the feature is unbounded.

**Independent Test**: With limit 7, open today+7: button shown. Open today+8: limit message, no button. A direct request to create today+8 is refused.

**Acceptance Scenarios**:

1. **Given** a future day past the limit, **When** the user opens it, **Then** the board is blank and shows "You've reached the limit of future days planning" with no button.
2. **Given** a future day past the limit, **When** any request (app or Buddy) tries to create its plan, **Then** it is refused and nothing is saved.
3. **Given** the owner changes the limit, **When** the app restarts, **Then** the new limit applies to both the button and the server check.

---

### Edge Cases

- The user's default routine is empty: the planned day exists with no tasks; the board shows the normal empty planned day, not the button.
- Double press or two tabs: only one plan is created for the day.
- The selected day crosses midnight while open: "today", "future" and "past the limit" are re-evaluated (today+8 can become today+7 and show the button).
- "Today" follows the user's time zone, as elsewhere in the app.
- The limit is lowered after days were planned: existing planned days stay and remain editable; only new plans are blocked.
- Plan creation fails (network/server): an error is shown on the board, nothing changes, and the button stays usable.
- On a future day with no plan, Add task and Reset day are not available until the day is planned.
- Today and past days behave as now (today is auto-created; past days are unchanged by this feature).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: For a future day with no plan, both the Timeline and the Radial 24h board MUST show no tasks and, in the board's centre, either the "Plan this day" button (within the limit) or the limit message (past the limit).
- **FR-002**: Pressing "Plan this day" MUST create the day's plan from the user's default routine, using the same weekday/weekend rule as the daily job, and show it.
- **FR-003**: The system MUST refuse to create a plan for a day more than N days after the user's today, on every path that can create a future plan (app and Buddy). N defaults to 7. The limit is a window: only today+1..today+N can be planned.
- **FR-004**: N MUST be one app-wide setting in configuration, set by the app owner and the same for all users.
- **FR-005**: The app MUST know N so the button vs. limit message matches the server's rule.
- **FR-006**: On a future day with no plan, adding tasks and Reset day MUST NOT be available; after planning, the day is fully editable like today.
- **FR-007**: Creating a plan for a day that already has one MUST return the existing plan unchanged (no duplicate, no overwrite).
- **FR-008**: The daily job MUST keep creating today's plan as now and MUST skip days already planned ahead.
- **FR-009**: Viewing a future day MUST NOT create its plan; only the button (or another explicit action) does.

### Key Entities

- **Day plan**: the user's tasks for one date (existing). New: may be created ahead, up to the limit.
- **Future-planning limit (N)**: number of days ahead a plan may be created; default 7.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can plan any day within the limit in one press, and see its tasks within 2 seconds.
- **SC-002**: 100% of attempts to create a plan past the limit are refused, from both the app and Buddy.
- **SC-003**: No day ever has two plans after ahead planning plus the daily job.
- **SC-004**: Opening a future day never creates data unless the user presses the button.

## Assumptions

- "Plan this day" copies the default routine, like the daily job; there is no "start blank" option.
- Past days with no plan keep today's behaviour; this feature only changes future days.
- Limit message text is final wording to be confirmed in review; it must state the limit was reached.
- Security: plan creation stays scoped to the signed-in user; the limit is enforced server-side, not only in the UI.
- Performance: one extra check per plan creation; no new list or query patterns.
