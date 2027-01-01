# Feature Specification: Forgot password

**Feature Branch**: `feat/F047-forgot-password`

**Created**: 2027-01-01

**Status**: Implemented

**Input**: User description: "Forgot password: user submits a request, a reset session is stored (5 minutes), a code is emailed, the right code gives a key, the user moves to the reset page and sends the new password with the key; if it matches, the password changes. Follow the market standard."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Reset a forgotten password (Priority: P1)

A user who can't sign in asks for a reset, enters the code from the email, chooses a new password and signs in with it.

**Why this priority**: Without it a forgotten password means a lost account.

**Independent Test**: Register, sign out, reset through the sign-in screen, sign in with the new password.

**Acceptance Scenarios**:

1. **Given** the sign-in screen, **When** the user opens "Forgot your password?" and sends their email, **Then** a 6-digit code is emailed and the code step opens.
2. **Given** the code step, **When** the right code is entered within 5 minutes, **Then** the new-password step opens.
3. **Given** the new-password step, **When** a valid password is sent within 5 minutes, **Then** it replaces the old one and the sign-in form opens with the email filled in and a success message.
4. **Given** a changed password, **When** the user signs in, **Then** the new password works and the old one doesn't.

---

### User Story 2 - Nobody else can use the reset (Priority: P1)

A stranger can't take over an account, or use the reset form to learn who has one.

**Why this priority**: A reset bypasses the password, so a weak one is an open door.

**Independent Test**: Try unknown emails, wrong, old and reused codes and keys; compare the answers.

**Acceptance Scenarios**:

1. **Given** an email without an account, **When** a reset is requested or a code tried, **Then** the answer is the same as for an email with one.
2. **Given** a code, **When** it was entered wrongly 5 times, used, replaced or is over 5 minutes old, **Then** it is refused.
3. **Given** a key, **When** it was used, is over 5 minutes old or belongs to another account, **Then** the password stays as it was.
4. **Given** other signed-in devices, **When** the password is reset, **Then** they are signed out.
5. **Given** a reset password, **When** it is saved, **Then** the owner gets an email saying so.

### Edge Cases

- New code within a minute of the last, or an 11th in 24 hours: nothing is sent and the answer doesn't change.
- New password too short or too long: refused with the sign-up message; the key still works.
- Page reloaded mid-way: the user starts again.
- Account whose email was never verified: the reset verifies it, since the code proves the address.
- Email can't be delivered: the answer doesn't change; the user can ask again after a minute.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The sign-in form MUST offer "Forgot your password?".
- **FR-002**: A request MUST create one reset per user with a 6-digit code that works for 5 minutes, replacing any earlier code.
- **FR-003**: The request's answer MUST NOT show whether the email has an account.
- **FR-004**: At most 1 code a minute and 10 in 24 hours MUST be sent per user (sign-up codes: same limits, counted apart). The screen MUST count down the minute before a new code can be asked for.
- **FR-005**: A code MUST stop working after one use or 5 wrong tries.
- **FR-006**: The right code MUST give a random single-use key that works for 5 minutes, for that user only.
- **FR-007**: A new password MUST be accepted only with that key and MUST follow the sign-up password rules. The user MUST type it twice, and both MUST match.
- **FR-008**: A reset MUST end all of the user's sessions and email them that the password changed. It MUST NOT sign them in.
- **FR-009**: Codes and keys MUST be stored hashed and never appear in logs, URLs or browser storage.
- **FR-010**: Reset calls from one network address MUST be limited to 10 in 15 minutes, counted apart from sign-ins.

### Key Entities

- **Password reset**: one per user; the current code, its expiry, wrong tries and send counts, and the current key with its expiry.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user with access to their inbox resets the password in under 2 minutes.
- **SC-002**: The answer to a request is identical for known and unknown emails.
- **SC-003**: No expired, used, replaced or foreign code or key changes a password.
- **SC-004**: After a reset no earlier session can be renewed.

## Assumptions

- The 5 minutes apply to each step: the code, then the key.
- Signed-in devices lose access within 15 minutes, when their current access runs out.
- Sign-up already tells whether an email is taken, so response times aren't equalised.
- Someone who knows an address can use up its 10 codes for the day; signing in still works.
- Changing the password while signed in is out of scope.
- Email sending from F043 is reused.
