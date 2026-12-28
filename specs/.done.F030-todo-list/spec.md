# Feature Specification: To-do List

**Feature Branch**: `feat/F030-todo-list`

**Created**: 2026-12-28

**Status**: Draft

**Input**: User description: "Add Todo list feature where I can manage my TODO tasks, so we could know what to do and when to drag them into our timeline board, I hope we could bring all standards TODO Task Application feature into this feature, Please have a think and look up some standard todo application on the market now"

## Clarifications

### Session 2026-12-28

- Q: What does a to-do need? → A: Only a title, and it can be marked done. Every other field is optional.
- Q: Which bigger extras are in v1? → A: Buddy can do anything on the to-do list. Not chosen: repeating to-dos, reminders, smart quick-add.
- Q: What happens to a to-do dropped on the timeline? → A: It stays linked: it shows as scheduled, ticking either one ticks the other, and removing the block makes it unscheduled again.
- Q: Where does it live? → A: A "To-do" page in the sidebar, plus a collapsible panel beside the Today board.

## Market Check

Looked at Todoist, TickTick, Microsoft To Do, Things 3 and Structured (help pages and 2026 reviews).

| Common feature | Seen in | This feature |
|---|---|---|
| Undated tasks beside the calendar, dragged in | Todoist, TickTick, Structured | Yes |
| Due date, priority or star | Todoist, TickTick, Microsoft To Do | Yes, optional |
| Checklist steps | All five (as steps, sub-tasks or checklists) | Yes, optional |
| Today / Upcoming views | Todoist, TickTick, Things | Yes |
| Lists or projects | Todoist, TickTick, Microsoft To Do, Things | Yes, through existing task categories |
| Repeating tasks, reminders, typed shortcuts | Most | No (see Clarifications) |

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Keep a to-do list (Priority: P1)

The user opens "To-do" from the sidebar, types a title and presses Enter. The to-do is saved. They can tick it done, reopen it, edit it or delete it.

**Why this priority**: Nothing else works without the list.

**Independent Test**: Add three to-dos by title only, tick one, edit one, delete one, reload, and check the list on another device.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they look at the sidebar, **Then** a "To-do" entry is listed and opens the page.
2. **Given** the page, **When** the user types a title and presses Enter, **Then** the to-do is saved with no other input and the field is ready for the next one.
3. **Given** an open to-do, **When** the user ticks it, **Then** it leaves the open list and appears under Done. Unticking it reopens it.
4. **Given** a to-do, **When** the user deletes it and confirms, **Then** it is removed. Cancelling keeps it.
5. **Given** an empty or whitespace-only title, **When** the user saves, **Then** the save is refused with a clear message.

---

### User Story 2 - Put a to-do on the timeline (Priority: P1)

On Today, the user opens the to-do panel beside the board and drags a to-do to a time. A block appears there, linked to the to-do.

**Why this priority**: This is the reason for the feature: deciding *when* to do things.

**Independent Test**: Drag a to-do to 14:00, tick the block, and check the to-do is done. Repeat, remove the block, and check the to-do is unscheduled.

**Acceptance Scenarios**:

1. **Given** an open to-do in the panel, **When** the user drops it at 14:00, **Then** a block with its title, category and estimated duration (30 minutes if none) starts at 14:00, and the to-do shows its scheduled day and time.
2. **Given** a linked pair, **When** the user ticks or unticks either one, **Then** the other changes to match.
3. **Given** a linked pair, **When** the block is moved, **Then** the to-do shows the new time.
4. **Given** a linked pair, **When** the block is removed by any means (delete, Reset day, undoing the drop), **Then** the to-do stays and is unscheduled.
5. **Given** a linked block whose time has passed unticked, **When** the user looks at either one, **Then** both show as not done, and the to-do can be scheduled again.
6. **Given** a user who can't or doesn't want to drag, **When** they choose "Schedule" on a to-do and pick a day and time, **Then** the result is the same as a drop.
7. **Given** a time that already holds the maximum number of tasks, **When** the user drops a to-do there, **Then** it is refused with the board's usual message and the to-do is unchanged.

---

### User Story 3 - Add details and find what matters (Priority: P2)

The user may add notes, a due date, a priority, checklist steps, an estimated duration and a category. Views, search and sort help them decide what to do next.

**Why this priority**: Useful once the list grows; the list works without it.

**Independent Test**: Create to-dos due yesterday, today and next week plus one undated; check each view, then search and sort.

**Acceptance Scenarios**:

1. **Given** a to-do, **When** the user sets or clears any optional field, **Then** the change is saved; no optional field is ever required.
2. **Given** a to-do with steps, **When** some are ticked, **Then** the list shows progress (e.g. "2/5"). Ticking all steps does not complete the to-do.
3. **Given** to-dos with different dates, **When** the user switches views, **Then** each view shows what FR-007 defines.
4. **Given** a search text or category filter, **When** it is applied in an open view, **Then** only matching to-dos are shown.

---

### User Story 4 - Buddy manages the list (Priority: P2)

The user asks Buddy from any page: "add buy milk", "what's overdue?", "put the report at 3 PM", "mark laundry done". Buddy does it.

**Why this priority**: Explicitly requested, but needs stories 1–3 first.

**Independent Test**: Through chat, add, list, edit, schedule, unschedule, tick and delete a to-do; check the page after each reply without reloading.

**Acceptance Scenarios**:

1. **Given** any page, **When** the user asks Buddy to do something they could do to a to-do themselves, **Then** Buddy does it under the same rules and limits, and open views update.
2. **Given** a request to delete to-dos, **When** Buddy handles it, **Then** Buddy shows which ones and nothing is deleted until the user confirms in the app.
3. **Given** a request that matches several to-dos or none, **When** Buddy handles it, **Then** Buddy asks which one, or says none was found, and changes nothing.

