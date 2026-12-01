# Bugfix: Schema doesn't enforce email uniqueness, user ownership or required links

**Bugfix Branch**: `fix/B018-schema-integrity`
**Created**: 2026-12-01
**Status**: Fixed
**Affected project(s)**: ms-personal-routine-manager
**Input**: Bug report: AI-project-docs/bugs/B018.MD (the 3 medium issues from the schema review)

## 1. Report

**Expected behavior**: Email unique (concurrent duplicate sign-up → 409); every `user_id` has an FK to `users`; required links are NOT NULL.

**Actual behavior**: Only code checks email; six `user_id` columns have no FK; six required link columns allow null.

**Environment**: Any profile. Local DB checked 2026-12-01: no duplicate emails, orphans or nulls today.

**Severity**: Medium

## 2. Reproduction

**Smallest reproduction**: N concurrent `POST /api/v1/auth/register` with one email; insert an `activity_record` for an unknown user; insert a `daily_task` with null `daily_routine_id`.

**Reproduced?**: Yes: 6 parallel sign-ups with one email → 6× 201; orphan `activity_record` and null `daily_routine_id` both accepted.

## 3. Investigation

| # | Hypothesis | How it was tested | Result |
|---|------------|-------------------|--------|
| H1 | No unique index on `users.email` | `pg_indexes` | Confirmed |
| H2 | Six tables store `user_id` as a plain UUID with no association, so Hibernate makes no FK | Entity read + `pg_constraint` | Confirmed |
| H3 | `@JoinColumn`/`@Column` without `nullable = false` | Entity read + `information_schema.columns` | Confirmed |

## 4. Root Cause

**Location**: `model/User.java`, the six user-owned entities, `DailyRoutine`, `DefaultRoutine`, `DailyTask`, `RoutineTaskTemplate`; `AuthenticationService.register`

**Cause**: Integrity rules live only in code (check-then-insert, always-set fields); the database doesn't enforce them.

**Blast radius**: Sign-up/login; any row pointing at a missing user; a lost owner or day on plan rows.

## 5. Regression Test

**Test kind**: Integration (PostgreSQL constraints)

**Test**: `integration/SchemaIntegrityIntegrationTest` (3 tests). Removed `SignInComponentTest.refreshForAUserThatNoLongerExistsIsNotAuthenticated`: the FK makes that state impossible.

## 6. Fix

Unique `ux_users_email` + NOT NULL email; 409 on a concurrent duplicate sign-up; read-only `@ManyToOne` for the FK on six tables (no cascade, no user deletion exists); `nullable = false` on required links; prod/local script `db/B018-schema-integrity.sql`. `UserService.createUserAndDefaultRoutine` uses `saveAndFlush` so the violation surfaces inside `register` (→ 409).

## 7. Verification

- [x] Regression test passes (Postgres)
- [x] Full suite: Postgres 416 passed; H2 416 (7 Postgres-only skipped), 0 failed
- [x] Build
- [x] Script applied twice to local DB (idempotent)
