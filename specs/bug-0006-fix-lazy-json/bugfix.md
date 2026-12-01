# Bugfix: Routine and onboarding endpoints return 500 with open-in-view off (prod)

**Bugfix Branch**: `fix/bug-0006-lazy-json`
**Created**: 2026-12-02
**Status**: Fixed
**Affected project(s)**: ms-personal-routine-manager
**Input**: Bug report: AI-project-docs/bugs/bug-0006.MD (plus `/api/users/{id}/onboarding/complete`, which breaks sign-in in prod)

## 1. Report

**Expected behavior**: Routine endpoints and the onboarding status work with `spring.jpa.open-in-view: false`.

**Actual behavior**: 500 "Could not write JSON: Cannot lazily initialize collection ... (no session)": controllers return JPA entities, so Jackson reads lazy lists after the transaction ended. The error text also reached the UI (class names).

**Environment**: `prod` profile (open-in-view off).

**Severity**: High (UI calls onboarding status right after login)

## 2. Reproduction

**Smallest reproduction**: `spring.jpa.open-in-view: false` in `application-test.yml`, then `./gradlew test`.

**Reproduced?**: Yes: 81 of 419 tests failed (H2). 79 × `Status expected:<200> but was:<500>` on routine, daily-routine and onboarding endpoints and the Buddy flows that read them; the new onboarding test failed on own GET/POST (500) and on another user's id (500 instead of 403, no guard); 1 × `BuddyActionsComponentTest.dayChangeFromTheReflectionPageIsRecordedAsBuddy` (`expected: <1> but was: <0>`, Buddy tool hit the same lazy list: bug-0005).

## 3. Investigation

| # | Hypothesis | How it was tested | Result |
|---|------------|-------------------|--------|
| H1 | Entities with lazy `tasks` / `defaultRoutines` serialised after the transaction | Open-in-view off in tests | Confirmed |
| H2 | `GlobalExceptionHandler` echoes `ex.getMessage()` for framework 5xx | Code read | Confirmed |
| H3 | Buddy's update/delete day tools read `routine.getTasks()` with no session (bug-0005) | The one non-500 failure above | Confirmed |

## 4. Root Cause

**Location**: `DefaultRoutineController`, `DailyRoutineController`, `UserController`; `GlobalExceptionHandler.handleExceptionInternal`; `DailyRoutineAiTools.updateDailyTasks/deleteDailyTasks`

**Cause**: Entities returned directly (constitution I); tests ran with open-in-view on, hiding it.

**Blast radius**: Every routine/day read and write endpoint, and sign-in in prod.

## 5. Regression Test

**Test kind**: Component

**Test**: `component/OnboardingStatusComponentTest` (3 tests: own GET/POST 200; other user 403; unknown user 404). The existing routine tests are the regression for the rest, now run with open-in-view off.

## 6. Fix

- Response DTOs `DefaultRoutineView`, `RoutineTaskView`, `DailyRoutineView`, `DailyTaskView` (same JSON as the entities: fields, `HH:mm`, `endTime`, `nextColor`, hidden fields still hidden), built in `RoutineViewService` inside one transaction. Request bodies unchanged.
- `UserController`: returns `OnboardingStatusView(onboardCompleted)` (all the UI reads); both endpoints use `CurrentUserGuard` (404 unknown, 403 other user).
- `GlobalExceptionHandler`: framework 5xx are logged and return "Unexpected error"; 4xx unchanged.
- `application.yml`: excluded `UserDetailsServiceAutoConfiguration` (no more "generated security password" log).
- bug-0005 (small): `DailyRoutineService.tasksOf` reads a day's tasks by query; Buddy's update/delete day tools use it.
- `application-test.yml`: `open-in-view: false`, like prod.

## 7. Verification

- [x] Regression tests pass
- [x] Full suite: H2 419 passed (7 Postgres-only skipped), Postgres 419 passed, 0 failed
- [x] "generated security password" appears before the exclusion, gone after
