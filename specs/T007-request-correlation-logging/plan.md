# Implementation Plan: Request correlation logging

**Branch**: `feat/T007-request-correlation-logging` (BE + FE repos, from `main`) | **Date**: 2026-12-13 | **Spec**: [spec.md](spec.md)

## Summary

FE `apiRequest` sends `X-Correlation-Id` (new UUID per call, kept on the 401 retry). BE: an outermost servlet filter validates or generates the id, puts it in MDC, echoes it, logs one summary line per request and clears MDC. The JWT filter adds `userId` (token subject) to MDC. Log lines show both via Boot's `logging.pattern.correlation`. A `TaskDecorator` copies MDC to `@Async` work; a scheduler customizer gives each job run a fresh id. `BuddyChatController` moves to `@Slf4j`.

## Technical Context

**Language/Version**: Java 25 / Spring Boot 4.1 (BE); TypeScript, React 19 (FE)
**Primary Dependencies**: SLF4J + Logback MDC, Lombok `@Slf4j` (all present); browser `crypto.randomUUID()`
**Storage**: none (id lives only for the request)
**Testing**: BE JUnit unit tests (`./gradlew test`); FE Vitest (`pnpm test`), `pnpm build`
**Target Platform**: EC2 prod (logs → CloudWatch after T006), GitHub Pages FE
**Constraints**: id is untrusted input (log injection); no new dependency
**Scale/Scope**: ~6 BE files, 1 FE file, docs

**Security impact**: Client id accepted only if it matches `[A-Za-z0-9_-]{1,64}`, else replaced, so CR/LF or control chars never reach logs. MDC holds the user UUID (token subject), not the email; the summary line has no query string, body or token.
**Performance impact**: One extra JWT parse (HMAC, µs) and one INFO line per request; no DB or network calls.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: one filter, one config class, small edits |
| II Clean Architecture | Pass: cross-cutting code in `config/`; controllers and services unchanged (except the logger swap) |
| III Simplicity | Pass: Boot's built-in correlation pattern and task-decorator hooks; no tracing library, no AOP, no new dependency |
| IV Security Notice | Stated above |
| V Performance Notice | Stated above |
| Docs | BE `CLAUDE.md` (header, MDC keys, logger rule) and FE `CLAUDE.md` (`apiRequest` sends the header) in the same commits |

Post-design re-check: Pass.

## Design

**Contract**: [contracts/correlation-header.md](contracts/correlation-header.md). No persisted data, so no `data-model.md`.

**BE** (`com.tom.payment.routinemanager`)

| File | Change |
|---|---|
| `config/CorrelationIdFilter.java` (new) | `@Component @Order(HIGHEST_PRECEDENCE)` `OncePerRequestFilter`, so it wraps Spring Security. Constants `HEADER`, `MDC_CORRELATION_ID="correlationId"`, `MDC_USER_ID="userId"`. Valid header or `UUID.randomUUID()` → MDC + response header (set before the chain, so 401s and errors carry it). `finally`: INFO `"{} {} -> {} in {} ms ({})"` (method, URI path, status, ms, handler) then `MDC.clear()`. Handler = `HandlerMapping.BEST_MATCHING_HANDLER_ATTRIBUTE` as `HandlerMethod` → `Bean.method`, else `-`. If the chain throws, log status 500. |
| `config/JwtAuthenticationFilter.java` | After setting the authentication: `MDC.put(MDC_USER_ID, authenticationService.extractUserId(jwt))`. |
| `service/AuthenticationService.java` | Add `extractUserId(token)` → `parseClaims(token).getSubject()`. |
| `config/LoggingConfig.java` (new) | `@Bean TaskDecorator`: copies the caller's MDC into the `@Async` task, clears after. `@Bean ThreadPoolTaskSchedulerCustomizer`: sets a decorator that puts a fresh `job-<uuid>` id per run, clears after (overrides the bean decorator for the scheduler, see research R3). |
| `config/SecurityConfig.java` | CORS `setExposedHeaders(List.of(CorrelationIdFilter.HEADER))`. Allowed headers is already `*`. |
| `application.yml` | `logging.pattern.correlation: "[%X{correlationId:-}] [%X{userId:-}] "` |
| `api/BuddyChatController.java` | `LoggerFactory` logger → `@Slf4j`, `logger.` → `log.` |
| Tests | `CorrelationIdFilterTest` (valid id echoed + in MDC during chain; invalid/missing/CRLF replaced; MDC empty after). `LoggingConfigTest` (async decorator copies MDC and clears; scheduler decorator sets a fresh id each run). |

**FE** (`src/lib/api.ts`): in `apiRequest`, build `Headers` from `options.headers`, set `X-Correlation-Id: crypto.randomUUID()`, pass the same options to both `send` calls. Test in `api.test.ts`: header present; retry after 401 reuses it.

**Exceptions** (FR-008): already logged with stack trace by `GlobalExceptionHandler` and Buddy tools (B020); they run on the request thread inside the filter, so they get both ids with no change.

## Delivery

1. BE and FE `feat/T007-request-correlation-logging` from `main`; Sonnet implements, Opus reviews (`/code-review`), loop until clean.
2. Verify: BE `./gradlew test`, FE `pnpm test && pnpm build`.
3. Merge both to `main` (push). FE deploys on push; BE: run the `CD` workflow on `main`.
4. Validate on prod with [quickstart.md](quickstart.md).

## Known limit

- `GlobalExceptionHandler` must stay the catch-all: an exception that escapes it is handled by Tomcat's error dispatch after this filter's `finally`, so it logs without ids. This is true today.
