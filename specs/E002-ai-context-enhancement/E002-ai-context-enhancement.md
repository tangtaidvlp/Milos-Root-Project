# E002 – AI context enhancement

**Type**: Epic

## Summary

Buddy must be the one who understand his user the most, every action he does, his data, his routine dropping, his task dropping, no planning, he gotta be the who active ask user, or give user attention at the start of the day when Buddy see him.
Buddy is the assistant here, collect view from data, give user most useful suggestion or advices.
guide people in the right direction based on their goals and targets

## Problem / Motivation

Buddy doesn't understand about his user due context spreading across features and nothing connected.

Today (review 2026-11-30): 4 separate chats (Default routine, Today, Reflection, Personal Target), each with its own history and its own data. The only shared context is goals, tone and time of day. Buddy never sees what the user actually did over past days, what it changed itself last time, or reflection notes. It never starts a conversation.

Review pages: [Buddy context map](https://claude.ai/artifact/3HTrGJx5MRhLuSgzobCW4P) · [Spring AI inside Buddy](https://claude.ai/artifact/6pUoy57yTJ3gQ7ggehoNey)

## Features (by phase)

| Phase | Feature | What it gives | Needs |
|---|---|---|---|
| 1 | [F020 – Activity history](../F020-activity-history/spec.md) | The app records what happens to the plan (done, dropped, changed, by user or Buddy) per the user's own local day | — |
| 2 | [F021 – Buddy shared context](../F021-buddy-shared-context/spec.md) | Every Buddy call gets the same context; Buddy notices patterns; "What Buddy noticed" view with a personal on/off setting | F020 |
| 3 | [F022 – Unified Buddy chat](../F022-unified-buddy-chat/spec.md) | One conversation, one panel on every page, all actions from any page | F021 |
| 3 | [F023 – Morning check-in](../F023-morning-check-in/spec.md) | Buddy speaks first on the first visit of the day | F020, F021, F022 |

## Services affected

- ms-personal-routine-manager (Buddy, activity history, schema)
- ui-personal-routine-manager (unified chat panel, check-in, "What Buddy noticed", time zone)
- Database schema (new history data, user time zone, task ↔ routine item link)

## Out of Scope

- Push, email or other notifications outside the app
- Keeping or migrating the old per-page chat histories (dev phase, no in-flight data)
- Running the backend on more than one instance
- Flyway (arrives with production phase 1)

## Done when

- Me do a business review & technical review

## Notes / Open Questions

Service performance should be considered
Clean architect
Clean code

### Decisions (2026-11-30)

- Unified chat: Buddy can use every action from any page.
- Old chats: ignored and removed; dev phase, no in-flight data (applies to all features).
- Chat UI: one panel available on every page.
- Proactive: morning check-in on the first visit of the day, in-app only.
- "What Buddy noticed": visible to the user, behind a personal on/off setting stored per user.

## Technical review findings (2026-11-30)

Medium, high and critical only. "Goes to" says where it gets fixed.

### Fix after E002, before backend production v1

Owner decision (2026-11-30): these bugs are fixed once E002 is done, as part of backend production v1.

| Sev | Issue | Impact | Goes to |
|---|---|---|---|
| **Critical** | Actuator exposes every endpoint with `env.show-values: always`; port 8080 is published by the tunnel deploy | `/actuator/env` and `/actuator/heapdump` reveal `GEMINI_API_KEY`, DB password, JWT key. Any registered user (no profile) or anyone (`local` profile) | B014 |
| **Critical** | Routine/task endpoints don't check ownership: `GET/POST /daily-routine/{userId}`, add/update/delete tasks by id, default-routine `users/{userId}`, `PUT /{id}`, tasks | Any signed-in user can read or change another user's plan | bug-0002 (open) |
| High | `daily_routine` has no unique (user, date); `default_routine` none on (user, type). "Get or create" runs on every Today load and at midnight | Two parallel loads create duplicates; after that the day returns 500 forever | B015 |
| High | Buddy update/delete tools fail without an open Hibernate session; `prod` can't serialise routines (open-in-view on in dev, off in prod) | Buddy and Today page broken in prod, working in dev | bug-0005, bug-0006 (open) |

### Handled inside E002

| Sev | Area | Issue | Impact | Goes to |
|---|---|---|---|---|
| High | Security | Buddy tools act on the `userId` Gemini passes in | Prompt injection (goal text, summary, message) can target another user | F021 |
| High | Schema | No user time zone; "today", past-day rules and the midnight job use the server clock | On a UTC server, a UTC+7 user's day flips at 07:00 local; check-in and "dropped" detection would be wrong | F020 |
| Medium | Schema | A daily task has no link to the routine item it was copied from | Can't tell which routine item keeps being dropped | F020 |
| Medium | Performance | Each message = 1 + tool rounds Gemini calls, each resending system text + 7 tool schemas; no overall deadline (≈3 min worst case); rate limit counts messages | More context multiplies cost and latency | F021 (bounded context), F022 |
| Medium | Architecture | 6 chat clients, 4 conversation kinds, prompt code duplicated in 3 services; `.system()` drops the plan chat's base rules | Rules missing in 2 chats; every change done 3 times | F021, F022 |
| Medium | Correctness | Buddy's routine context is the copy the browser sent | Stale or forged data drives Buddy's actions | F021 |
| Medium | Correctness | A tool commits, then a later Gemini round fails → 503, chat not saved | User told Buddy failed though data changed; Buddy forgets it | F022 |
| Medium | Performance | Midnight job loops all users at server midnight, one by one | Wrong time for non-server zones; grows with users | F020 |
| Medium | Code quality | `AiRoutineFunctions` (236 lines, 6 beans) unused | Dead tools that could be wired by mistake | F021 (delete) |

### Track separately (not blocking E002)

| Sev | Area | Issue | Impact |
|---|---|---|---|
| Medium | Schema | No indexes on foreign keys (`daily_task.daily_routine_id`, `routine_task_template.default_routine_id`, `reflection_task.daily_reflection_id`, `refresh_tokens.user_id`) | Full scans as data grows; F020 queries hit these, so its plan adds the ones it needs |
| Medium | Schema | Core tables (`users`, `daily_routine`, `daily_task`, `default_routine`, `routine_task_template`, `refresh_tokens`) have no `db/*.sql` script and allow NULL owner/date/name | Invalid or orphan rows; prod schema not reproducible until Flyway |
| Medium | Schema | Chat unique indexes exist only in `db/*.sql`, not in entities | Dev/test lack them; race handling untested (moot after F022) |
| Medium | Security | `users.email` not unique in the DB; register checks then inserts | Parallel sign-ups create duplicates; the user guard matches by email |
| Medium | Security | Refresh tokens stored raw, never rotated; logout doesn't revoke (bug-0004); JWT key in memory (known gap) | DB read = session theft; every restart signs everyone out |
| Medium | Performance | `@ManyToOne` relations are eager by default (`DailyRoutine.user`, `DailyTask.dailyRoutine`, `DefaultRoutine.user`, `ReflectionTask.reflection`, `RoutineTaskTemplate.defaultRoutine`) | Extra queries on every load |
| Medium | Code quality | JPA entities used as request/response bodies (known gap); services throw raw `RuntimeException("…not found")`; cron logs with `System.err` | Mass assignment risk, 500 instead of 404, errors invisible in logs |
