# Feature Specification: Self Lessons

**Feature Branch**: `feat/F029-self-lessons`

**Created**: 2026-12-18

**Status**: Draft

**Input**: User description: "I want to add a new page that leave user input their lesson about themself during using the app, LLM not yet access to these data (the new page should be listed as a section on the left sidebar) - User just CRUD their lessons, limit at 100 lessons (configurable)"

## Clarifications

### Session 2026-12-18

- Q: What does one lesson contain? → A: Text only (one field, ≤1000 chars) plus created date.
- Q: Who changes the lesson cap? → A: One app setting for all users (default 100); restart applies it.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Keep my lessons (Priority: P1)

A user opens "Lessons" from the left sidebar and writes down what they learned about themselves while using the app ("I lose focus after 9 PM", "Morning runs only happen if I sleep before 11"). They can add, read, edit and delete lessons at any time.

**Why this priority**: It is the whole feature.

**Independent Test**: Add, edit and delete lessons on the page, sign in on another device, and check the same lessons are there.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they look at the sidebar, **Then** a "Lessons" entry is listed and opens the Lessons page.
2. **Given** a user with no lessons, **When** they open the page, **Then** they see a short explanation and an "Add lesson" action.
3. **Given** a user under the limit, **When** they add a lesson with text, **Then** it is saved and shown at the top of the list, after reload and on another device.
4. **Given** a saved lesson, **When** the user edits it and saves, **Then** the new text is shown.
5. **Given** a saved lesson, **When** the user deletes it and confirms, **Then** it is removed. Cancelling keeps it.
6. **Given** empty or whitespace-only text, **When** the user saves, **Then** the save is refused with a clear message.

---

### User Story 2 - Lesson limit (Priority: P1)

The number of lessons per user is capped (default 100). The cap is a setting the operator can change without a code change.

**Why this priority**: Keeps data bounded; explicitly requested.

**Independent Test**: With the cap set to 2, add 2 lessons, check a 3rd is refused and "Add lesson" is unavailable; delete one and check adding works again.

**Acceptance Scenarios**:

1. **Given** a user at the cap, **When** they view the page, **Then** "Add lesson" is unavailable and the page states the cap.
2. **Given** a user at the cap, **When** a create request reaches the system anyway, **Then** it is refused with a message that states the cap.
3. **Given** the operator changes the cap, **When** the app restarts, **Then** the new cap applies to the page and to saves.
4. **Given** the cap is lowered below a user's current count, **When** they open the page, **Then** existing lessons are kept and shown; only new ones are refused until they are under the cap.

---

### Edge Cases

- Text over the length limit is refused with a message that states the limit.
- Two tabs adding at the cap at the same time: the user never ends up over the cap.
- Editing or deleting a lesson already deleted elsewhere: the user is told it no longer exists and the list refreshes.
- Deleting the last lesson shows the empty state again.
- Lesson text is shown as plain text (no markup is rendered).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The left sidebar MUST list a "Lessons" entry that opens the Lessons page for signed-in users.
- **FR-002**: Users MUST be able to create, view, edit and delete lessons. A lesson is one text field, required, up to 1000 characters; leading and trailing spaces are ignored.
- **FR-003**: Lessons MUST be saved to the user's account, listed newest first, and be the same on every device.
- **FR-004**: Each lesson MUST show when it was created.
- **FR-005**: The system MUST refuse a new lesson when the user is at the cap. The cap defaults to 100 and MUST be changeable by configuration without a code change.
- **FR-006**: The page MUST show the user's count against the cap (e.g. "12 / 100").
- **FR-007**: Deleting a lesson MUST ask for confirmation.
- **FR-008**: Only the owner MUST be able to see or change their lessons.
- **FR-009**: Buddy (the AI) MUST NOT read or receive lessons in this feature.
- **FR-010**: The page MUST work by keyboard alone, have labelled fields, meet contrast in both themes, and fit from phone width to desktop.

### Key Entities

- **Lesson**: belongs to one user. Has a text and created/updated times. At most `cap` per user.

### Security & Performance Notice

- **Security**: New user data; all access scoped to the signed-in owner, text validated server-side and rendered as plain text. Not sent to Buddy.
- **Performance**: One list per user, bounded by the cap (≤100 by default), so no pagination needed.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can add their first lesson in under 30 seconds from opening the page.
- **SC-002**: 100% of attempts to add a lesson above the cap are refused.
- **SC-003**: Lessons saved on one device are shown on another device after sign-in, every time.
- **SC-004**: No lesson text appears in any Buddy request.

## Assumptions

- No mockup; the page follows the existing card style (as Personal Setting) and sits in the sidebar.
- "Configurable" means an operator/app setting, not a per-user setting.
- A lesson is free text only. No title, tags, search, sorting options, linking to tasks or days.
- Out of scope: Buddy reading or suggesting lessons (later feature), export, import.
