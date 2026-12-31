# Feature Specification: Security hardening (audit findings 1–5)

**Feature Branch**: `fix/B021-security-hardening`

**Created**: 2026-12-13

**Status**: Draft

**Affected project(s)**: ms-personal-routine-manager (BE only)

**Input**: Ponytail audit, 5 findings: cross-user access on legacy routine/task endpoints; sign-out doesn't revoke the session; sign-up accepts empty fields; no limit on sign-in/sign-up (bypasses the Buddy cost cap); signing key regenerated each start. Order: 1 first, then 2–4.

**Security impact**: Closes cross-user read/write of routines, makes sign-out real, blocks junk accounts, password guessing and Buddy-quota farming. No new data exposed.

**Performance impact**: One owner lookup per legacy edit request; in-memory counters per IP. Negligible.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - My routines are only mine (Priority: P1)

A signed-in user can read and change only their own routines and tasks. Another user who knows or guesses an id gets refused.

**Why this priority**: Today one leaked id gives a stranger full read/write of someone's plans (critical).

**Independent Test**: Sign in as B, call each routine/task endpoint with A's user, routine or task id → refused; A's data unchanged.

**Acceptance Scenarios**:

1. **Given** user A has a daily task, **When** user B updates, deletes or adds to it by id, **Then** B is refused as forbidden and A's task is unchanged.
2. **Given** user A has a daily plan and default routines, **When** B loads, creates or edits them via A's user id or routine id, **Then** B is refused as forbidden.
3. **Given** a routine or task id that does not exist, **When** any user calls an endpoint with it, **Then** the answer is not-found, not a server error.
4. **Given** a user edits their own tasks and routines, **When** they use the app as today, **Then** everything works unchanged.

---

### User Story 2 - Signing out really signs me out (Priority: P2)

When a user signs out, their long-lived session is ended on the server, not just in the browser.

**Why this priority**: Today a copied session key stays valid 7 days after sign-out, and stored sessions grow forever.

**Independent Test**: Sign in, sign out, then try to renew the session with the old key → refused.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they sign out, **Then** that session can no longer be renewed.
2. **Given** a user signed in on two devices, **When** they sign out on one, **Then** the other device stays signed in.
3. **Given** expired sessions in storage, **When** the daily cleanup runs, **Then** they are removed.
4. **Given** sign-out with no session key present, **When** the request is made, **Then** it still succeeds.

---

### User Story 3 - Sign-up rejects bad input (Priority: P2)

Sign-up refuses a missing or malformed email and a missing, empty or short password with a clear client error.

**Why this priority**: Today it creates accounts that can never sign in, or crashes with a server error, on a public endpoint.

**Independent Test**: Submit sign-up with each bad field → client error, no account created.

**Acceptance Scenarios**:

1. **Given** a sign-up with missing, blank or malformed email, **When** submitted, **Then** it is refused as a bad request and no account is created.
2. **Given** a sign-up with missing, blank or shorter-than-8-character password, **When** submitted, **Then** it is refused as a bad request.
3. **Given** a valid email and an 8+ character password, **When** submitted, **Then** the account is created as today.

---

### User Story 4 - Abuse of sign-in, sign-up and Buddy is capped (Priority: P2)

One client address cannot make unlimited sign-in attempts or sign-ups, and total Buddy use across all users has a daily ceiling.

**Why this priority**: Unlimited password guessing, and unlimited accounts each with their own Buddy quota run up the AI bill.

**Independent Test**: From one address, exceed the sign-in limit → "too many requests"; exceed the global Buddy daily cap → Buddy refuses for everyone until the next day.

**Acceptance Scenarios**:

1. **Given** one address made 10 sign-in attempts in 15 minutes, **When** it tries again, **Then** it gets "too many requests" with a short message.
2. **Given** one address created 5 accounts today, **When** it tries a 6th, **Then** it gets "too many requests".
3. **Given** the global Buddy daily cap is reached, **When** any user asks Buddy, **Then** they get the existing "limit reached" message and no AI call is made.
4. **Given** normal use under the limits, **When** users sign in, sign up and chat, **Then** nothing changes.

---

### User Story 5 - Sessions survive a redeploy (Priority: P3)

The key that signs access tokens comes from a configured secret, so a redeploy does not invalidate tokens and future multi-instance runs can share them.

