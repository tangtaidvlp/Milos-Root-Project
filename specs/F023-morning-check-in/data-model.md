# Data model: F023 Morning check-in

Schema: Hibernate `ddl-auto` in dev/test; prod gets `ms-personal-routine-manager/db/F023-morning-check-in.sql` (idempotent, additive). No backfill (dev phase). Depends on F020 (`users.time_zone`, `users.created_at`) and F022 (one `chat_conversation` per user).

## 1. `buddy_check_in` (new)

One row per user per local day the user visited. It is the claim, the check-in state and the visit record.

| Column | Type | Rules |
|---|---|---|
| `id` | UUID PK | generated |
| `user_id` | UUID, not null | owner; plain column (no JPA relation, like F021 `noticed_item`). Prod FK → `users(id) ON DELETE CASCADE` |
| `check_date` | DATE, not null | user's local day (F020 `UserTimeService.today`); not named `day`: DAY is reserved in H2 |
| `status` | VARCHAR(8), not null | `PENDING`, `POSTED`, `FAILED`, `SKIPPED` (persisted ids, never rename) |
| `attempts` | INTEGER, not null | AI attempts that day; `SKIPPED` = 0 |
| `claimed_at` | TIMESTAMPTZ, not null | `clock.instant()` at insert / last claim |

Unique `ux_buddy_check_in_user_day (user_id, check_date)`, also in the entity's `@Table(uniqueConstraints)` so tests have it. It serves the claim and the "last visit" lookup.

### States

| Row now | Call (setting on) | Result |
|---|---|---|
| none | — | insert `PENDING`, attempts 1 → generate |
| `PENDING`, `claimed_at` ≥ now − claim-timeout | — | not claimed, `posted: false` |
| `PENDING` stale, or `FAILED`, and attempts < max | — | update to `PENDING`, attempts + 1 → generate |
| `FAILED` with attempts = max, `POSTED`, `SKIPPED` | — | not claimed, `posted: false` |
| claimed | AI text (accepted, or template) | append message + `POSTED` in one transaction |
| claimed | AI exception / timeout | `FAILED` |

Setting off: insert `SKIPPED` if no row (duplicate ignored); never generates.

### Last visit

`findFirstByUserIdAndDayLessThanOrderByDayDesc(userId, today)` → its `day`, or none.

## 2. `user_setting` (new key, no DDL)

| Key | Value | Default | Validation |
|---|---|---|---|
| `morningCheckIn` | JSON boolean | `true` | booleans only, else 400 `morningCheckIn must be true or false` |

Persisted key: never rename.

## 3. `chat_message` (F022, no change)

The check-in is a normal `ASSISTANT` message with `page` null in the user's one conversation.

## 4. Per-call values (not stored)

| Type | Fields |
|---|---|
| `CheckInKind` | `DAILY`, `RETURNING` (last visit ≥ 2 days ago), `NEW_USER` (created today, user's zone) |
| `CheckInFacts` | `kind`, `yesterdayDone` (names), `yesterdayDropped` (names; empty unless `DAILY`), `todayFirst` (≤ 3 `{name, start}`), `noPlan` (today has no tasks), `nudge` (first active noticed item text, else `Toward "<goal>"`, else null) |

## 5. Script `db/F023-morning-check-in.sql`

```sql
CREATE TABLE IF NOT EXISTS buddy_check_in (
    id         UUID PRIMARY KEY,
    user_id    UUID        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    check_date DATE        NOT NULL,
    status     VARCHAR(8)  NOT NULL,
    attempts   INTEGER     NOT NULL,
    claimed_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT ux_buddy_check_in_user_day UNIQUE (user_id, check_date)
);
```

## 6. Configuration (`application.yml`)

| Key | Default |
|---|---|
| `app.buddy.check-in.claim-timeout` | `2m` |
| `app.buddy.check-in.max-attempts` | `3` |

Reused: `app.ai.timeout`, `app.ai.max-retries`, F021 `app.buddy.context.*`. Not used: `app.ai.rate-limit.*` (FR-010).

## 7. Frontend state

| State | Where | Lifetime |
|---|---|---|
| Last requested `userId|date` | module in `features/buddy-chat/hooks/useMorningCheckIn.ts` | tab |
| Panel open | F022 `AppShell` | until reload / sign-out |
| Pushed check-in message | `features/buddy-chat/utils/buddyMessages.ts` bus (`publishBuddyMessage`, `useBuddyMessages`) | in memory |
