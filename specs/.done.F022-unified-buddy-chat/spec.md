# Feature Specification: Unified Buddy chat

**Feature Branch**: `F022-unified-buddy-chat`

**Created**: 2026-11-30

**Status**: Draft

**Input**: Draft [F022-unified-buddy-chat.md](F022-unified-buddy-chat.md), epic [E002](../E002-ai-context-enhancement/E002-ai-context-enhancement.md)

## Clarifications

### Session 2026-11-30

- Q: Which actions can Buddy take in the unified chat? → A: All actions, from any page. The rule "Reflection can't change the plan" is dropped.
- Q: What happens to the old per-page chat histories? → A: Ignore them; they are removed. Dev phase, no in-flight data.
- Q: Where does the chat live? → A: One panel available on every page.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - One conversation, everywhere (Priority: P1)

The user opens Buddy from any page and sees the same conversation. The panel stays open, and keeps its scroll position and any unsent text, while the user moves between pages.

**Why this priority**: The core of the request: chats should be unified, not split by feature.

**Independent Test**: Send a message on Today, go to Reflection, open the panel: the message and Buddy's reply are there.

**Acceptance Scenarios**:

1. **Given** a message sent on Today, **When** the user opens the panel on Personal Target, **Then** the same conversation shows.
2. **Given** the panel is open with unsent text, **When** the user moves to another page, **Then** the panel stays open with the text kept.

---

### User Story 2 - Buddy knows the page in view (Priority: P1)

Each message tells Buddy which page and which day or routine the user is looking at. Buddy uses it as the default target ("move gym to 7" on Monday's Today page changes Monday). When the target is unclear, Buddy asks one short question instead of guessing.

**Why this priority**: One conversation across pages only works if Buddy knows where the user is.

**Independent Test**: On the Today page for Friday, "add yoga at 18:00" adds it to Friday. On the Reflection page, "I actually ran 20 minutes" changes that day's reflection.

**Acceptance Scenarios**:

1. **Given** Today shows Friday, **When** the user says "add yoga at 18:00", **Then** yoga is added to Friday.
2. **Given** the Reflection page for Tuesday, **When** the user says "I skipped reading", **Then** Tuesday's reflection changes, not the plan.
3. **Given** the Personal Target page, **When** the user says "move it to later" with nothing to refer to, **Then** Buddy asks which task and day.

---

### User Story 3 - Any action from any page (Priority: P1)

From any page Buddy can change the default routine, any allowed day's tasks, a day's reflection, and propose goals. Buddy confirms what it changed. When the change is on the page in view, the page shows it without a reload.

**Why this priority**: Removes "go to another page to do that".

**Independent Test**: On Personal Target, ask Buddy to add a weekday routine task; then open Default routine: the task is there.

**Acceptance Scenarios**:

1. **Given** the Reflection page, **When** the user asks to move tomorrow's gym to 7:00, **Then** tomorrow's plan changes and Buddy confirms it.
2. **Given** Today shows today, **When** Buddy adds a task to today, **Then** it appears on the board without a reload.
3. **Given** a request to add a task to a past day, **When** Buddy handles it, **Then** past-day rules apply as today, and Buddy explains.
4. **Given** a goal request, **When** Buddy handles it, **Then** it only proposes the goal; the user confirms on screen.

---

### User Story 4 - Nothing is lost when a reply fails (Priority: P2)

If Buddy changes data but cannot finish its reply, the user is told what was changed, and Buddy remembers it in later messages.

**Why this priority**: Today the user sees "Buddy is unavailable" although tasks changed, and Buddy forgets it.

**Independent Test**: Force the reply to fail after a task was added: the user sees which task was added, and asking "what did you just do?" gets the right answer.

**Acceptance Scenarios**:

1. **Given** Buddy added a task and then failed to reply, **When** the user sees the result, **Then** the message says what was added.

---

### Edge Cases

- A very long conversation: older messages are summarised; Buddy still knows its recent changes (F021).
- Two tabs open: both show the same conversation; messages sent in the other tab appear after a page reload at the latest.
- Signed out with the panel open: the panel closes and the conversation is not shown to the next user on the device.
- Rate limit reached: the user sees when they can send again, as today.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Each user MUST have exactly one Buddy conversation.
- **FR-002**: A Buddy panel MUST be available on every signed-in page. Opening it, its scroll position, and unsent text MUST survive moving between pages.
- **FR-003**: Each message MUST tell Buddy the page and the day or routine in view. Buddy MUST use it as the default target and ask when the target is unclear.
- **FR-004**: Buddy MUST be able to do every action the per-page chats can do today, from any page. Past-day rules MUST stay as they are. Goals MUST only be proposed and confirmed by the user.
- **FR-005**: After Buddy changes data shown on the current page, the page MUST show the change without a reload.
- **FR-006**: If Buddy changed data but its reply fails, the user MUST be told what changed. The changes MUST stay known to Buddy (F021).
- **FR-007**: Older messages MUST load on scroll, as today.
- **FR-008**: The four per-page chats and their stored histories MUST be removed.
- **FR-009**: Buddy's written reflection note MUST stay on the Reflection page, outside the conversation.
- **FR-010**: The same per-user message limits MUST apply to the single conversation.
- **FR-011**: The panel MUST be fully usable by keyboard and screen reader (WCAG 2.2 AA): focus moves into the panel on open and back on close, and new replies are announced.

### Key Entities

- **Buddy conversation**: one per user: messages, summary of older messages.
- **Message**: who wrote it, text, time, and the page and day or routine in view when it was sent.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A request started on Today is finished on Reflection without repeating any context, in 100% of a scripted 5-case test.
- **SC-002**: In 20 scripted multi-page requests, Buddy changes the right day or routine in at least 19, and asks instead of guessing in every unclear case.
- **SC-003**: A task Buddy adds to the day in view appears on screen within 2 seconds of Buddy's reply.
- **SC-004**: 0 per-page chat entry points remain in the app.
- **SC-005**: An automated accessibility check of the panel reports 0 WCAG 2.2 AA violations.

## Assumptions

- Needs F021 (shared context, Buddy acts only for the signed-in user, records of Buddy's own changes).
- Dev phase: old chats are deleted without migration.
- The panel starts closed after a full page reload.
- Removing the "Reflection can't change the plan" rule is the owner's decision (2026-11-30).
