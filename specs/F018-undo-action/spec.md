# Feature Specification: Undo and redo routine changes

**Feature Branch**: `feat/F018-undo-action`

**Created**: 2026-11-29

**Status**: Draft

**Input**: Draft [F018-undo-action.md](F018-undo-action.md): users can undo their actions up to 10 times. They undo a routine update (default or daily routine) with Cmd+Z or an Undo button, and redo it with Cmd+Y or a Redo button. Why: users may make a wrong adjustment, or the app may have a bug.

## Clarifications

### Session 2026-11-29

- Q: Which routine changes should Undo/Redo cover? → A: All changes: the user's task edits (add, edit, move, resize, delete, done check), bulk actions (Clean up, Reset day, Copy Weekday to Weekend) and Buddy's changes (one Buddy reply = one step).
- Q: How long is the undo history kept? → A: Only while the app is open: it survives switching pages and dates, and a reload, closing the tab or signing out clears it. Nothing is saved on the device.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Undo and redo my own task edits (Priority: P1)

A user drags a task to the wrong time, deletes the wrong task or saves a wrong edit. They press Cmd+Z or tap Undo, and the routine goes back to how it was before that change. Redo puts the change back.

**Why this priority**: the most common mistake, and the core of the feature.

**Independent Test**: on Today, move a task and undo. After a reload the task is still at its old time, because the undo was saved. Redo puts it at the new time again.

**Acceptance Scenarios**:

1. **Given** the user moved "Gym" from 07:00 to 09:00, **When** they press Cmd+Z, **Then** "Gym" is back at 07:00, the change is saved, and a short message says what was undone.
2. **Given** the user deleted a task, **When** they tap Undo, **Then** the task is back with all its details (name, start time, duration, colour, Overlay, done state).
3. **Given** the user just undid a change, **When** they press Cmd+Y or Cmd+Shift+Z, or tap Redo, **Then** the change is applied again.
4. **Given** the user made 12 changes to one routine, **When** they keep undoing, **Then** only the last 10 changes are undone, newest first, one per press, and then Undo is disabled.
5. **Given** the user undid a change, **When** they make a new change, **Then** Redo is no longer available.
6. **Given** the user is typing in a text field (task dialog, Buddy chat), **When** they press Cmd+Z, **Then** only the text is undone and the routine does not change.

---

### User Story 2 - Undo Buddy's changes (Priority: P2)

Buddy changed the routine in a way the user doesn't want, or got it wrong. One undo reverts everything Buddy changed in that reply.

**Why this priority**: Buddy changes the routine often and can get it wrong ("the app did something wrong"). It uses the same history as Story 1.

**Independent Test**: ask Buddy to add two tasks, then undo once: both tasks are gone. Redo: both are back.

**Acceptance Scenarios**:

1. **Given** one Buddy reply added 2 tasks and moved 1, **When** the user undoes once, **Then** the 2 tasks are removed and the moved task is back at its old time.
2. **Given** the user moved a task and then Buddy changed the routine, **When** the user undoes once, **Then** only Buddy's changes are reverted and the user's move stays. A second undo reverts the move.
3. **Given** a Buddy reply that does not change the routine, **When** the reply arrives, **Then** no undo step is added.

---

### User Story 3 - Undo a bulk action (Priority: P3)

The user confirms Clean up or Reset day on Today, or Copy Weekday to Weekend on the Default routine page, and then regrets it. One undo brings the routine back as it was.

**Why this priority**: these change many tasks at once, so a mistake costs the most. They are rarer and already ask for confirmation.

**Independent Test**: on Today, clean up a day with 5 tasks and undo: all 5 tasks are back with their details.

**Acceptance Scenarios**:

1. **Given** a day with 5 tasks, 2 of them done, **When** the user runs Clean up and then undoes, **Then** all 5 tasks are back and the same 2 are done.
2. **Given** the user ran Reset day, **When** they undo, **Then** the day's plan is back as it was before the reset.
3. **Given** the user copied Weekday to Weekend, **When** they undo on the Weekend tab, **Then** the Weekend routine is back as it was before the copy.

---

### Edge Cases

