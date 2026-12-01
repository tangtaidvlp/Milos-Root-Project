# Bugfix: Parallel loads create duplicate day plans; the day then fails

**Bugfix Branch**: `fix/B017-fix-duplicate-day-plans`
**Created**: 2026-12-01
**Status**: Fixed
**Affected project(s)**: ms-personal-routine-manager
**Input**: Bug report: AI-project-docs/bugs/B017.MD (filed as B015; renumbered, B015 was taken)

## 1. Report

**Expected behavior**: At most one daily routine per (user, date) and one default routine per (user, type). Concurrent "get or create" returns the same routine to every caller.

**Actual behavior**: Two concurrent requests both insert. Then `findByUserAndDate` returns 2 rows → `IncorrectResultSizeDataAccessException` → 500 on every read of that day.

**Environment**: Any profile. Seen in dev: React StrictMode sends two GETs for today on a new user's first load (`useDailyPlan.ts`).

**Severity**: High (Today page and Buddy on Today broken for that day, no self-repair)

## 2. Reproduction

**Smallest reproduction**: N concurrent `GET /api/routine-manager/daily-routine/{userId}?date=<today>` for a new user, on Postgres → more than one `daily_routine` row.

**Reproduced?**: Yes, first run: 8 parallel loads → 8 `daily_routine` rows (and 8 WEEKEND routines), all 200.

## 3. Investigation

| # | Hypothesis | How it was tested | Result |
|---|------------|-------------------|--------|
| H1 | No DB uniqueness on (user_id, date) / (user_id, routine_type) | `pg_indexes` on local DB | Confirmed: only non-unique `ix_daily_routine_user_date`; nothing on `default_routine` |
| H2 | Get-or-create is read-then-insert with no lock | Code read: `DailyRoutineService.createDailyRoutineFromDefault`, `DefaultRoutineService.getOrCreateDefaultRoutine` | Confirmed |
| H3 | Duplicates in local data today | Group-by query | Ruled out: 0 duplicates |

## 4. Root Cause

**Location**: `DailyRoutineService.createDailyRoutineFromDefault` (all daily create paths), `DefaultRoutineService.getOrCreateDefaultRoutine` (WEEKEND), `model/DailyRoutine.java`, `model/DefaultRoutine.java`

**Cause**: Read-then-insert without a lock or unique constraint, so concurrent callers each insert.

**Blast radius**: Today page, task edits/reset/undo, Buddy context on Today, Buddy day tools, morning check-in, reflection; for WEEKEND duplicates: routine page and weekend day creation.

## 5. Regression Test

**Test kind**: Integration (PostgreSQL concurrency)

**Test**: `integration/DayPlanCreateLockingIntegrationTest` (daily + weekend cases). Before fix: `expected: <1> but was: <8>`.

## 6. Fix

Lock the user row (`UserRepository.findLockedById`) on the create path and re-check before inserting; unique constraints `ux_daily_routine_user_date`, `ux_default_routine_user_type`; prod script `db/B017-unique-day-plans.sql`.

## 7. Verification

- [x] Regression test passes (Postgres)
- [x] Full suite: H2 414 passed (4 Postgres-only skipped); Postgres 414 passed
- [x] Build
- [x] `db/B017-unique-day-plans.sql` applied twice to the local DB (idempotent)
