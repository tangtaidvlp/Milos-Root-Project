# Research: Integrate Grafana Alloy

## Log source
- **Decision**: `discovery.docker` + `loki.source.docker` over the Docker socket (ro).
- **Rationale**: Prod uses the `awslogs` driver (T006); there are no json log files. Docker dual logging serves the Docker logs API, the same path `docker logs` uses.
- **Alternatives**: tail `/var/lib/docker/containers/*` (empty under `awslogs`; cache files are binary); second log driver (Docker allows only one).

## Push protocol
- **Decision**: Loki push API + Prometheus remote write, basic auth (instance user + one token).
- **Rationale**: Same config prod and local; Grafana Cloud labels work natively (`service`).
- **Alternatives**: OTLP to the Grafana Cloud gateway (one endpoint, but Loki labels become attributes and show as `unknown_service`; local needs OTLP backend).

## App metrics
- **Decision**: `micrometer-registry-prometheus`; scrape `/actuator/prometheus` every 60 s; permit that path only.
- **Rationale**: Boot auto-configures it; actuator exposure is already `*`. Latency = `http_server_requests_seconds` count/sum; no percentile histograms (series budget).
- **Alternatives**: OTLP push from the app (new dependency + config, same result); separate management port (more config, Security still applies).

## Host metrics
- **Decision**: `prometheus.exporter.unix` with host `/proc`, `/sys`, `/` mounted ro; collectors `cpu, meminfo, loadavg, filesystem, netdev, diskstats`.
- **Rationale**: Built into Alloy; explicit list keeps series small (free tier 10k).

## Memory cap
- **Decision**: `mem_limit: 128m`, `GOMEMLIMIT=100MiB`. Measure with `docker stats` locally; adjust if steady state > 100 MiB.
- **Rationale**: ~300 MiB free; Go GC respects GOMEMLIMIT before the hard kill.

## Missing credentials
- **Decision**: Env defaults to empty; Alloy fails config and restarts; nothing depends on it.
- **Rationale**: FR-008 needs deploy to succeed; `docker compose up -d` doesn't wait on Alloy.

## Local backend
- **Decision**: `grafana/loki`, `prom/prometheus --web.enable-remote-write-receiver`, `grafana/grafana` (anonymous admin, provisioned datasources) under profile `observability`, no volumes.
- **Alternatives**: `grafana/otel-lgtm` (OTLP only → different Alloy config from prod).
