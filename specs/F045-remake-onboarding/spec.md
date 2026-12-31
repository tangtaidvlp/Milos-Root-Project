# Feature Specification: Remake onboarding with one daily routine

**Feature Branch**: `feat/F045-remake-onboarding`

**Created**: 2026-12-31

**Status**: Done

**Affected project(s)**: ui-personal-routine-manager (FE), ms-personal-routine-manager (BE)

**Input**: Owner: "Remake Onboarding. Temporarily disable Weekdays/Weekend types, use the new type 'Daily routine' for the default routine at onboarding. Follow Milos theme sketches Web 22-23-24, also for the instruction flow. Remove the 'Replay tour' button and all Weekday/Weekend switching on all screens. Update the backend to support this."

**Security impact**: None. No new endpoint or input; ownership checks are unchanged.

**Performance impact**: Slightly less work: one routine is loaded instead of two, and one lookup picks the template for every day.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - One daily routine for every day (Priority: P1)

A user has one default routine, "Daily routine". Every new day, Saturday and Sunday included, starts as a copy of it. No screen mentions a weekday or weekend routine.

**Why this priority**: The new onboarding promises "Buddy brings this back every day"; that must be true.

**Independent Test**: Give the default routine one task and open a Monday and a Saturday: both start with that task.

**Acceptance Scenarios**:

1. **Given** a routine with tasks, **When** any day is created or reset, **Then** it is a copy of the daily routine.
2. **Given** an account that still has a filled weekend routine, **When** a Saturday is created, **Then** it copies the daily routine and the stored weekend routine is untouched.
3. **Given** the Default routine page, **When** it opens, **Then** there is one board, no Weekday/Weekend switch and no "Copy Weekday to Weekend".
4. **Given** a new account, **When** it is created, **Then** it has one empty routine named "Daily Routine".
5. **Given** a chat with Buddy, **When** Buddy reads or changes the routine, **Then** it works on the daily routine and calls it that.

---

### User Story 2 - Set up in three guided steps (Priority: P1)

A new user lands on the setup screen. A blue panel says "Welcome to Milos" and lists three steps. The current step and the part of the screen it is about are bright; the rest is dimmed.

**Why this priority**: It is the first thing a new user does.

**Independent Test**: Sign up, press Next twice, add a task or tell Buddy, press "Let's go", land on Today; on a wide screen and a phone.

**Acceptance Scenarios**:

1. **Given** the setup screen opens, **When** nothing is pressed, **Then** step 1 "Set up your daily routine" and the board are bright and usable, and the rest is dimmed and can't be used.
2. **Given** step 1, **When** Next or the dimmed area is pressed, **Then** step 2 "Do everything with Buddy support" and the Buddy chat are bright; a phone shows the chat.
3. **Given** step 2, **When** Next or the dimmed area is pressed, **Then** step 3 "See how it's going" is current, nothing is dimmed and there is no Next; a phone shows the board.
4. **Given** step 3 on a wide screen, **When** step 1 or 2 is pressed, **Then** that step shows again.
   **When** "Got it" is pressed, **Then** the panel keeps the three steps as plain text, with no highlight and nothing to press; the bar on smaller screens keeps only the brand.
5. **Given** any step where "Let's go" is bright, **When** it is pressed, **Then** onboarding is finished and Today opens. If that fails, a message shows and the user stays.
6. **Given** an empty routine, **When** "Add your first task" is pressed, **Then** the task form opens at 07:00. The card is gone once there is a task.
7. **Given** no message sent yet, **When** the example "I wake up at 7:00 and work 9 to 5" is pressed, **Then** it is sent to Buddy and the example disappears.

---

### User Story 3 - No replay of the instructions (Priority: P2)

"Replay tour" is gone from the account menu and from More; the old slides and tour no longer exist.

**Why this priority**: Clean-up that follows from the new flow.

**Independent Test**: Open the account menu and the More page: no "Replay tour".

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they open the account menu or More, **Then** there is no "Replay tour".
2. **Given** the setup screen, **When** it opens, **Then** there are no slides, no tour and no "How it works".

### Edge Cases

- The user leaves before finishing: the next visit starts at step 1; tasks and chat are kept.
- The plan sweep runs while the user is still in onboarding: it skips them, so Today is copied from the finished routine.
- Windows from 761 to 1199 px: three panels don't fit, so the steps are a bar on top (as on a phone) and the board and Buddy stay side by side.
- Dark theme: not in the sketches; same layout in the app's dark colours.
- Returning user with a chat history: the history shows and the example does not.
- The routine fails to load: the error with Retry shows, not "Add your first task".

## Requirements *(mandatory)*

- **FR-001**: Every new or reset day MUST copy the daily routine, whatever the day of the week.
- **FR-002**: Sign-up MUST create one empty routine, "Daily Routine", and no weekend routine.
- **FR-003**: Stored weekend routines MUST be kept but unused, so the types can come back later.
- **FR-004**: No screen and no Buddy text MUST name or offer a weekday or weekend routine.
- **FR-005**: The setup screen MUST follow Web 22-25 from 1200 px and Phone 27-30 up to 760 px: texts, order, sizes, colours.
- **FR-006**: Dimmed parts MUST be out of reach for mouse, keyboard and screen reader; pressing them on a wide screen goes to the next step.
- **FR-007**: After a step change, focus MUST move to the new step so it is read out.
- **FR-008**: "Replay tour", "How it works", the slides and the tour MUST be removed.
- **FR-009**: The setup screen MUST meet WCAG 2.2 AA in both themes, with no sideways scroll from 320 px.

### Key Entities

- **Daily routine**: the user's one active default routine; the existing weekday routine takes this role, with its tasks.
- **Weekend routine**: stored only; nothing reads it.

## Success Criteria *(mandatory)*

- **SC-001**: Side by side with the sketches at 1600x900 and 390x844, no visible difference except shared controls that keep their current look.
- **SC-002**: A new user reaches Today in 3 presses or fewer after signing up without adding tasks (Next, Next, Let's go).
- **SC-003**: 7 of 7 days of a week start as a copy of the daily routine.
- **SC-004**: 0 accessibility violations on every step at 1440 and 390 px in both themes.
- **SC-005**: 0 mentions of a weekday or weekend routine or "Replay tour" in the app.

## Assumptions

- "New type Daily routine" is the existing daily type with a new meaning: every day instead of weekdays. No data is moved.
- "Temporarily" means the weekend data and its API stay, hidden; bringing it back is a new change.
- The page and menu entry keep the name "Default routine", as in the sketches; its board is titled "Daily routine".
- The day-of-week figures in Analytics ("Mondays go best") are about days of the week, not routine types, and stay.
- Already created days are not changed.
