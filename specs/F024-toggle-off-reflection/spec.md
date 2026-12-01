# Feature Specification: Toggle off Reflection

**Feature Branch**: `feat/F024-toggle-off-reflection`

**Created**: 2026-12-01

**Status**: Draft

**Input**: User description: "Toggle off reflection feature from UI, I think it's not really working now for me as an end-user"

## Clarifications

### Session 2026-12-01

- Q: Who should Reflection be turned off for, and how? → A: Everyone, with one app-wide switch that is off by default. Code and stored reflections stay, so it can be turned back on later.
- Q: While Reflection is off, what should Buddy do with reflections? → A: Ignore them fully. Buddy can't read or change reflections, doesn't write the daily note, and leaves old reflection notes out of its context.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The app has no Reflection while it is off (Priority: P1)

Reflection (recording what really happened in a day and comparing it with the plan) doesn't work well for users today. While the app-wide switch is off, users see no trace of it: the Today page shows only the plan, with no Plan/Reflection switch, no plan-vs-reality boards, no summary strip and no Buddy note.

**Why this priority**: This is the request. A half-working feature on the main page confuses users.

**Independent Test**: With the switch off, open Today for today, a past day and a future day. No Reflection control or view appears anywhere, and planning works as before.

**Acceptance Scenarios**:

1. **Given** the switch is off, **When** the user opens Today for any date, **Then** there is no Plan/Reflection switch and the plan is shown.
2. **Given** the switch is off and a link or saved state points at the Reflection view, **When** the user opens it, **Then** the plan for that day is shown.
3. **Given** the switch is off, **When** the user browses every signed-in page, **Then** no text, button or menu item mentions Reflection.

---

### User Story 2 - Buddy leaves reflections alone while it is off (Priority: P1)

Buddy doesn't offer to record what really happened, doesn't change reflections, doesn't write the daily note, and doesn't bring up old reflection notes. It still knows which tasks were done or dropped on past days from activity history, as it does now.

**Why this priority**: If Buddy keeps talking about Reflection, the feature isn't really off.

**Independent Test**: With the switch off, ask Buddy "I skipped reading yesterday". Buddy doesn't change a reflection. It answers from the plan and activity history, or asks what the user wants changed in the plan.

**Acceptance Scenarios**:

1. **Given** the switch is off, **When** the user asks Buddy to record what really happened on a day, **Then** no reflection is created or changed, and Buddy says that reflections are not available.
2. **Given** the switch is off and the user has old reflection notes, **When** Buddy replies or runs the morning check-in, **Then** it doesn't quote or mention those notes.
3. **Given** the switch is off, **When** a day ends, **Then** no daily Buddy note is written.

---

### User Story 3 - Turning it back on restores Reflection unchanged (Priority: P3)

The owner can turn the switch back on. Reflection then works as it did before, with reflections saved earlier still there.

**Why this priority**: It keeps the option to fix and bring back Reflection later, without rebuilding it.

**Independent Test**: Save a reflection, turn the switch off, then on again. The reflection and its note are unchanged and the Reflection view is back.

**Acceptance Scenarios**:

1. **Given** reflections saved before the switch was turned off, **When** it is turned back on, **Then** they show as before.
2. **Given** the switch is on, **When** the app is used, **Then** Reflection and Buddy's reflection behaviour work exactly as before this feature.

---

### Edge Cases

- A browser tab open in the Reflection view when the switch is turned off shows the plan after its next page load. No error is shown.
- A request to read or change a reflection while the switch is off is refused with a clear "not available" response and changes nothing.
- A Buddy message sent from a tab that still thinks it is on a Reflection page is treated as coming from that day's Today page.
- Turning the switch off doesn't delete or change any stored reflection or note.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The app MUST have one app-wide Reflection switch, set by the owner in configuration (not by users). It MUST be off by default.
- **FR-002**: While the switch is off, the app MUST show no Reflection controls or views: no Plan/Reflection switch, no plan-vs-reality boards, no summary strip, no task popup for reflections, and no Buddy note.
- **FR-003**: While the switch is off, any route or saved state pointing at the Reflection view MUST show that day's plan instead.
- **FR-004**: While the switch is off, reading, creating or changing a reflection or its note MUST be refused with a "not available" response, and MUST change nothing.
- **FR-005**: While the switch is off, Buddy MUST NOT have tools to read or change reflections. It MUST NOT include reflection notes in what it knows, and MUST NOT write the daily note.
- **FR-006**: While the switch is off, Buddy MUST still use activity history (tasks done or dropped per day), the plan and goals as it does now.
- **FR-007**: Turning the switch off or on MUST NOT delete or change stored reflections or notes.
- **FR-008**: While the switch is on, Reflection and Buddy's reflection behaviour MUST work as they do before this feature.
- **FR-009**: The frontend MUST learn the switch's state from the backend, so the two always agree.

### Key Entities

- **Reflection switch**: one app-wide on/off value set by the owner. It is not a per-user setting.
- **Reflection** (existing): what really happened on a day, plus Buddy's note. Kept as-is while the switch is off.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: With the switch off, a walk through every signed-in page finds 0 Reflection controls, views or mentions.
- **SC-002**: With the switch off, in 10 scripted Buddy chats that mention what really happened, Buddy changes 0 reflections and quotes 0 old reflection notes.
- **SC-003**: Turning the switch off, then on, leaves 100% of stored reflections and notes unchanged.
- **SC-004**: With the switch on, all existing Reflection checks still pass.

## Assumptions

- The owner turns the switch on or off by changing configuration and restarting the app; no admin screen is needed.
- Dev phase with no in-flight data: no cleanup of existing reflections is needed, and they are simply kept.
- Activity history (F020) already gives Buddy and the morning check-in each day's done and dropped tasks, so they don't need reflections.
- Out of scope: fixing or redesigning Reflection, a per-user setting, and deleting Reflection code or data.
