# Feature Specification: New sign-in, sign-up and email code screens

**Feature Branch**: `feat/F044-auth-screens`

**Created**: 2026-12-31

**Status**: Done

**Affected project(s)**: ui-personal-routine-manager (FE only)

**Input**: Owner: "Update the Auth UI following new design in Milos theme sketches: Web 19-20-21 + Phone 24-25-26 screens"

**Security impact**: A "show password" button; the password stays hidden by default and in memory only. No other change to sign-in rules.

**Performance impact**: None. The side panel is drawn with styles, no image to load.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Sign in and sign up on the new screens (Priority: P1)

A visitor sees one clear form with visible field names, and switches between "Welcome back" and "Create your account" with a link under the button.

**Why this priority**: The first thing every user sees.

**Independent Test**: Create an account and sign in, on a wide screen and a phone, in both themes.

**Acceptance Scenarios**:

1. **Given** a signed-out visitor, **When** the page opens, **Then** they see "Welcome back", Email, Password, "Sign in" and "Create an account".
2. **Given** the sign-in screen, **When** they choose "Create an account", **Then** they see "Create your account" with Full name, Email and Password; "Sign in" goes back.
3. **Given** a typed password, **When** they press the eye, **Then** the password shows; pressing again hides it.
4. **Given** a missing or malformed email, or no password, **When** they submit, **Then** a message under the fields says what to enter and nothing is sent.
5. **Given** the server refuses, **When** the answer arrives, **Then** its message shows in the same place and the typed values stay.

---

### User Story 2 - Enter the email code in six boxes (Priority: P1)

After sign-up, or signing in unverified, the user types or pastes the code into six boxes.

**Why this priority**: No one gets in without this step.

**Independent Test**: Sign up, read the email, type or paste the code, land on setup.

**Acceptance Scenarios**:

1. **Given** the code screen, **When** digits are typed or pasted, **Then** they fill the boxes in order and the next box is marked.
2. **Given** fewer than 6 digits, **When** they submit, **Then** they see "Enter all 6 digits." and nothing is sent.
3. **Given** "Send a new code", **When** it succeeds, **Then** the boxes empty and "We sent a new code." shows.
4. **Given** "Back to sign in", **When** pressed, **Then** the email is still filled in and the password is empty.

---

### User Story 3 - See what Milos is (Priority: P2)

On wide screens a blue panel beside the form shows a sample day and a short Buddy chat.

**Why this priority**: Explains the product; not needed to get in.

**Independent Test**: Open the page at 1600x900 and compare it with Web 19-21.

**Acceptance Scenarios**:

1. **Given** a wide screen, **When** any of the three screens opens, **Then** the panel is beside the form.
2. **Given** a phone, **When** any of the three opens, **Then** there is a blue bar with the logo and theme switch, and no panel.

### Edge Cases

- Windows from 761 to 1239 px: the form without the panel, because the sample day no longer fits beside it.
- Dark theme: not in the sketches; the same layout in the app's dark colours.
- A short window: the form scrolls and is never cut off.
- Opened from a refused sign-in: the text doesn't claim an email was just sent.

## Requirements *(mandatory)*

- **FR-001**: The three screens MUST follow Web 19-21 from 1240 px and Phone 24-26 up to 760 px: texts, order, sizes.
- **FR-002**: Every field MUST have a visible name.
- **FR-003**: Passwords MUST be hidden by default, with a named button to show or hide them.
- **FR-004**: Checks and server messages MUST show between the fields and the button, and be announced.
- **FR-005**: The code MUST accept typing, pasting with spaces, and phone autofill, and be one field for screen readers.
- **FR-006**: The sample panel MUST be skipped by screen readers except its title and subtitle.
- **FR-007**: Sign-in, sign-up, verification and theme choice MUST work as before.
- **FR-008**: All three screens MUST meet WCAG 2.2 AA in both themes, with no sideways scroll from 320 px.

## Success Criteria *(mandatory)*

- **SC-001**: Side by side with the six sketches at the same size, no visible difference except the shared theme switch and the text in the last edge case.
- **SC-002**: 0 accessibility violations at 1440 and 390 px in both themes.
- **SC-003**: The whole sign-up journey passes at both sizes.

## Assumptions

- Changed by the owner after the merge (2026-12-31): the panel is on the left and the form on the right, mirrored from Web 19-21, each half the width, with the panel shown from 1240 px. Above 760 px each form sits in a floating card under a large centred logo and name, and the links under the forms are orange (the secondary colour).
- The sample day, its date and chat are fixed text, as in the sketch.
- The shared theme switch keeps its current size (also used on other screens).
