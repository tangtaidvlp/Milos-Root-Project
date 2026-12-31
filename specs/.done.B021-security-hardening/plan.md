# Implementation Plan: Security hardening

**Branch**: root `fix/B021-security-hardening`; BE one branch and PR per story | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Technical Context

Backend only. No new dependency, no migration.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: unused sign-out code goes |
| II Clean Architecture | Pass: ownership in one place (`RoutineViewService`), next to the transaction |
| III YAGNI | Pass: in-memory counters, one instance |
| IV Security | This is the fix |
| V Performance | One owner lookup per edit request; bounded counters |

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `RoutineViewService` checks ownership before every legacy call, through `CurrentUserGuard.requireUser(owner)`; the two delete endpoints go through it too | Every legacy endpoint passes there, inside one transaction. The services stay usable by Buddy and to-dos, which scope by user themselves |
| R2 | Unknown or null id → 404, except on delete; someone else's → 403; checked for the whole batch before any change | Spec edge case: all or nothing |
| R3 | The services clear ids on tasks and routines they create (`addDailyTasks`, `addDefaultTasks`, `createDefaultRoutine`, `updateDefaultRoutine`) | JPA doesn't treat an entity with an id as new (FR-012) |
| R4 | Refresh cookie path `/api/v1/auth`; sign-out deletes the cookie's token row | Sign-out must receive the cookie |
| R5 | Expired tokens are deleted by the existing daily retention job's schedule | No new cron setting |
| R6 | Password shorter than 8 characters → 400 at sign-up only | Old accounts must still sign in |
| R7 | One in-memory limiter class shared by `AiRateLimiter` and the address limits; limits in config, raised in `fast` and `test` | E2E and tests sign up many users from one address |
| R8 | Client address = `request.getRemoteAddr()`; prod already applies the proxy's forwarded headers, Caddy replaces a client's `X-Forwarded-For`, and the Caddyfiles drop its `Forwarded` header | No spoofing by header |
| R9 | `JWT_SECRET` (at least 32 bytes): required in `prod`; other profiles make a random key when it is empty | No secret in the code |
| R10 | A refresh token (no `email` claim) is refused as a bearer token | It must not outlive sign-out (SC-002) |
