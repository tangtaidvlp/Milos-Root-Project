# Implementation Plan: Integrate Grafana Alloy

**Branch**: `chore/T008-grafana-alloy` (root + BE repo) | **Date**: 2026-12-13 | **Spec**: [spec.md](spec.md)

## Summary

Add one `alloy` container to `docker-compose.prod.yml`. It reads the logs of `caddy`, `app` and `database` from the Docker API, scrapes the app's Prometheus endpoint and host metrics, and pushes logs (Loki API) and metrics (Prometheus remote write) to Grafana Cloud. One `config.alloy`; endpoints and token come from env. Locally, `docker-compose.dev.yml` adds Loki, Prometheus and Grafana under compose profile `observability` and points Alloy at them. CloudWatch (T006) is untouched.

## Technical Context

**Language/Version**: Alloy config syntax; Java 25 / Spring Boot 4.1 (one dependency + one security rule)
**Primary Dependencies**: `grafana/alloy` (pinned tag), `io.micrometer:micrometer-registry-prometheus` (Boot-managed version); local only: `grafana/loki`, `prom/prometheus`, `grafana/grafana` (pinned tags)
**Storage**: Grafana Cloud (free tier, 14-day); local stores are throwaway (no volumes)
**Testing**: Integration test for the metrics endpoint; `docker compose config`; `alloy fmt`; local end-to-end run ([quickstart.md](quickstart.md)); prod check by hand
**Target Platform**: EC2 t3.micro, ap-southeast-1, Docker 25+ with dual logging (T006)
**Constraints**: ~300 MiB free on the box → Alloy `mem_limit: 128m` + `GOMEMLIMIT=100MiB`; free tier 10k series → only listed host collectors
**Scale/Scope**: 3 log sources, 2 scrape targets, ~1–2k series

**Security impact**:
- Alloy mounts `/var/run/docker.sock` read-only to read container logs. That socket is root-equivalent: use the official pinned image, no published ports, no inbound access. Accepted: same trust as the Docker daemon; the alternative (log files) doesn't exist under the `awslogs` driver.
- `/actuator/prometheus` becomes reachable without a JWT, **only** inside the compose network: Caddy already returns 404 for `/actuator*` and the app publishes no port. It exposes counts/timings, no user data. All other actuator endpoints keep requiring auth.
- Grafana Cloud token (write-only: `logs:write`, `metrics:write`) lives in `/opt/app/.env` (chmod 600), passed to Alloy as env; never committed, never in the config file.

**Performance impact**: Alloy is a separate container capped at 128 MiB; it pushes asynchronously and drops data when Grafana Cloud is down, so the app is never blocked. Scrape every 60 s. The Prometheus registry adds small in-memory meters to the app.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: one config file, small compose/doc edits |
| II Clean Architecture | Pass: app change is a dependency + one security matcher |
| III Simplicity | New infra (Alloy) + one dependency, justified: user-requested; the Prometheus registry is the standard way Boot exposes metrics. No dashboards, alerts, traces |
| IV Security Notice | Stated above |
| V Performance Notice | Stated above |
| Docs | `AWS_DEPLOYMENT.md`, BE `CLAUDE.md` updated in the same commit |

Post-design re-check: Pass.

## Design

**`config.alloy`** (BE repo root, next to `Caddyfile`):
- `discovery.docker` (socket) → `discovery.relabel`: keep compose services `caddy|app|database`; label `service` from `com.docker.compose.service`.
- `loki.source.docker` → `loki.write` (url `GRAFANA_LOKI_URL`, basic auth `GRAFANA_LOKI_USER` / `GRAFANA_CLOUD_TOKEN`), external label `env` from `ALLOY_ENV`.
- `prometheus.scrape` `app:8080/actuator/prometheus` (job `app`) + `prometheus.exporter.unix` (host `/proc`, `/sys`, `/` mounted ro; collectors `cpu, meminfo, loadavg, filesystem, netdev, diskstats`) → `prometheus.remote_write` (url `GRAFANA_PROM_URL`, basic auth `GRAFANA_PROM_USER` / `GRAFANA_CLOUD_TOKEN`), external label `env`. Scrape interval 60 s.

**`docker-compose.prod.yml`** (add service):
```yaml
alloy:
  image: grafana/alloy:<pinned>
  restart: unless-stopped
  command: [run, /etc/alloy/config.alloy, --storage.path=/var/lib/alloy/data]
  environment: { ALLOY_ENV: prod, GOMEMLIMIT: 100MiB, GRAFANA_LOKI_URL: ${GRAFANA_LOKI_URL:-}, ... }
  volumes: [./config.alloy:/etc/alloy/config.alloy:ro, /var/run/docker.sock:/var/run/docker.sock:ro, /proc:/host/proc:ro, /sys:/host/sys:ro, /:/rootfs:ro]
  mem_limit: 128m
  logging: json-file, max-size 10m, max-file 2   # its own logs stay on the box
```
No `depends_on` from other services → Alloy failure never blocks them (FR-006). Missing env → Alloy fails to start and restarts; other containers unaffected (FR-008).

**`docker-compose.dev.yml`**: `alloy` gets `profiles: [observability]`, `ALLOY_ENV: local`, URLs `http://loki:3100/loki/api/v1/push` and `http://prometheus:9090/api/v1/write`, empty user/token. Adds `loki`, `prometheus` (`--web.enable-remote-write-receiver`), `grafana` (anonymous admin, port 3000, datasources from `observability/grafana-datasources.yml`), all `profiles: [observability]`. Without `--profile observability` nothing changes (FR-004).

**App**: `runtimeOnly 'io.micrometer:micrometer-registry-prometheus'`; `SecurityConfig` permits `GET /actuator/prometheus`.

**Deploy** (`.github/workflows/deploy.yml`): ship `config.alloy` like `Caddyfile` (base64 → file). `up -d` already starts new services.

**Edits**

| File | Change |
|---|---|
| `config.alloy` | new |
| `docker-compose.prod.yml` | `alloy` service |
| `docker-compose.dev.yml` | `alloy` override + local `loki`/`prometheus`/`grafana`, profile `observability` |
| `observability/grafana-datasources.yml` | new, local Grafana datasources |
| `build.gradle` | Prometheus registry |
| `SecurityConfig.java` | permit `GET /actuator/prometheus` |
| `src/test/.../integration/` security test | `/actuator/prometheus` 200 without token; another actuator path still 401 |
| `docs/test-flows.md` | list the new test |
| `.github/workflows/deploy.yml` | ship `config.alloy` |
| `AWS_DEPLOYMENT.md`, `CLAUDE.md` | Alloy section, secrets, local command |

No `data-model.md` or `contracts/`: no entities, no new public API.

## Complexity Tracking

| Item | Why needed | Simpler alternative rejected because |
|---|---|---|
| Docker socket mount | Only way to read logs under `awslogs` driver | Log files don't exist with `awslogs` |
| Local Loki/Prometheus/Grafana | Spec US2 | `grafana/otel-lgtm` takes OTLP only; prod path uses Loki/remote-write, so configs would differ |
