# Tasks: Forgot password

## Backend
- [x] T001 Move the code rules out of `EmailVerificationService` into `EmailedCode` + `EmailedCodeRules`; F043 tests stay green
- [x] T002 `AccountMailEvent` + `AccountMailer` replace the verification-only pair
- [x] T003 `V7__password_reset.sql`, `PasswordReset`, `PasswordResetRepository`, `RefreshTokenRepository.deleteByUserId`
- [x] T004 `PasswordResetService`, three endpoints, address limit
- [x] T005 `PasswordResetComponentTest`, address limit test
- [x] T006 `.claude/rules/auth.md`, `docs/test-flows.md`

## Frontend
- [x] T007 `api/auth.ts` calls, `checkEmail`
- [x] T008 `VerifyEmailForm` takes its name and texts as props
- [x] T009 `PasswordResetSteps`, link and success message in `AuthPage`
- [x] T010 Unit, component, e2e and accessibility tests
- [x] T011 `auth/CLAUDE.md`, `.claude/rules/e2e.md`

## Checks
- [x] T012 BE on H2 and Postgres; FE lint, tests, build, e2e
- [x] T013 Review the diff against the spec
