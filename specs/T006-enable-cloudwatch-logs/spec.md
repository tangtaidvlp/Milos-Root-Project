# Feature Specification: Enable CloudWatch logs

**Feature Branch**: `chore/T006-enable-cloudwatch-logs`

**Created**: 2026-12-13

**Status**: Draft

**Affected project(s)**: ms-personal-routine-manager (deploy config + AWS setup only, no app code)

**Input**: User description: "Enable cloudwatch logs"

**Why**: Prod logs exist only on the EC2 box (`docker logs`). They are lost when a container is recreated on deploy, and reading them needs an SSM session (B020 was diagnosed this way). The box is off most of the time.

**Security impact**: Logs leave the box. The instance can create and write log groups/streams (no read, no delete); nothing new is logged.

**Performance impact**: t3.micro already uses ~600 of 913 MiB. No new long-running process; log shipping must not block the app.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Read prod logs without the box (Priority: P1)

The owner opens the AWS console and reads app, proxy and database logs, including logs from before the last deploy or restart.

**Why this priority**: The whole point; today a deploy wipes the evidence of a failure.

**Independent Test**: Trigger an app error in prod, redeploy, then find the error in CloudWatch.

**Acceptance Scenarios**:

1. **Given** the app logs an error, **When** the owner opens the app's log stream, **Then** the line is there within 1 minute.
2. **Given** a deploy recreated the app container, **When** the owner looks at logs from before the deploy, **Then** they are still readable.
3. **Given** the instance was stopped and started, **When** the owner looks at logs from the previous run, **Then** they are still readable.
4. **Given** logs from the proxy and the database, **When** the owner browses, **Then** each service's logs are kept apart from the others.

---

### User Story 2 - On-box view still works (Priority: P2)

An operator on the box can still run `docker logs` as today.

**Why this priority**: Quick fallback when CloudWatch is slow or the console is unavailable.

**Independent Test**: SSM into the box, run `docker logs` on the app container → recent lines shown.

**Acceptance Scenarios**:

1. **Given** shipping is on, **When** an operator runs `docker logs` on any service, **Then** recent lines are shown.

---

### Edge Cases

- CloudWatch unreachable or credentials missing at boot: containers still start and serve; logs keep working on-box.
- Shipping is slow or throttled: the app does not slow down or hang waiting on logs.
- Log groups do not exist yet on first deploy: they exist before the first write, or are created automatically.
- Local dev (`docker-compose.yml`) and prod-like local (`docker-compose.prod.yml` + `docker-compose.dev.yml`): no AWS needed.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Prod output of app, proxy and database MUST be sent to CloudWatch Logs, one log group per service.
- **FR-002**: Logs MUST survive container recreation and instance stop/start.
- **FR-003**: Logs MUST be retained 60 days, then deleted automatically.
- **FR-004**: A failure to reach CloudWatch MUST NOT stop, crash or block any container.
- **FR-005**: `docker logs` MUST keep working on the box.
- **FR-006**: The instance role MUST only be allowed to create streams in and write to these log groups (no read, no delete, no other groups).
- **FR-007**: Shipping MUST add no long-running process to the box.
- **FR-008**: Local runs (`docker-compose.yml`, and the prod file with the dev override) MUST NOT need AWS.
- **FR-009**: `AWS_DEPLOYMENT.md` MUST describe the log groups, retention and IAM permission (replacing the "skip CloudWatch" note).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: An app error is readable in CloudWatch within 1 minute.
- **SC-002**: 100% of log lines from before a redeploy are still readable after it.
- **SC-003**: With CloudWatch blocked, the app still answers requests with no added delay.
- **SC-004**: Added AWS cost stays within the free tier (under 5 GB log ingestion per month).

## Assumptions

- Region `ap-southeast-1`, instance role `EC2-SSM-Milos` (already used by the CloudWatch agent for the memory metric).
- Ship what each service already prints; no change to log levels or log format (JSON logs, Caddy access logs are out of scope).
- No alarms, metric filters or dashboards (YAGNI; add later if needed).
- IAM and log-group setup is done by hand or a one-off script, like the existing memory-metric policy; no IaC.
- Retention of 60 days (user choice, 2026-12-13): 2 months to debug a reported issue; cost negligible at this volume.
