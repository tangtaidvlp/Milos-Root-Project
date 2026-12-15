# Implementation Plan: Enable CloudWatch logs

**Branch**: `chore/T006-enable-cloudwatch-logs` (BE repo) | **Date**: 2026-12-13 | **Spec**: [spec.md](spec.md)

## Summary

Send prod container output to CloudWatch with Docker's built-in `awslogs` log driver in `non-blocking` mode. The config goes in `docker-compose.prod.yml`; `docker-compose.dev.yml` switches it back to local logs for prod-like local runs. No CD or systemd change. The three log groups are created once by hand; IAM is already in place.

## Technical Context

**Language/Version**: n/a (deploy config only)
**Primary Dependencies**: Docker Engine `awslogs` driver (already installed, AL2023 Docker 25+), Compose plugin
**Storage**: CloudWatch Logs groups `/routinemanager/{app,caddy,database}`, 60-day retention
**Testing**: Manual checks on the live box ([quickstart.md](quickstart.md)); `docker compose config` to check the YAML
**Target Platform**: EC2 t3.micro `i-054b5339fc03349f2`, ap-southeast-1, role `EC2-SSM-Milos`
**Constraints**: No new process (~600/913 MiB used); a CloudWatch outage must not block containers; local runs need no AWS
**Scale/Scope**: 3 containers, well under 5 GB/month

**Security impact**: Role `EC2-SSM-Milos` already has managed policy `AllowPushLogsToCloudWatch` (`logs:CreateLogGroup`, `CreateLogStream`, `PutLogEvents` on all groups in the region; no read, no delete). Nothing new is logged.
**Performance impact**: The logging driver runs inside `dockerd` and buffers up to 1 MB per container (the default). If the buffer fills, log lines are dropped and the app is not blocked.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: small edits to two compose files and docs |
| II Clean Architecture | Pass: no app code changes |
| III Simplicity | Pass: uses a platform feature (Docker driver), no agent config and no new dependency. The new infra piece is justified below |
| IV Security Notice | Stated above. Least-privilege IAM; no secrets in logs (existing BE rule) |
| V Performance Notice | Stated above |
| Docs | `AWS_DEPLOYMENT.md` and BE `CLAUDE.md` deploy line updated in the same commit |

Post-design re-check: Pass.

## Design

**`docker-compose.prod.yml`** (add):

```yaml
x-awslogs: &awslogs
  awslogs-region: ap-southeast-1
  mode: non-blocking   # stream is created lazily, so containers start even if CloudWatch is down

services:
  caddy:
    logging: { driver: awslogs, options: { <<: *awslogs, awslogs-group: /routinemanager/caddy } }
  app:
    logging: { driver: awslogs, options: { <<: *awslogs, awslogs-group: /routinemanager/app } }
  database:
    logging: { driver: awslogs, options: { <<: *awslogs, awslogs-group: /routinemanager/database } }
```

**`docker-compose.dev.yml`** (add to each of `caddy`, `app`, `database`): `logging: { driver: json-file }`. A different driver replaces the base options, so no awslogs options leak in.

Stream name: the container ID (the default), so each container run gets its own stream and old streams are kept. Docker's dual logging (on by default since 20.10) keeps `docker logs` working (FR-005).

**Edits**

| File | Change |
|---|---|
| `docker-compose.prod.yml` | `x-awslogs` anchor + `logging` per service |
| `docker-compose.dev.yml` | `logging: { driver: json-file }` per service |
| `AWS_DEPLOYMENT.md` | §6 compose snippet gets the `logging` blocks; §11 Monitoring replaces "skip the agent" with log groups, retention, IAM policy and the one-off commands |
| BE `CLAUDE.md` | Deployment: prod stack ships logs to CloudWatch `/routinemanager/*`; running the prod file alone locally needs AWS credentials, use the dev override |

Unchanged: `deploy.yml` (already ships `docker-compose.prod.yml` on every deploy), `scripts/ec2-setup.sh`, the systemd unit, Dockerfile, CI.

**One-off AWS setup (by hand, before the first deploy)**: create the 3 groups and set 60-day retention (IAM already in place). Commands are in [quickstart.md](quickstart.md).

**Known limit**: `docker compose -f docker-compose.prod.yml up` alone on a laptop (the `API_DOMAIN=localhost` path) tries CloudWatch; containers still start (non-blocking), but logs don't ship and the daemon retries. Use the dev override locally.

## Project Structure

```text
specs/T006-enable-cloudwatch-logs/
├── spec.md, plan.md, research.md, quickstart.md
ms-personal-routine-manager/
├── docker-compose.prod.yml       # edit
├── docker-compose.dev.yml        # edit
├── AWS_DEPLOYMENT.md             # edit
└── CLAUDE.md                     # edit
```

No `data-model.md` or `contracts/`: no data entities and no external interface.

## Complexity Tracking

| Addition | Why needed | Simpler alternative rejected because |
|---|---|---|
| CloudWatch log groups (new AWS resource) | FR-001/002: logs must outlive containers and the box | On-box `docker logs` is lost on recreate, which is today's problem |
