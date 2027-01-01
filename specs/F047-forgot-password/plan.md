# Implementation Plan: Forgot password

**Branch**: `feat/F047-forgot-password` (root, BE, FE) | **Date**: 2027-01-01 | **Spec**: [spec.md](spec.md)

## Summary

Three public calls: request a code, swap the code for a key, swap the key for a new password. The code rules of F043 move to one shared class. `AuthPage` gets three steps.

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: F043's code rules are shared, not copied |
| II Clean Architecture | Pass: rules in `PasswordResetService`; bodies are records; HTTP through `lib/api.ts` |
| III YAGNI | Pass: no new dependency, no clean-up job, no route |
| IV Security | Pass: same answer for unknown emails, hashed code and key, limits per user and address, sessions ended |
| V Performance | Pass: lookups by primary key or unique email; mail after commit, off the request thread |

## API (`/api/v1/auth`)

| Call | Body | Answers |
|---|---|---|
| `POST /password-reset` | `email` | 204 always; 429 address limit |
| `POST /password-reset/code` | `email, code` | 200 `{resetKey}`; 400 wrong or expired code (also unknown email); 429 |
| `POST /password-reset/password` | `email, resetKey, newPassword` | 204; 400 bad password, or bad or expired key; 429 |

## Data (`V7__password_reset.sql`)

`password_reset`: the columns of `email_verification`, plus `key_hash varchar(100)` and `key_expires_at`, both nullable.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | `EmailedCode` (mapped superclass) and `EmailedCodeRules` hold the code columns and rules; F043 and F047 use both | One place for the limits |
| R2 | Own table, not `email_verification` | Separate counts; a verification code must not reset a password |
| R3 | One `AccountMailEvent` (subject, text) and `AccountMailer` replace the verification-only pair | Three emails, one sender |
| R4 | Lock the user row in all three calls; `noRollbackFor` when checking the code | Parallel guesses can't pass the 5 tries, and tries are kept |
| R5 | Key: 32 random bytes, BCrypt-hashed like the code | Existing encoder |
| R6 | The password is checked before the key | A short password doesn't cost the key |
| R7 | Over a send limit: 204 and nothing sent | A 429 would show the account exists |
| R8 | FE steps live in `PasswordResetSteps`, in memory; it calls `api/auth.ts` itself | No session involved, so nothing for `useAuthSession` |

## Rollout

BE first (Railway deploys a merge to `main` at once), then FE. No new settings.
