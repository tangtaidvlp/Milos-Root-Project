# Tasks: Email verification

**Input**: [plan.md](plan.md), [spec.md](spec.md). BE = `ms-personal-routine-manager/`, FE = `ui-personal-routine-manager/`.

## Backend

- [ ] T001 Mail starter, `spring.mail.*` and `app.mail.from` in `application.yml` and `application-prod.yml`, timeouts, health off (R7, R8); Mailpit in `docker-compose.yml`; `MAIL_*` in `docker-compose.prod.yml`, `docker-compose.dev.yml`, `.env.example`, `deploy/railway/README.md` (FR-009); commit
- [ ] T002 `V6__email_verification.sql`, `User.emailVerified`, `EmailVerification` entity and repository; commit
- [ ] T003 [US1] [US3] `EmailVerificationService`, `VerificationMailer`, event (R1 to R6) (FR-001, FR-004, FR-005, FR-008)
- [ ] T004 [US1] [US2] [US3] `AuthenticationService` and `AuthenticationController`: register, login 403, `verify-email`, `verification-code` (FR-001 to FR-003, FR-005 to FR-007); commit with T003 and T005
- [ ] T005 Recording mail sender, `newUser()` verifies; `SignInComponentTest` and `SchemaIntegrityIntegrationTest` adapted: the losers of parallel sign-ups get 409 or 429 (R9)
- [ ] T006 `EmailVerificationComponentTest`: right, wrong, expired, used, replaced and used-up codes; the count survives a refusal; limits; sign up again; stranger's password; no code in the answers; mail failure keeps the account; malformed email; commit
- [ ] T007 `.claude/rules/auth.md`, `CLAUDE.md`, `docs/test-flows.md` match; commit

## Frontend

- [ ] T008 [US1] [US3] `api/auth.ts` and `useAuthSession`: `verifyEmail`, `sendVerificationCode` + tests; commit
- [ ] T009 [US1] [US2] [US3] `VerifyEmailForm` + css; `AuthPage` opens it after sign-up and on 403 (FR-002, FR-010); unit tests; commit
- [ ] T010 E2E: `helpers.ts` reads the code from Mailpit; new journeys: wrong code, unverified sign-in, new code, axe in both themes and widths (FR-010, SC-001, SC-002, SC-004); commit
- [ ] T011 `src/features/auth/CLAUDE.md` matches; commit

## Close

- [ ] T012 BE tests on H2 and Postgres; FE build, lint, unit tests, full e2e; screenshots
- [ ] T013 Review the diff against spec, plan and constitution; fix critical, high and medium findings
