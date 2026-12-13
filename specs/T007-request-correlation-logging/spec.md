# Feature Specification: Request correlation logging

**Feature Branch**: `feat/T007-request-correlation-logging`

**Created**: 2026-12-13

**Status**: Draft

**Affected project(s)**: ui-personal-routine-manager (send id), ms-personal-routine-manager (accept, log, echo; logger style)

**Input**: User description: "Logging enhancement - I want to view logs through out request and services. Make client push a correlationId for each of their request. beside, use lombok @slf4j for logging rather than use logger creator"

**Why**: Prod logs (CloudWatch, T006) are a flat stream. Lines from concurrent requests mix, so one failing request (e.g. a Buddy tool error, B020) can't be followed from controller to service to AI tool.

**Security impact**: The id comes from the client, so it is untrusted input: it MUST be validated before it reaches a log line (no log injection). The id carries no user data or secrets.

**Performance impact**: Negligible: one header and one log line per request; no new queries or calls.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Follow one request through the logs (Priority: P1)

The owner has a correlation id for a request (from the browser's network tab or a log line) and filters the logs by it, seeing every line that request produced, across controller, services and Buddy tool calls, and nothing from other requests.

**Why this priority**: The whole point; it makes prod failures diagnosable.

**Independent Test**: Send a request with a known id that triggers a Buddy tool call; filter logs by the id → all its lines, and only its lines.

**Acceptance Scenarios**:

1. **Given** the client sends a request with id X, **When** the owner filters logs by X, **Then** every line logged while handling it shows X.
2. **Given** two requests run at the same time, **When** the owner filters by one id, **Then** no line from the other request appears.
3. **Given** a request that ends in an error, **When** the owner filters by its id, **Then** the error line and its stack trace are found.
4. **Given** any request completes, **When** the owner reads the logs, **Then** one summary line shows the id, the entry point (endpoint handler), method, path, status and duration.
5. **Given** a logged-in user's request, **When** the owner reads its lines, **Then** each shows the user id.

---

### User Story 2 - Client sends an id with every request (Priority: P1)

Every call the frontend makes to the backend carries a fresh correlation id, and the backend returns the id it used in the response.

**Why this priority**: Without the client id, a user-reported problem can't be matched to server logs.

**Independent Test**: Use the app; in the network tab every API request has the id header and the response echoes the same value.

**Acceptance Scenarios**:

1. **Given** the frontend calls any backend endpoint, **When** the request is sent, **Then** it carries a new unique id.
2. **Given** a request carries a valid id, **When** the response returns (success or error), **Then** it carries the same id.
3. **Given** a request carries no id or an invalid one, **When** the backend handles it, **Then** it generates its own id, uses it in logs and returns it.

---

### User Story 3 - One logger style in the backend (Priority: P3)

Backend classes that log use the same annotation-based logger; no class creates its own logger by hand.

**Why this priority**: Consistency only; no behaviour change.

**Independent Test**: Search the backend source → no hand-made logger declarations remain.

**Acceptance Scenarios**:

1. **Given** the backend source, **When** searched for hand-made logger declarations, **Then** none are found.

---

### Edge Cases

- Missing, empty, too long or invalid-character id: replaced by a server-generated id; the request is not rejected.
- Id with line breaks or control characters: never written to logs as-is.
- Work running on another thread for a request (async work, Buddy tool calls): its lines carry the request's id.
- Work not started by a request (scheduled jobs): each run gets its own id so its lines can be grouped.
- Login, refresh and public endpoints: carry the id like any other request.
- A request retried by the client after a token refresh: uses the same id as the first attempt, so the user action stays traceable.
- Browser cross-origin rules: the backend accepts the id header and the browser can read it from the response.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The frontend MUST attach a new unique correlation id to every backend request.
- **FR-002**: The backend MUST accept the client id if it is 1-64 characters of letters, digits, `-` or `_`; otherwise it MUST generate one. The request is never rejected for the id.
- **FR-003**: Every backend log line written while handling a request MUST include the request's correlation id, including lines from async work and Buddy tool calls started by it.
- **FR-004**: Every backend response, including errors, MUST return the correlation id used.
- **FR-005**: The backend MUST log one summary line per completed request at its entry point (controller), naming the handler, method, path, status and duration (no query strings, bodies or tokens).
- **FR-006**: Each scheduled job run MUST log under its own generated id.
- **FR-007**: Every log line of an authenticated request MUST include the user id (user choice, 2026-12-13: via log MDC, next to the correlation id).
- **FR-008**: No new log lines inside services (user choice, 2026-12-13). Exceptions MUST be logged with stack trace, correlation id and user id; existing exception logs are kept and gain the ids.
- **FR-009**: All backend logger declarations MUST use the annotation-based logger; hand-made logger declarations MUST be removed.
- **FR-010**: Backend `CLAUDE.md` MUST describe the correlation id header and the logger rule.

### Key Entities

- **Correlation id**: Short opaque string naming one client request (or one scheduled job run). Lives only for the request; not stored.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For any API request, filtering logs by its id returns 100% of its lines and 0 lines from other requests.
- **SC-002**: 100% of frontend API requests carry an id, and 100% of backend responses return one.
- **SC-003**: The owner can trace a reported Buddy failure to its error line in under 2 minutes, starting from the request's id.
- **SC-004**: 0 hand-made logger declarations remain in the backend.

## Assumptions

- Header name `X-Correlation-Id` (common convention); generated ids are random UUIDs.
- The id is not shown in the UI or in error messages to the user (not asked; YAGNI).
- No distributed tracing system, log aggregation change or structured (JSON) log format; plain text lines in today's format, with the id added.
- Log levels stay as today (prod: root WARN, app INFO); the summary line is INFO.
- Correlation id and user id are carried in the log MDC and shown in every line's pattern (user choice, 2026-12-13).
- Calls from the backend to Gemini do not forward the id.
