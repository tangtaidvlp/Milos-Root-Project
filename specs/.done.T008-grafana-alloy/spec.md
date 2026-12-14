# Feature Specification: Integrate Grafana Alloy

**Feature Branch**: `chore/T008-grafana-alloy`

**Created**: 2026-12-13

**Status**: Draft

**Affected project(s)**: ms-personal-routine-manager (deploy config, compose files, metrics exposure; no business logic)

**Input**: User description: "Integrate Grafana Alloy"

**Why**: CloudWatch (T006) keeps raw logs, but there is no way to see how the app and box behave over time (memory, request rate, errors, latency) or to search logs together with those numbers. Local dev has no observability at all.

**Security impact**: Logs and metrics leave the box to Grafana Cloud. The Grafana Cloud token is a new secret: stored like the other prod secrets, never committed or logged. Metrics stay internal (not reachable from the internet). No new user data is logged.

**Performance impact**: t3.micro uses ~600 of 913 MiB. Alloy is a new long-running process; it MUST fit in the remaining memory with headroom and never slow the app.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See prod logs and metrics in Grafana (Priority: P1)

The owner opens Grafana Cloud and sees prod app, proxy and database logs, plus app and host metrics (memory, CPU, request rate, error rate, latency), on one timeline.

**Why this priority**: The main value: spot and explain prod problems without SSM or the AWS console.

**Independent Test**: Send some prod requests, including one that errors; in Grafana Cloud find the error log line and see the request/error count move.

**Acceptance Scenarios**:

1. **Given** the app logs a line in prod, **When** the owner searches Grafana logs for it, **Then** it is there within 1 minute, labelled by service.
2. **Given** prod traffic, **When** the owner opens app metrics, **Then** request rate, error rate, latency and JVM memory are shown.
3. **Given** the box is running, **When** the owner opens host metrics, **Then** box memory and CPU are shown.

---

### User Story 2 - Same view locally (Priority: P2)

A developer starts the local stack and gets a local Grafana with the same logs and metrics, without any cloud account.

**Why this priority**: Debug and tune dashboards/queries locally before prod.

**Independent Test**: Start local stack with observability on; open local Grafana; see app logs and metrics.

**Acceptance Scenarios**:

1. **Given** the local stack is started with observability, **When** the developer opens local Grafana, **Then** app logs and metrics are shown.
2. **Given** the local stack is started without observability, **When** the app runs, **Then** nothing extra starts and nothing else changes.

---

### User Story 3 - CloudWatch keeps working (Priority: P2)

CloudWatch logs (T006) and `docker logs` work exactly as before.

**Why this priority**: The two pipelines are independent; adding one must not break the other.

**Independent Test**: After deploy, an app error appears both in CloudWatch and in Grafana Cloud; `docker logs` shows it on the box.

**Acceptance Scenarios**:

1. **Given** Alloy is deployed, **When** the app logs a line, **Then** it appears in CloudWatch, Grafana Cloud and `docker logs`.

---

### Edge Cases

- Grafana Cloud unreachable or token wrong: app, proxy and database keep running and serving; CloudWatch keeps receiving logs.
- Alloy crashes or is stopped: no other container is affected; it restarts on its own.
- Alloy grows in memory: it is capped so it cannot starve the app or database.
- Metrics endpoint: never reachable from the internet (proxy already blocks it).
- Grafana Cloud free-tier limits reached: data is dropped, nothing on the box breaks.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: In prod, Alloy MUST ship app, proxy and database logs to Grafana Cloud, labelled by service.
- **FR-002**: In prod, Alloy MUST ship app metrics (request rate, error rate, latency, JVM memory) and host metrics (memory, CPU, disk) to Grafana Cloud.
- **FR-003**: Locally, an opt-in stack MUST provide Alloy plus a local log store, metric store and Grafana, with no cloud account needed.
- **FR-004**: The default local run (`docker-compose.yml`) MUST be unchanged unless observability is opted in.
- **FR-005**: CloudWatch shipping and `docker logs` MUST keep working unchanged.
- **FR-006**: Failure of Alloy or Grafana Cloud MUST NOT stop, crash or slow any other container.
- **FR-007**: Alloy MUST have a hard memory cap that keeps the box's total use within its memory.
- **FR-008**: The Grafana Cloud credentials MUST be provided as prod secrets (not committed), and their absence MUST NOT break deploy.
- **FR-009**: App metrics MUST be reachable only inside the box's network.
- **FR-010**: `AWS_DEPLOYMENT.md` and the BE `CLAUDE.md` MUST describe the Alloy setup, required secrets and how to run the local stack.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A prod log line is searchable in Grafana Cloud within 1 minute.
- **SC-002**: Prod app and host metrics are visible with at most 1 minute delay.
- **SC-003**: With Grafana Cloud blocked, the app still answers requests with no added delay, and CloudWatch still gets logs.
- **SC-004**: Box memory use stays under 90% with Alloy running under normal load.
- **SC-005**: Added cost is zero (stays within Grafana Cloud free tier).
- **SC-006**: A developer gets local Grafana with logs and metrics using one documented command.

## Assumptions

- Destinations (user choice, 2026-12-13): Grafana Cloud free tier for prod; self-hosted local stack for dev. Self-hosting on the t3.micro is out (no memory).
- Signals (user choice): logs + metrics. Traces are out of scope.
- Independent of T006 (user choice): both CloudWatch and Grafana run in prod.
- Grafana Cloud retention is the free-tier default (14 days); long-term logs stay in CloudWatch (60 days).
- No custom dashboards or alerts beyond what comes for free (YAGNI; add later). T007 correlation ids become searchable in Grafana for free once shipped.
- Grafana Cloud stack already exists (user, 2026-12-13); the owner creates the write-only token by hand; no IaC. Endpoints and token go in `/opt/app/.env` like the other prod secrets.
- Host metrics go to both (user choice): the CloudWatch agent memory metric stays; Alloy also sends host metrics to Grafana.
