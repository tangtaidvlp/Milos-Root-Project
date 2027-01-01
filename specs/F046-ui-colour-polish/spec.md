# Feature Specification: UI colour and layout polish

**Feature Branch**: `feat/F046-ui-colour-polish`

**Created**: 2027-01-01

**Status**: Draft

**Input**: User description: "To-do subtitle and a better Done section; bring back the task colours from before the restyle; time indicator over the tasks; category buttons solid in their own colour with bold white text; Profile spacing, plain zoom buttons, Sign out at the right of its panel; phone Circle view scrolls as one page instead of an inner list."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Lively task colours (Priority: P1)

Tasks are easy to tell apart by colour again, on the Timeline and the Circle.

**Why this priority**: The board is the main screen, and it looks lifeless today.

**Independent Test**: Open Today with tasks of several colours, one of them happening now.

**Acceptance Scenarios**:

1. **Given** a coming task, **When** the Timeline shows, **Then** it has a bar on the left in its full colour, a clearly tinted background and dark text (light in the dark theme).
2. **Given** a task happening now, **When** the Timeline or Circle shows, **Then** it is solid in its own colour, not always blue, with white text.
3. **Given** the dark theme, **When** the board shows, **Then** the same holds and all text stays readable.

---

### User Story 2 - The time indicator is always visible (Priority: P1)

**Why this priority**: The current time disappears behind the running task.

**Independent Test**: Open Today during a task.

**Acceptance Scenarios**:

1. **Given** a task happening now, **When** the Timeline shows, **Then** the orange line runs over the task across its full width.
2. **Given** the line over a task, **When** the user clicks on the line, **Then** the task reacts as if the line were not there.

---

### User Story 3 - One scroll on the phone Circle (Priority: P1)

**Why this priority**: The inner list shows two tasks at a time and is awkward to scroll.

**Independent Test**: Open the Circle on a phone with more tasks than fit.

**Acceptance Scenarios**:

1. **Given** the phone Circle, **When** the user scrolls, **Then** the usage bar, clock and full task list move together, and nothing scrolls inside them.
2. **Given** the end of the scroll, **Then** the last task is fully visible above the tools row.

---

### User Story 4 - A clearer To-do page (Priority: P2)

**Why this priority**: New users don't know what the page is for, and "Done" looks unfinished.

**Independent Test**: Open To-do with some finished to-dos and unfold Done.

**Acceptance Scenarios**:

1. **Given** the To-do page, **Then** a line under the title says to keep to-dos here, put them on the day and mark them done. Wide screens say "drag"; phones, which have no drag, say "schedule".
2. **Given** finished to-dos, **When** Done is unfolded, **Then** the rows show under the heading and the count, with green ticks.
3. **Given** an empty list, **Then** its message lines up with the page title.

---

### User Story 5 - Solid category buttons (Priority: P2)

**Why this priority**: The pale buttons don't show the category's colour.

**Independent Test**: Open Personal Setting.

**Acceptance Scenarios**:

1. **Given** the Categories section, **Then** each button is solid in its category's colour with bold white text.

---

### User Story 6 - Balanced Profile page (Priority: P3)

**Why this priority**: Looks only.

**Independent Test**: Open Profile.

**Acceptance Scenarios**:

1. **Given** the Profile page, **Then** the space between a heading and its content is the same in every section.
2. **Given** Board zoom, **Then** its buttons are just − and +, without background or border.
3. **Given** Sign out, **Then** it sits at the right edge of the content column, not of the screen.

### User Story 7 - Enter saves a lesson (Priority: P2)

**Why this priority**: Saving a short lesson shouldn't need the mouse.

**Independent Test**: Write a lesson on web and press Enter.

**Acceptance Scenarios**:

1. **Given** the lesson dialog on web, **When** the user presses Enter, **Then** the lesson is saved; Shift+Enter adds a line.
2. **Given** a phone, **When** the user presses Enter, **Then** it adds a line.

### Edge Cases

