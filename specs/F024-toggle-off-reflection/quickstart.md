# Quickstart: Toggle off Reflection

## Prerequisites

- Database: `cd ms-personal-routine-manager && docker compose up -d database`
- Frontend: `cd ui-personal-routine-manager && pnpm dev`

## Off (default)

1. Start the backend: `./gradlew bootRun`.
2. `GET /api/v1/app-config` (signed in) returns `{ "reflectionEnabled": false }`.
3. Open Today for today, yesterday and tomorrow. There's no Plan/Reflection switch and no reflection hint.
4. `GET /api/routine-manager/daily-reflection/{userId}/{yesterday}` returns `404` with `ApiError` "Reflection is not available".
5. Open Buddy and say "I skipped reading yesterday". Buddy says reflections aren't available and offers to change the plan. The reply's `changes` has no `REFLECTION` item.
6. e2e: `pnpm exec playwright test e2e/reflection-off.spec.ts` passes. `reflection.spec.ts` is skipped.

## On

1. Restart the backend with `APP_REFLECTION_ENABLED=true ./gradlew bootRun`.
2. `app-config` returns `true`. The switch is back on Today, and reflections saved earlier show unchanged.
3. e2e: `pnpm exec playwright test e2e/reflection.spec.ts` passes. `reflection-off.spec.ts` is skipped.

## Automated

- Backend:
  ```
  DOCKER_HOST=unix://$HOME/.colima/default/docker.sock TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock ./gradlew build -PtestDb=postgres -q
  ```
  Existing tests run with the switch on. The new F024 tests run with it off.
- Frontend: `pnpm test` and `pnpm lint`.
