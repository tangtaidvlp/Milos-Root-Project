# Quickstart: Request correlation logging

## Automated

- BE: `cd ms-personal-routine-manager && ./gradlew test`
- FE: `cd ui-personal-routine-manager && pnpm test && pnpm build`

## Manual (prod after deploy; or local BE with `sit` profile for the user id)

| # | Check | Expected | Covers |
|---|---|---|---|
| V1 | `curl -si -H 'X-Correlation-Id: t007-check-1' https://<api>/api/v1/auth/login -d '{}' -H 'Content-Type: application/json'` | Response has `X-Correlation-Id: t007-check-1`; logs have a summary line with `[t007-check-1]` and the handler `AuthenticationController.*` | US1-4, US2-2, FR-004/005 |
| V2 | Same with `X-Correlation-Id: $'bad\r\nid'` and with no header | Response header is a UUID; logs show no `bad` text | FR-002, edge cases |
| V3 | In the app, send a Buddy chat that uses a tool; copy `X-Correlation-Id` from the network tab; `aws logs filter-log-events --log-group-name /routinemanager/app --filter-pattern '"<id>"'` (or `docker logs app-app-1 \| grep <id>`) | Summary line plus any tool or error lines, all with the id and the user UUID; nothing from other requests | US1, SC-001, SC-003, FR-007 |
| V4 | Browser network tab, any page | Every API request has `X-Correlation-Id`; every response echoes it | US2, SC-002 |
| V5 | Expired access token → 401 → refresh → retry | Retried request has the same id as the first attempt | Edge case (retry) |
| V6 | After midnight (or `/api/.../cron` support endpoint if used), check job logs | Job lines show `job-<uuid>`, a new one each run | FR-006 |
| V7 | `grep -rn LoggerFactory ms-personal-routine-manager/src/main` | No matches | US3, SC-004 |