- A custom task or category colour, however light: white text on it stays readable.
- A task without a colour: neutral look.
- A 5-minute task and three tasks side by side: the bar doesn't cover the name.
- An empty Circle on a phone: usage bar and clock only.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Coming and finished tasks MUST show a left bar in the task's colour and a tint of it; coming tasks show their name and time in black (the normal light text in dark theme). Open to-dos do the same. In light theme their background is clearly tinted, not near white.
- **FR-002**: The current task MUST be solid in its own colour on the Timeline and in the Circle (arc, label, line, middle).
- **FR-003**: The time indicator MUST be drawn over tasks and MUST NOT take clicks or drags.
- **FR-004**: On phones, the Circle's usage bar, clock and task list MUST share one scroll.
- **FR-005**: The To-do page MUST explain its purpose under the title, without naming an action the device lacks.
- **FR-006**: Done MUST be a bold heading with a fold arrow beside it and the number of done to-dos under it ("1 task", "3 tasks"), without a card. Unfolded, its rows are read-only: no click, edit, menu or reopening.
- **FR-007**: Category buttons in Personal Setting MUST be solid with bold white text.
- **FR-008**: Profile MUST use even section spacing (36px), small 34×20px on/off switches (the same in every form), plain zoom buttons and a right-aligned Sign out.
- **FR-009**: Text contrast MUST stay at 4.5:1 or more in both themes.
- **FR-010**: In the lesson dialog, Enter MUST save on web (Shift+Enter adds a line) and MUST add a line on phones.
- **FR-011**: The picked part of every switch MUST be pale orange with deep orange text; the priority switch keeps the priorities' colours. On/off switches MUST be a lighter solid orange when on.
- **FR-012**: In the task and to-do dialogs, categories that aren't picked MUST have a white background (the panel colour in dark theme), with border and text in the category's colour.
- **FR-013**: Start and end times MUST be picked, not typed, in the task and schedule dialogs: in a floating 24-hour picker on computers, in the system's time picker on touch devices. Ends MUST offer 24:00 and no time at or before Starts.
- **FR-014**: At 100% zoom an hour MUST be twice as high as before (web 144px, phone 128px), and zoom MUST stop at 150%; a higher saved zoom shows as 150%.
- **FR-015**: The menu entry MUST read "To-do List" and the button on Today "To-do"; the to-do panel on Today MUST have a "Manage" button on its title row that opens the To-do list page.
- **FR-016**: Finished tasks on the Timeline MUST look clearly fainter than coming ones, with their text still at 4.5:1 or more.
- **FR-017**: Tasks on the Timeline and the Circle MUST show their time as `12:30-14:00 (1h30m)`.
- **FR-018**: Buddy's face MUST match "Buddy in the chat" in the Milos theme sketches (day and night) everywhere it shows. On web, while Buddy's panel is closed, the face in the page header MUST be mirrored, with the label "Need me?" on its left, in one pale orange box; both open Buddy.
- **FR-019**: The to-do panel on Today MUST have a very pale orange background and no border. In it, the add field MUST sit under the title, above the to-dos. Its add field and to-dos MUST be the same components as on the To-do list page: no tick circle; the title opens the edit dialog, "…" holds the same menu, where "Mark as done" finishes. One just finished MUST offer "Undo".
- **FR-020**: Task colours MUST be the backend palette: green, teal, blue, purple, pink, orange, slate. The frontend's solid fills and repeated accents MUST follow it.
- **FR-021**: Lessons MUST be listed oldest first, with black `01/01/27` dates (light in dark theme) and orange dots. The hint MUST always be the last line, slightly transparent. Saving a new lesson MUST NOT highlight it.
- **FR-022**: The date title on Today MUST read weekday, then day/month/year: `Friday, 01/01/27`.
- **FR-023**: The Timeline/Circle switch MUST be in the board's tools row, beside the tools box, not in the page header. On phones it stays at the left of that row. It shows icons only; the names are tips and screen reader names.
- **FR-024**: The 7-day charts on Analytics MUST show seven days, each with a label like `Thu 03/12`, also when a day is empty. The 30-day charts MUST show one column per day, with a date under every seventh, not weekday totals.
- **FR-025**: A hint in an input field MUST have the same font size and weight as the typed text; only its colour differs.
- **FR-026**: The middle of the Circle MUST show only the time left of the current task ("22m left"), not when it ends. Without a clock (Default routine, other days) it MUST show "10 daily tasks".
- **FR-027**: The open sidebar MUST say "Beta version" under the app name.
- **FR-028**: On web, the sign-in page MUST show the name under the logo in the logo's orange ("Mil") and the primary blue ("os"). On phones the brand bar MUST be the same blue in both themes, the logo MUST have a border, and the form MUST be vertically centred under the bar.
- **FR-029**: The current page MUST be pale blue with a dark blue icon and name, in the sidebar on web and the tab bar on phones. "Write" on Lessons MUST be black with white text.
- **FR-030**: The menu MUST read Today, To-do List, Daily Routine, Lessons, Analytics, Personal Settings, in that order. The routine page's title MUST be "Daily Routine", the sign-in greeting "Good to see you!" and the Lessons subtitle "Note your lessons".
- **FR-031**: From 1200px wide, the To-do List page's filter, add field and lists MUST be half the page panel wide (at least 480px), at the left. Below that they use the full width.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The current time can be read across every task at any time of day.
- **SC-002**: The phone Circle has one scrolling area, and every task is reachable in it.
- **SC-003**: All existing journeys and the accessibility checks pass in both themes at 1440 and 390 px.

## Assumptions

- "Before the restyle" means before E003 (F031, 2026-12-31): left bar, and the current task in its own colour.
- White on the raw category colours fails FR-009 (orange 3.0:1, grey 2.1:1), so solid fills use the app's deeper shade of the same colour; blue and purple are unchanged.
- The category choice in the task and to-do dialogs shows outlined buttons with a solid picked one; all solid would hide the choice.
- The date header and the tools row stay fixed while the Circle scrolls, as on the Timeline.
- Backend changes: the task palette, and `total` in the done to-dos page (added 2027-01-01). Tasks stored as grey or peach lose their colour; no migration. No security impact; no new requests.
