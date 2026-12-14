# Tasks: Integrate Grafana Alloy

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [quickstart.md](quickstart.md)
**Repo**: all paths relative to `ms-personal-routine-manager/` (branch `chore/T008-grafana-alloy`).
**Tests**: one integration test for the metrics endpoint (security change); the rest is checked by the local run in quickstart.md.

## Phase 1: Setup

- [x] T001 Look up current stable tags of `grafana/alloy`, `grafana/loki`, `prom/prometheus`, `grafana/grafana` (e.g. `docker pull <image>:latest` then `docker image inspect` the version label, or the image's release page) and use them pinned everywhere below

## Phase 2: Foundational (blocks US1 and US2)

- [x] T002 Add `runtimeOnly 'io.micrometer:micrometer-registry-prometheus'` (no version: Boot-managed) in `build.gradle`
- [x] T003 Permit `GET /actuator/prometheus` without auth (all profiles), next to the `/api/v1/auth/**` matcher, in `src/main/java/com/tom/payment/routinemanager/config/SecurityConfig.java`; comment: Caddy 404s `/actuator*`, so only reachable inside the compose network
- [x] T004 Add 2 cases to `src/test/java/com/tom/payment/routinemanager/integration/JwtSecurityIntegrationTest.java`: `GET /actuator/prometheus` with no token → 200 and body contains `jvm_memory_used_bytes`; `GET /actuator/env` with no token → 401 via `error(HttpStatus.UNAUTHORIZED)`. Update its row count in `docs/test-flows.md` §4
- [x] T005 Create `config.alloy` per plan.md "Design": `discovery.docker` + `discovery.relabel` (keep `com.docker.compose.service` in `caddy|app|database`, label `service`), `loki.source.docker` → `loki.write` (url `sys.env("GRAFANA_LOKI_URL")`, basic_auth `GRAFANA_LOKI_USER`/`GRAFANA_CLOUD_TOKEN`, external_labels `env = sys.env("ALLOY_ENV")`); `prometheus.scrape` `app:8080` path `/actuator/prometheus` job `app` interval `60s` + `prometheus.exporter.unix` (`procfs_path=/host/proc`, `sysfs_path=/host/sys`, `rootfs_path=/rootfs`, `set_collectors=["cpu","meminfo","loadavg","filesystem","netdev","diskstats"]`) scraped at `60s` → `prometheus.remote_write` (url `GRAFANA_PROM_URL`, basic_auth `GRAFANA_PROM_USER`/`GRAFANA_CLOUD_TOKEN`, external_labels `env`). Format with `docker run --rm -v $PWD:/w grafana/alloy:<tag> fmt /w/config.alloy`

## Phase 3: US1 – prod logs and metrics in Grafana Cloud (P1)

**Independent test**: quickstart.md "Prod" (by hand after deploy).

- [x] T006 [US1] Add `alloy` service to `docker-compose.prod.yml` exactly as plan.md "Design" (pinned image, `restart: unless-stopped`, command, env `ALLOY_ENV: prod`, `GOMEMLIMIT: 100MiB`, `GRAFANA_LOKI_URL/GRAFANA_LOKI_USER/GRAFANA_PROM_URL/GRAFANA_PROM_USER/GRAFANA_CLOUD_TOKEN: ${VAR:-}`, ro mounts for config, docker.sock, /proc, /sys, /, `mem_limit: 128m`, `logging: json-file` max-size `10m` max-file `2`; no ports, nothing `depends_on` it)
- [x] T007 [US1] Ship `config.alloy` in `.github/workflows/deploy.yml` the same way as `Caddyfile` (new `--arg alloy`, `echo ... | base64 -d > config.alloy`, comment line updated)

## Phase 4: US2 – local Grafana stack (P2)

**Independent test**: quickstart.md "Local".

- [x] T008 [US2] Create `observability/grafana-datasources.yml`: Loki `http://loki:3100` and Prometheus `http://prometheus:9090` (default)
- [x] T009 [US2] In `docker-compose.dev.yml`: `alloy` override (`profiles: [observability]`, `ALLOY_ENV: local`, `GRAFANA_LOKI_URL: http://loki:3100/loki/api/v1/push`, `GRAFANA_PROM_URL: http://prometheus:9090/api/v1/write`, empty user/token); add `loki`, `prometheus` (`--config.file=/etc/prometheus/prometheus.yml --web.enable-remote-write-receiver`), `grafana` (port `3000:3000`, `GF_AUTH_ANONYMOUS_ENABLED=true`, `GF_AUTH_ANONYMOUS_ORG_ROLE=Admin`, `GF_AUTH_DISABLE_LOGIN_FORM=true`, datasources file mounted to `/etc/grafana/provisioning/datasources/`), all `profiles: [observability]`, pinned tags, no volumes; update the header comment with the `--profile observability` command
- [x] T010 [US2] Run quickstart.md "Local" end to end: logs for all 3 services and the 3 metrics in local Grafana (query Loki/Prometheus HTTP APIs via `docker compose exec` or `curl localhost:3000/api/datasources/proxy/...`); `docker stats` alloy steady < 100 MiB (else raise cap and note it); without the profile no observability containers start. Stop the stack after

## Phase 5: US3 – CloudWatch unchanged (P2)

- [x] T011 [US3] Check `git diff docker-compose.prod.yml` leaves `caddy`/`app`/`database` logging blocks untouched; during T010, `docker logs <app>` still shows lines and stopping `loki prometheus` leaves the app answering

## Phase 6: Polish

- [x] T012 [P] `AWS_DEPLOYMENT.md`: Alloy section next to "Logs → CloudWatch" (what it ships, 5 env vars in `/opt/app/.env`, token scopes `logs:write`+`metrics:write`, docker.sock note, 128 MiB cap, local command)
- [x] T013 [P] `CLAUDE.md` (BE): one line under Commands for the local observability run; note `/actuator/prometheus` is open inside the network only
- [x] T014 `./gradlew test` passes; `docker compose -f docker-compose.prod.yml config -q` and `-f docker-compose.prod.yml -f docker-compose.dev.yml --profile observability config -q` pass

## Dependencies

T001 → T005/T006/T009. T002 → T003 → T004. T005 → T006, T009. T010 needs T002–T009. US3 checked inside T010. T012/T013 any time after T006/T009.

## MVP

Phase 2 + US1 (prod shipping). US2 is the local verification path, so in practice build both before deploy.
