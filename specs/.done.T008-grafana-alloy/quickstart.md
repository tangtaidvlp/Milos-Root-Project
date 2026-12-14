# Quickstart: Integrate Grafana Alloy

All commands from `ms-personal-routine-manager/`.

## Local (US2, US3)

```bash
./gradlew bootJar -q
docker compose -f docker-compose.prod.yml -f docker-compose.dev.yml --profile observability up -d --build
curl -k https://localhost/api/v1/app-config        # 401 = app up; generates logs
curl -k https://localhost/actuator/prometheus      # 404 = blocked by Caddy
docker stats --no-stream                           # alloy < 128 MiB
```
Open http://localhost:3000 → Explore:
- Loki `{service="app"}` → app lines; `{service="caddy"}`, `{service="database"}` too.
- Prometheus `http_server_requests_seconds_count{job="app"}`, `jvm_memory_used_bytes`, `node_memory_MemAvailable_bytes` → values.

Without the profile: `docker compose -f docker-compose.prod.yml -f docker-compose.dev.yml up -d` → no alloy/loki/prometheus/grafana containers.

Failure: `docker compose ... stop loki prometheus` → app still answers; `docker logs` still works.

## Tests

```bash
./gradlew test --tests '*<metrics endpoint test class>'
./gradlew test
```

## Prod (US1, US3) — after deploy

1. `/opt/app/.env` has `GRAFANA_LOKI_URL`, `GRAFANA_LOKI_USER`, `GRAFANA_PROM_URL`, `GRAFANA_PROM_USER`, `GRAFANA_CLOUD_TOKEN`.
2. Hit the API; Grafana Cloud → Explore → Loki `{service="app", env="prod"}` within 1 min.
3. Prometheus: `http_server_requests_seconds_count{env="prod"}`, `node_memory_MemAvailable_bytes{env="prod"}`.
4. Same error line visible in CloudWatch `/routinemanager/app`.
5. On box: `free -m` < 90% used; `docker stats --no-stream alloy` < 128 MiB.
