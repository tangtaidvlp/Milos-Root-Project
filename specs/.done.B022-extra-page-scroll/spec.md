# Feature Specification: Extra empty space below the app

**Feature Branch**: `fix/B022-extra-page-scroll`

**Created**: 2026-12-31

**Status**: Done

**Affected project(s)**: ui-personal-routine-manager (FE only)

**Input**: Owner: "When scroll to bottom most of the app, there's an extra space to scroll, about 1 extra screen height scrollable with the app"

**Security impact**: None. **Performance impact**: None.

## Reproduction

1. Wide screen, Buddy open (the default), a conversation longer than the panel.
2. Scroll down on any page. The whole app moves up and empty space appears.

Measured at 1440x800 with 41 messages: 2,289 px of extra scroll on all 7 pages. No messages: 0 px. The space grows with the conversation.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The app stays in the window (Priority: P1)

Only the lists and panels inside the app scroll; the app itself never moves.

**Why this priority**: It shows on every page, more as the chat grows.

**Independent Test**: With a conversation taller than the window, no page can scroll beyond the window.

**Acceptance Scenarios**:

1. **Given** a long Buddy conversation on a wide screen, **When** the user scrolls to the bottom of any page, **Then** no empty space appears below the app.
2. **Given** the same conversation on a phone, **When** the Buddy card is open, **Then** only the conversation scrolls.
3. **Given** a screen reader, **When** it reads the conversation, **Then** it still says who wrote each message.

### Edge Cases

- A phone browser whose address bar shows and hides: the page is no taller than the visible area.
- Sign-in and setup screens taller than the window still scroll.

## Requirements *(mandatory)*

- **FR-001**: Signed-in pages MUST NOT scroll beyond the window, whatever the conversation length.
- **FR-002**: The conversation MUST still scroll inside its panel, and open at the newest message.
- **FR-003**: Hidden "You" / "Buddy" labels MUST stay available to screen readers.

## Success Criteria *(mandatory)*

- **SC-001**: 0 px of extra scroll on every page at 1440 and 390 px wide, with 41 messages.

## Assumptions

- Frontend styling only; no change to how the chat looks.
