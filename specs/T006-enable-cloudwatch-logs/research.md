# Research: Enable CloudWatch logs

## R1 Shipping mechanism
- **Decision**: Docker `awslogs` log driver, set per service.
- **Rationale**: It's built into `dockerd`, so there's no new process or memory cost (FR-007), and it gives one group per service (FR-001).
- **Alternatives**: CloudWatch agent tailing container JSON files. It's already installed but needs file paths per container ID and agent config, and uses more memory when collecting logs. Daemon-wide `awslogs` in `daemon.json` gives only one group, and its config lives outside the repo.

## R2 Not blocking on CloudWatch (FR-004)
- **Decision**: `mode: non-blocking`.
- **Rationale**: Stream creation is deferred to the first log line, so a container starts even if CloudWatch or the credentials are unavailable ([moby #36522](https://github.com/moby/moby/pull/36522)). Writes go to an in-memory buffer and are dropped when it's full ([AWS blog](https://aws.amazon.com/blogs/containers/preventing-log-loss-with-non-blocking-mode-in-the-awslogs-container-log-driver/)).
- **Risk**: If the log group is missing, container stop can deadlock in non-blocking mode ([moby #53143](https://github.com/moby/moby/issues/53143)). Mitigation: create the groups before the first deploy and never delete them.

## R3 Where the config lives (FR-008)
- **Decision**: In `docker-compose.prod.yml`; `docker-compose.dev.yml` overrides `logging` back to `json-file` (user choice B, 2026-12-13).
- **Rationale**: No CD, systemd or box change; `deploy.yml` already ships the prod file each deploy.
- **Alternatives**: AWS-only override file (needs `deploy.yml` and systemd unit changes); `daemon.json` on the box (one group only, config outside Git).
- **Limit**: running the prod file alone locally tries CloudWatch (see plan "Known limit").

## R4 Log groups, retention, IAM
- **Decision**: Groups are created by hand with 60-day retention. `awslogs-create-group` stays off (a driver-created group has no retention). IAM: the user's existing managed policy `AllowPushLogsToCloudWatch` on `EC2-SSM-Milos` covers the driver (verified 2026-12-13).
- **Credentials**: `dockerd` uses the instance role through IMDS, and runs on the host so hop limit 1 is enough. Region is set explicitly.