**Why this priority**: Fine today (silent refresh hides it); required by the backend's own rules and blocks rolling deploys.

**Independent Test**: Issue a token, restart the app with the same secret, use the token → accepted.

**Acceptance Scenarios**:

1. **Given** a configured signing secret, **When** the app restarts, **Then** tokens issued before the restart are still valid.
2. **Given** the secret is missing or too short, **When** the app starts in prod, **Then** it fails to start with a clear message.

### Edge Cases

- Adding a task, or creating or replacing a routine, with an existing id in the body → a new row is made; the existing one is unchanged.
- Legacy batch edits mixing own and foreign task ids → whole request refused, nothing changed.
- Sign-out after the session already expired → succeeds, no error.
- Rate-limited client behind the reverse proxy → limit is keyed on the real client address, not the proxy's.
- Rate limits and counters reset on app restart (in memory, one instance) — accepted.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Every routine/task endpoint MUST check the caller owns the user, routine or task it names; otherwise forbidden. Covers the 11 unguarded endpoints in `DailyRoutineController` and `DefaultRoutineController`.
- **FR-012**: Creating tasks or routines MUST ignore ids sent in the body, so the rows are always new (found 2026-12-31: such requests failed with a server error).
- **FR-002**: An unknown routine or task id MUST return not-found, never a server error. Deleting a task that is already gone succeeds, as today (a stale board may delete twice; SC-007).
- **FR-003**: A component test MUST prove user B editing A's task is refused and A's data is unchanged.
- **FR-004**: Sign-out MUST end the current session on the server; other sessions of the same user stay valid.
- **FR-005**: The session cookie MUST reach both the renew and the sign-out requests (and nothing else outside auth).
- **FR-006**: The daily cleanup MUST delete expired sessions.
- **FR-007**: Unused sign-out code (unused service method, commented-out block) MUST be deleted.
- **FR-008**: Sign-up MUST require a well-formed email (done in F043) and a non-blank password of at least 8 characters; violations return bad request in the standard error body.
- **FR-009**: Password checks (sign-in, email verification and new-code requests together) MUST be limited to 10 attempts per client address per 15 minutes; sign-up to 5 per client address per day. Over the limit → too many requests.
- **FR-010**: Buddy MUST have a global daily call cap across all users (default 500), checked with the existing per-user cap.
- **FR-011**: The access-token signing key MUST come from a configured secret; prod MUST fail to start without a valid one.

### Key Entities

- **Session (refresh token)**: long-lived sign-in key per device; has owner and expiry. Now deleted on sign-out and when expired.
- **Rate-limit counter**: in-memory count per client address (sign-in, sign-up) and one global count (Buddy).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 0 of the 11 legacy endpoints accept a request for another user's data (each covered by a test).
- **SC-002**: A session key used after sign-out is refused 100% of the time.
- **SC-003**: 0 accounts created with a missing/blank email or a password under 8 characters; 0 server errors from sign-up input.
- **SC-004**: The 11th sign-in attempt within 15 minutes from one address is refused.
- **SC-005**: Total Buddy calls per day never exceed the global cap.
- **SC-006**: A token issued before a restart is accepted after it.
- **SC-007**: Existing backend suite stays green; the frontend works with no change.

## Assumptions

- Fix by guarding the legacy endpoints (BE only). The leaner option (move FE single edits to `task-changes`, delete legacy endpoints) is out of scope: it needs FE changes in two features.
- Limits are guesses for a handful-to-dozens of users: sign-in 10/15 min/IP, sign-up 5/day/IP, Buddy 500/day global; set in config next to the existing Buddy limit.
- One backend instance: in-memory counters are enough (same as `AiRateLimiter`). Reset on restart is accepted.
- Client address comes from the proxy's forwarded headers (prod already honours them).
- Cookies set before the path change still renew until they expire (≤7 days) but are not revoked by sign-out; accepted (dev phase).
- Prod needs a new `JWT_SECRET` (≥32 bytes) in its secret store before deploy; existing access tokens become invalid once, users recover via refresh.
- Sign-out identifies the session from its cookie; no access token required.
- Out of scope: password strength beyond length, account lockout, CAPTCHA, changing how email verification works (F043).
