# Implementation Plan: Email verification

**Branch**: `feat/F043-email-verification` (root, BE from `main`, FE) | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

The backend stores one hashed code per user, mails it after commit and refuses sign-in until it is entered. `AuthPage` gets a code step.

## Technical Context

Spring Boot 4.1 / Java 25, PostgreSQL (Flyway `V6`), React 19. New dependency: `spring-boot-starter-mail`. New dev container: Mailpit (SMTP 1025, inbox 8025).

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: the old "registered successfully" timer goes |
| II Clean Architecture | Pass: rules in `EmailVerificationService`; new bodies are records; HTTP through `lib/api.ts` |
| III YAGNI | Pass: no mail templates, no provider abstraction, no clean-up job |
| IV Security | Pass: code hashed, limited, never logged; password needed to verify; SMTP password from env |
| V Performance | Pass: mail is sent after commit, off the request thread, with timeouts |

## API (`/api/v1/auth`)

| Call | Body | Answers |
|---|---|---|
| `POST /register` | as today | 201 as today; 400 malformed email; 409 verified email; 429 limit |
| `POST /login` | as today | 200; 401 wrong credentials; **403** right password, not verified |
| `POST /verify-email` | `email, password, code` | 200 same as login, with the refresh cookie; 401 wrong credentials; 400 wrong or expired code |
| `POST /verification-code` | `email, password` | 204 sent (or already verified); 401; 429 limit |

`verify-email` on a verified account with the right password signs in.

## Data (`V6__email_verification.sql`)

- `users.email_verified boolean not null default false`
- `email_verification`: `user_id` pk and fk, `code_hash varchar(100)`, `expires_at`, `failed_attempts`, `sent_at`, `sent_count`, `window_started_at`

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `EmailVerificationService` owns codes and limits; `AuthenticationService` calls it | One place for the rules |
| R2 | Lock the user row (`findLockedById`) for sending and checking | Parallel guesses can't pass the 5-try limit |
| R3 | A wrong code must not roll back its count: `noRollbackFor = ResponseStatusException` on verify | Otherwise tries are unlimited |
| R4 | Hash with the existing BCrypt encoder, random from `SecureRandom` | No new code |
| R5 | `VerificationMailer` sends on an after-commit event, `@Async`, like `ChatCompactionService`; failures are logged with the user id only | No mail for a rolled-back sign-up; SMTP can't slow or break the answer |
| R6 | A used-up or used code is the row with `code_hash` null; the row stays to keep the daily count | Limits survive |
| R7 | SMTP: `spring.mail.*`. Default `localhost:1025`; `prod` reads `MAIL_HOST`, `MAIL_PORT` (587), `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM` with no default, except the port, and STARTTLS required | FR-009 |
| R8 | `management.health.mail.enabled: false` | An SMTP outage must not mark the app down |
| R9 | Tests use a recording `JavaMailSender` bean in `TestSupportConfig`; `newUser()` verifies with the recorded code | Offline, no new test dependency |
| R10 | FE: new `VerifyEmailForm`; `AuthPage` shows it after sign-up or on a 403 from sign-in, with email and password kept in memory only | Small page, no second password entry |
| R12 | Email format: `InternetAddress` strict check from the mail starter | No validation dependency for one field |
| R11 | E2E reads codes from Mailpit's HTTP API (`E2E_MAILPIT_URL`, default `http://localhost:8025`) | Real SMTP path is tested |

## Complexity Tracking

| Added | Why | Simpler option refused |
|---|---|---|
| `spring-boot-starter-mail` | SMTP sending (FR-009) | Hand-written SMTP is unsafe |
| Mailpit container (dev only) | Local test inbox (FR-009) | Reading codes from logs breaks FR-008 |

## Rollout

BE merges to `main`. Root pins `chore/ai-trace-logging`, so the feature is active there only after BE `main` is merged into that branch.

Any deployment needs the `MAIL_*` variables before this version starts. Compose, `.env.example` and the Railway notes list them.
