# Feature Specification: Buddy chat starts at the top

**Feature Branch**: `fix/B023-chat-starts-at-top`

**Created**: 2026-12-31

**Status**: Done

**Affected project(s)**: ui-personal-routine-manager (FE only)

**Input**: Owner: "defect - buddy chat appear from bottom when there's no messages, it should appear from top first" (with screenshot)

**Security impact**: None. **Performance impact**: None.

## Reproduction

1. Sign in with an account that has no or few Buddy messages.
2. Open Buddy. The greeting sits at the bottom, next to the message field, with empty space above it.

Expected: the greeting is at the top, and the empty space is below it.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A short conversation starts at the top (Priority: P1)

A user with a new or short conversation sees it start at the top of the chat. New messages appear below the previous ones.

**Why this priority**: It is the whole defect, and the first thing a new user sees of Buddy.

**Independent Test**: Open Buddy with no history; the greeting is at the top of the conversation area.

**Acceptance Scenarios**:

1. **Given** no messages, **When** the user opens Buddy, **Then** the greeting is at the top and the empty space is below it.
2. **Given** a conversation shorter than the chat area, **When** a message is added, **Then** it appears directly below the last one and earlier messages do not move.
3. **Given** a conversation taller than the chat area, **When** the user opens Buddy, **Then** the newest message is visible at the bottom, as today.

### Edge Cases

- The conversation grows past the chat area: it starts scrolling and the newest message stays visible.
- Buddy is typing in a short conversation: the typing dots appear directly below the last message.
- Loading or error notes for earlier messages stay above the first message.

## Requirements *(mandatory)*

- **FR-001**: A conversation shorter than the chat area MUST start at the top of that area.
- **FR-002**: New messages and the typing dots MUST appear directly below the last message.
- **FR-003**: A conversation taller than the chat area MUST still open at, and follow, the newest message.
- **FR-004**: Loading earlier messages MUST still keep the reading position.
- **FR-005**: FR-001 to FR-004 MUST hold in both the wide-screen panel and the phone card.

## Success Criteria *(mandatory)*

- **SC-001**: With no history, there is no empty space above the greeting beyond the normal padding, at 1440 and 390 px wide.
- **SC-002**: With a conversation taller than the chat area, the newest message is fully visible on open, at both widths.

## Assumptions

- "No messages" also covers short conversations; the screenshot shows one with a reply.
- The message field stays at the bottom. Bubbles, colours and spacing do not change.
- This replaces the F036 choice to place a short conversation next to the message field.
