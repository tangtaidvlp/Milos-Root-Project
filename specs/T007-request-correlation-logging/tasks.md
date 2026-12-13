# Tasks: Request correlation logging

**Input**: [plan.md](plan.md), [contracts/correlation-header.md](contracts/correlation-header.md)
**Branches**: `feat/T007-request-correlation-logging` in BE and FE, from `main`

## Phase 1: BE (ms-personal-routine-manager)

- [x] T001 [US1] Create `config/CorrelationIdFilter.java` per plan (validate/generate id, MDC, response header, summary line, MDC.clear)
- [x] T002 [US1] Add `AuthenticationService.extractUserId(token)`; put `userId` in MDC in `config/JwtAuthenticationFilter.java` after authentication is set
- [x] T003 [US1] Create `config/LoggingConfig.java`: MDC-copy `TaskDecorator` bean + `ThreadPoolTaskSchedulerCustomizer` with fresh `job-<uuid>` per run
- [x] T004 [US2] `config/SecurityConfig.java`: expose `X-Correlation-Id` in CORS
- [x] T005 [US1] `application.yml`: `logging.pattern.correlation`
- [x] T006 [US3] `api/BuddyChatController.java`: `LoggerFactory` → `@Slf4j`
- [x] T007 [P] Tests: `CorrelationIdFilterTest`, `LoggingConfigTest`
- [x] T008 BE `CLAUDE.md`: header, MDC keys, `@Slf4j`-only rule
- [x] T009 Verify: `./gradlew test`

## Phase 2: FE (ui-personal-routine-manager)

- [x] T010 [US2] `src/lib/api.ts`: `apiRequest` sets `X-Correlation-Id` (`crypto.randomUUID()`), same id on retry
- [x] T011 [US2] `src/lib/api.test.ts`: header sent; retry reuses it
- [x] T012 FE `CLAUDE.md`: `apiRequest` sends `X-Correlation-Id`
- [x] T013 Verify: `pnpm test && pnpm build`

## Phase 3: Review & ship

- [x] T014 Opus review of both diffs (`/code-review`), fix until no critical/high/medium findings
- [x] T015 Merge both branches to `main`, push; FE deploys on push; run BE `CD` workflow on `main`
- [ ] T016 Prod checks V1-V4 from [quickstart.md](quickstart.md)

Phases 1 and 2 are independent and can run in parallel.
