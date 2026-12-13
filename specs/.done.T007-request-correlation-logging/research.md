# Research: Request correlation logging

## R1 Carrying the ids
- **Decision**: SLF4J MDC keys `correlationId`, `userId` (user choice, 2026-12-13).
- **Rationale**: Every existing `log.*` call gets the ids with no change to services.
- **Alternatives**: Micrometer Tracing (new dependency, trace/span ids instead of the client's id); passing ids as parameters (touches every service).

## R2 Showing the ids
- **Decision**: `logging.pattern.correlation` in `application.yml`.
- **Rationale**: Boot's default console pattern already includes this slot, so the rest of the line format stays the same and there is no `logback-spring.xml`.

## R3 Other threads
- **Decision**: A `TaskDecorator` bean copies MDC to `@Async` tasks (`ChatCompactionService`). A `ThreadPoolTaskSchedulerCustomizer` sets a scheduler decorator that gives each run a fresh `job-<uuid>`.
- **Rationale**: Boot 4.1 applies a single `TaskDecorator` bean to both the executor and the `ThreadPoolTaskScheduler`, and runs customizers after it (checked in `ThreadPoolTaskSchedulerBuilder.configure`). The scheduler decorates each `schedule()` call. A cron job reschedules itself from inside the previous run, so a copy-MDC decorator would hand the old run's id to the next run. That is why the scheduler gets its own fresh-id decorator.
- **Buddy tools**: Spring AI `ChatClient.call()` runs tool callbacks on the calling (request) thread, so they get the request's MDC. Checked on prod in quickstart V3.
- **Alternatives**: MDC code in each of the 3 jobs (duplicated, misses new jobs); AOP around `@Scheduled` (needs a new starter).

## R4 Validating the client id
- **Decision**: `[A-Za-z0-9_-]{1,64}`, otherwise generate a UUID. The request is never rejected.
- **Rationale**: Blocks log injection (CR/LF, control chars) and keeps lines short. A bad id is not a client error worth failing the request for.

## R5 User id value
- **Decision**: JWT subject (user UUID), via a new `AuthenticationService.extractUserId`.
- **Rationale**: The authentication principal is the email, which is personal data and should stay out of CloudWatch. The UUID is enough to find a user's requests.

## R6 Filter placement
- **Decision**: `@Component` with `@Order(Ordered.HIGHEST_PRECEDENCE)`, a global servlet filter outside the Spring Security chain.
- **Rationale**: It must wrap Security (order -100) so 401/403 answers have the id and get a summary line, and so MDC is cleared last. The JWT filter stays inside the chain, as today.

## R7 FE id
- **Decision**: `crypto.randomUUID()` per `apiRequest` call, reused on the B014 401 retry.
- **Rationale**: Built into the browser, needs a secure context (HTTPS on GitHub Pages; localhost counts as secure). One user action = one id.