---

### Edge Cases

- Rescheduling a scheduled to-do moves it: today's or a future block is replaced; a past block stays in that day's history as not done.
- Deleting a to-do that has a block: the block stays as an ordinary task that keeps its done or not-done state. The confirmation says so.
- Undoing a block's deletion, or a Reset day, restores the link, unless the to-do was deleted or rescheduled since. Then the block returns as an ordinary task.
- Past days can't be scheduled. A future day must already be planned (F028); otherwise the user is told to plan it first.
- Deleting a category leaves its to-dos uncategorised.
- The to-do was changed or deleted elsewhere: the user is told and the list refreshes.
- A failed save keeps what the user typed and shows an error; a failed drop leaves the board and to-do as they were.
- "Today" and "overdue" follow the user's time zone and update at midnight.

## Requirements *(mandatory)*

### Functional Requirements

**List**

- **FR-001**: The sidebar MUST list a "To-do" entry that opens the To-do page.
- **FR-002**: Users MUST be able to create, view, edit, tick, untick and delete to-dos. Deleting asks for confirmation.
- **FR-003**: Title is the only required field (up to 255 characters, surrounding spaces ignored).
- **FR-004**: Optional fields are: notes (up to 1000 characters), due date (day only), priority (High, Medium, Low), estimated duration (1 minute to 24 hours), one existing task category, and up to 50 checklist steps (up to 255 characters each).
- **FR-005**: Users MUST be able to add, edit, tick, reorder and delete steps. Steps and the to-do are completed separately.
- **FR-006**: A user can have at most 500 open to-dos. Adding or reopening one past that is refused with a message that states the limit.

**Finding**

- **FR-007**: The page MUST offer these views:
  - **All**: every open to-do.
  - **Today**: open, and due today, overdue or scheduled today.
  - **Upcoming**: open, and due or scheduled after today.
  - **Overdue**: open, and due before today.
  - **Done**: completed, newest first, loaded in parts.
- **FR-008**: In the open views, users MUST be able to search titles and notes, filter by category, and sort by due date (default, undated last), priority, created date or title.

**Scheduling**

- **FR-009**: Today MUST have a collapsible panel listing open to-dos, unscheduled first, with quick add and tick. It remembers whether it is open on that device.
- **FR-010**: Users MUST be able to drag a to-do from the panel onto the Timeline board. The drop shows the target time while dragging and follows the board's existing time-step and overlap rules.
- **FR-011**: A "Schedule" action (day and time) MUST give the same result without dragging, from the page and the panel. It is also how to schedule in the Circle view and on phones.
- **FR-012**: A to-do has at most one linked block, and a block at most one to-do. Scheduling again moves the link.
- **FR-013**: Done state MUST always match between a linked block and its to-do, whichever side changes it, including Buddy and Undo/Redo.
- **FR-014**: A linked block MUST NOT count as done just because its time has passed, on the board, in history or in analytics. It counts only when ticked. Ordinary tasks keep today's behaviour.
- **FR-015**: Title, category and duration are copied to the block when scheduled. Later edits on one side do not change the other.
- **FR-016**: Linked blocks MUST be marked on the Timeline, and their task dialog (both board views) MUST open the to-do. Scheduling is one step in the board's Undo/Redo.

**Buddy**

- **FR-017**: Buddy MUST be able to read, add, edit, tick, untick, delete, schedule and unschedule the signed-in user's to-dos, including all optional fields and steps, under the same validation as the user.
- **FR-018**: To-dos deleted through Buddy MUST be confirmed by the user in the app first, as when deleting by hand (FR-002).
- **FR-019**: Buddy's changes MUST appear in open views without a reload.

**General**

- **FR-020**: Only the owner can see or change their to-dos. They are the same on every device.
- **FR-021**: The page and panel MUST work by keyboard alone, have labelled controls, meet contrast in both themes and fit from phone width to desktop.

### Key Entities

- **To-do**: belongs to one user. Title, done state and time completed, created time, the optional fields in FR-004, and at most one linked block.
- **Checklist step**: belongs to one to-do. Text, done state, position.
- **Day task (block)**: existing. New: may be linked to one to-do.
- **Task category**: existing, reused as is.

### Security & Performance Notice

- **Security**: New user data, limited to its owner, validated on the server and shown as plain text. To-do text is sent to the AI provider when Buddy uses it, and is treated as data, never as instructions.
- **Performance**: Open to-dos are capped at 500 and Done loads in parts. Buddy looks to-dos up when needed instead of receiving the whole list with every message.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can add a to-do in under 5 seconds with only a title.
- **SC-002**: A user can put an existing to-do on today's timeline in under 10 seconds, by drag or by "Schedule".
- **SC-003**: Done state matches between a to-do and its block in 100% of tested paths (list, board, Buddy, undo, redo).
- **SC-004**: No to-do is ever marked done without an explicit action by the user or Buddy.
- **SC-005**: With 500 open to-dos, switching view, searching and sorting show results in under 1 second.
- **SC-006**: Every action available on a to-do in the app can also be done through Buddy.

## Assumptions

- Categories act as lists, so there is no separate list or project concept.
- To-dos are planned on real days only, not on the Default routine boards.
- Text limits, the 500 cap and the 30-minute default are chosen defaults (30 minutes matches Todoist).
- Undo/Redo covers board changes only, not edits made on the To-do page.
- Depends on: Today board, Undo (F018), categories (F026), ahead planning (F028), Buddy chat (F022).
- Out of scope: repeating to-dos, reminders, typed shortcuts, manual ordering of to-dos, tags, attachments, sharing, import/export, external calendar sync.
