# Tasks: Enable CloudWatch logs

**Input**: [spec.md](spec.md), [plan.md](plan.md), [research.md](research.md), [quickstart.md](quickstart.md)
**Repo**: all file paths are relative to `ms-personal-routine-manager/` unless stated.
**Tests**: no automated tests (deploy config only). Verification = `docker compose config` locally + quickstart checks on the live box.

**Manual / outward-facing** tasks (marked 🔒) change live AWS or the EC2 box: confirm with the user before running.

## Phase 1: Setup

- [x] T001 Create branch `chore/T006-enable-cloudwatch-logs` from `main` in `ms-personal-routine-manager/`

## Phase 2: Foundational (AWS, before any deploy)

- [x] T002 [P] Created by user 2026-12-13, verified: log groups `/routinemanager/app`, `/routinemanager/caddy`, `/routinemanager/database` with 60-day retention in `ap-southeast-1` (quickstart §1, loop). Never delete them later (research R2: missing group can hang container stop)
- [x] T003 [P] IAM write permission on `EC2-SSM-Milos`: done by user, managed policy `AllowPushLogsToCloudWatch` (`CreateLogGroup`, `CreateLogStream`, `PutLogEvents` on `log-group:*`, ap-southeast-1); verified 2026-12-13

**Checkpoint**: `aws logs describe-log-groups --log-group-name-prefix /routinemanager` → 3 groups, `retentionInDays: 60`.

## Phase 3: User Story 1 - Read prod logs without the box (P1) 🎯 MVP

**Goal**: app, caddy and database output lands in its own CloudWatch group and survives redeploy and stop/start.
**Independent test**: quickstart V1, V2, V4, V5, V6, V7.

- [x] T004 [P] [US1] Edit `docker-compose.prod.yml` exactly as in plan.md "Design": top-level `x-awslogs` anchor (`awslogs-region: ap-southeast-1`, `mode: non-blocking` with a one-line why comment) and `logging: { driver: awslogs }` on `caddy`, `app`, `database` with `awslogs-group: /routinemanager/<service>`
- [x] T005 [P] [US1] Edit `docker-compose.dev.yml`: add `logging: { driver: json-file }` to `caddy`, `app`, `database` with a one-line comment (local runs don't ship to CloudWatch)
- [x] T006 [US1] Verify locally (depends on T004, T005): `DB_PASSWORD=x GEMINI_API_KEY=x docker compose -f docker-compose.prod.yml config | grep -c 'driver: awslogs'` → `3`; `docker compose -f docker-compose.prod.yml -f docker-compose.dev.yml config | grep -c awslogs` → `0` (FR-008)
- [ ] T007 [US1] 🔒 Merge to `main`, run the CD workflow, then run quickstart V1, V2, V4–V7 (depends on T002, T006)

**Checkpoint**: US1 done when V1, V2, V4–V7 pass.

## Phase 4: User Story 2 - On-box view still works (P2)

**Goal**: `docker logs` keeps working (Docker dual logging, no code).
**Independent test**: quickstart V3.

- [ ] T008 [US2] 🔒 On the box: `docker logs --tail 20 app-app-1` (and caddy, database) → recent lines (depends on T007)

## Phase 5: Polish & Docs

- [x] T009 [P] Edit `AWS_DEPLOYMENT.md`: §6 `docker-compose.prod.yml` snippet gets the `logging` blocks; §11 Monitoring: replace the "Skip the CloudWatch agent…" bullet with a short "Logs" entry (3 groups, 60-day retention, `awslogs` non-blocking, `AllowPushLogsToCloudWatch` policy, never delete the groups) and the log-group commands from quickstart §1
- [x] T010 [P] Edit `CLAUDE.md` (BE) Deployment: "Prod stack" line notes it ships logs to CloudWatch `/routinemanager/*` and needs AWS credentials; locally use the dev override ("Prod-like locally")
- [x] T011 Opus review: `git diff main` vs spec/plan/constitution; fix critical/high/medium only, note low-impact in `AI-project-docs/bugs/low-impact.MD`
- [ ] T012 After T007 passes: update memory `local-phase-cicd-deferred.md` (logs now shipped) and root `specs/` bump/close per usual flow

## Dependencies

- T001 → T004, T005 → T006 → T011
- T002 (AWS) + T006 → T007 → T008 → T012
- T009, T010 any time after T004

## Parallel

- T004 ∥ T005 ∥ T009 ∥ T010 (different files): one Sonnet agent can do all four, verify with T006

## Strategy

MVP = Phase 3 (US1); US2 is validation only. Repo work (T004–T006, T009–T010) is one small Sonnet task; 🔒 steps need user go-ahead. No CD, systemd or box changes.