- **Several routines**: each routine has its own history: each day's plan on Today, and the Weekday and Weekend routines. Undo acts only on the routine shown. Switching date or tab and coming back keeps each history.
- **One action, one step**: a drag that also pushes other tasks (Push mode), a dialog save that changes several fields, a bulk action and a Buddy reply that changes several tasks are each one step.
- **Failed change**: a change that fails to save (offline, or refused, e.g. a 4th task at the same time) adds no step.
- **Busy board**: while a change, undo or redo is saving, Undo and Redo are disabled and the shortcuts do nothing.
- **Undo can't be saved**: nothing changes (all or nothing), the user sees a message, and the step stays so they can try again.
- **Dialog open**: while a task dialog or a confirmation dialog is open, the shortcuts don't change the routine.
- **Reflection on**: Undo and Redo are unavailable. Plan changes made while reflecting still go into the plan's history and can be undone after reflection is turned off.
- **Timeline and Circle views**: both use the same history.
- **Changes made elsewhere** (another tab or device): they are not in this history. Undo reverts only the tasks its step changed and leaves every other task as it is.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Users MUST be able to undo and redo changes to the routine shown on Today (the day's plan), the Default routine page (Weekday and Weekend) and the onboarding setup screen.
- **FR-002**: These changes MUST be undoable: adding, editing (any field in the task dialog), moving, resizing and deleting a task; checking or unchecking done; Clean up, Reset day and Copy Weekday to Weekend; and Buddy's changes to the routine shown. Each user action or Buddy reply that changes the routine is one step, however many tasks it touches. A Buddy reply that changes nothing adds no step.
- **FR-003**: Each routine MUST keep up to 10 undo steps. An 11th change drops the oldest step.
- **FR-004**: Redo MUST re-apply undone steps, newest undone first. A new change to that routine MUST clear its redo steps.
- **FR-005**: Undoing a step MUST revert only the tasks that step added, changed or removed, with every detail (name, start time, duration, colour, Overlay, done state). Tasks the step did not touch stay as they are. Redo re-applies the same changes.
- **FR-006**: An undo or redo MUST be saved like any other change, so it is still in place after a reload. It MUST be all or nothing: if it can't be saved, the routine stays unchanged, the user sees a message, and the step stays in the history.
- **FR-007**: Undo and redo MUST follow the same rules as a normal edit: users can change only their own routines, and the same limits apply (e.g. at most 3 tasks at the same moment).
- **FR-008**: Keyboard shortcuts: Cmd+Z (Ctrl+Z on Windows/Linux) undoes; Cmd+Y and Cmd+Shift+Z (Ctrl+Y, Ctrl+Shift+Z) redo. They MUST NOT change the routine while the user is typing in a text field or a dialog is open; normal text undo keeps working there.
- **FR-009**: Undo and Redo buttons MUST be on the board toolbar in the Timeline and Circle views at every screen width, phones included. They are disabled when there is nothing to undo or redo, have accessible names, and work with the keyboard.
- **FR-010**: After an undo or redo, a short message MUST say what was undone or redone (e.g. "Undid: move Gym", "Undid Buddy's changes"), and screen readers MUST announce it.
- **FR-011**: While a change, undo or redo is saving, Undo and Redo MUST be disabled and the shortcuts ignored.
- **FR-012**: The history MUST exist only while the app is open: it survives moving between pages, dates and Weekday/Weekend tabs, and is cleared on reload, on closing the tab and on sign-out. It is not stored on the device or the server.
- **FR-013**: While reflection mode is on, Undo and Redo MUST be unavailable. Reflection (Reality) edits never enter the history.

### Key Entities

- **Undo step**: one user action or Buddy reply on one routine. It holds a short description (e.g. "Move Gym") and the tasks it touched, as they were before and after the change.
- **Routine history**: the undo steps (up to 10) and redo steps of one routine (a day's plan, the Weekday routine or the Weekend routine). It lives only while the app is open.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user reverses a wrong change with one key press or one tap, and the board shows the earlier state within 1 second on a normal connection.
- **SC-002**: For every covered change (add, edit, move, resize, delete, done check, Clean up, Reset day, Copy Weekday to Weekend, Buddy reply), undo followed by redo leaves the routine exactly as it was before the undo, and the undone state is still shown after a reload.
- **SC-003**: Pressing Cmd+Z or Ctrl+Z while typing in any text field never changes the routine.
- **SC-004**: Undo and Redo can be used with the keyboard alone, and on a 320px-wide screen without horizontal scrolling.

## Assumptions

- Builds on what exists: the Timeline and Circle boards, Buddy's routine chats, Clean up, Reset day, Copy Weekday to Weekend, Push mode and reflection mode. How they work does not change.
- "Up to 10 times" means 10 steps per routine, not 10 across the whole app.
- Redo also accepts Cmd+Shift+Z, the macOS standard, because some Mac browsers use Cmd+Y to open History.
- The onboarding setup screen edits the default routine on the same board, so it gets Undo/Redo too.
- There is no mockup. Undo and Redo are icon buttons in the existing board toolbar, styled like its other tools.
- Sign-out clears the history, so the next person on the same browser can't undo the previous user's changes.
- A task brought back by undo is saved as a new copy. In that day's reflection comparison it counts as a new task, as after Reset day.

### Out of scope

- Reflection (Reality board) edits.
- History that survives a reload or sign-out, or is shared across devices.
- Buddy's changes to a day or routine other than the one shown.
- Reset day or Buddy changes on a day that has no saved plan yet (a future day never opened). Adding the first task there can be undone.
- Undoing anything other than routine tasks (goals, settings, theme, zoom, chat messages).
- A list or timeline of past steps; undo and redo go one step at a time.
