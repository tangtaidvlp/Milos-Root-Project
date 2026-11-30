# Data model: F022 Unified Buddy chat

Schema: Hibernate `ddl-auto` in dev/test. `ddl-auto: update` can't drop the old NOT NULL `type` column, so **every existing database (local and prod)** gets `ms-personal-routine-manager/db/F022-unified-buddy-chat.sql` before the new backend starts. Dev phase: old chats are deleted, no migration (owner, E002).

## 1. `chat_conversation` (changed)

One per user.

| Column | Change |
|---|---|
| `type`, `default_routine_id`, `routine_date` | dropped |
| `user_id` | now unique: `ux_chat_conversation_user (user_id)` (entity `@Table(uniqueConstraints)` too, so tests have it) |
| `last_message_seq`, `summary_text`, `summarized_through_seq`, `summary_updated_at`, `created_at`, `updated_at` | unchanged |

Dropped indexes: `ux_chat_conv_default`, `ux_chat_conv_daily`, `ux_chat_conv_reflection`, `ux_chat_conv_personal_target`. `ChatConversationType` enum deleted.

## 2. `chat_message` (changed)

| Column | Type | Rules |
|---|---|---|
| `page` | VARCHAR(64), null | user messages only: label of the page in view when sent (`Today 2026-12-04`, `Reflection 2026-12-03`, `Default routine DAILY`, `Personal Target`, `Other`); built by pure `funcs/BuddyPageLabel` from the validated page, never from text. Null for Buddy's messages. Not returned by the history API |

Replay to Gemini (`ChatConversationService.buildContext`): a user message with a page becomes `UserMessage("[" + page + "] " + content)`.

## 3. Script `db/F022-unified-buddy-chat.sql` (idempotent)

```sql
DELETE FROM chat_message;
DELETE FROM chat_conversation;
DROP INDEX IF EXISTS ux_chat_conv_default;
DROP INDEX IF EXISTS ux_chat_conv_daily;
DROP INDEX IF EXISTS ux_chat_conv_reflection;
DROP INDEX IF EXISTS ux_chat_conv_personal_target;
ALTER TABLE chat_conversation DROP COLUMN IF EXISTS type;
ALTER TABLE chat_conversation DROP COLUMN IF EXISTS default_routine_id;
ALTER TABLE chat_conversation DROP COLUMN IF EXISTS routine_date;
CREATE UNIQUE INDEX IF NOT EXISTS ux_chat_conversation_user ON chat_conversation (user_id);
ALTER TABLE chat_message ADD COLUMN IF NOT EXISTS page VARCHAR(64);
```

Run only once at release (the two DELETEs empty the chat on every run).

## 4. Per-message values (not stored)

| Type | Fields | Notes |
|---|---|---|
| `BuddyPageRef` (request) | `kind` (`TODAY`, `REFLECTION`, `DEFAULT_ROUTINE`, `PERSONAL_TARGET`, `OTHER`), `date`, `routineId` | validated by pure `funcs/BuddyPageRules` ([contract](contracts/buddy-chat-api.md)) |
| F021 `BuddyPage` | `Today(date)`, `Reflection(date, view)`, `DefaultRoutine(routineId)`, `PersonalTarget()`, **new** `Other()`; **new** `replyKind()`: `Today` → `DAY_TO_DAY`, others → `DEEP` | built by the controller from the ref (reflection view read-only via `ReflectionService.getView`) |
| `BuddyTurn` (`service/aitools`) | `userId`, `page`, `changes` (ordered `BuddyChange`), `goalTool` (`GoalProposalTool` bound to the user), `toolCalls`, `maxToolCalls` | one per message; in `ToolContext` under `BuddyToolContext.TURN`. `allowToolCall()` → false past the cap. `changeScopes()` → deduped scopes for the response |
| `BuddyChange` | `scope` (`DAY`, `ROUTINE`, `REFLECTION`), `date` (DAY, REFLECTION), `routineType` (ROUTINE: `DAILY`/`WEEKEND`), `summary` (one plain sentence with task names) | recorded by write tools after their service call succeeds |
| `BuddyReply` (changed) | `text`, `goalProposal`, `changes` | `changes` = `turn.changeScopes()` |

## 5. Configuration (`application.yml`)

| Key | Default |
|---|---|
| `app.ai.max-tool-calls` | `8` (in `AiCallProperties`) |

Unchanged and reused: `app.ai.rate-limit.*`, `app.ai.timeout`, `app.ai.max-retries`, `app.chat.compaction-threshold`, `app.chat.history-page-size`, F021 `app.buddy.context.*`.

## 6. Frontend state (not stored on the server)

| State | Where | Lifetime |
|---|---|---|
| Panel open/closed | `AppShell` (`useState`, starts closed) | until full reload or sign-out |
| Thread, scroll position, unsent text | `BuddyChat` inside the always-mounted panel | same |
| Page in view | `features/buddy-chat/utils/buddyPageStore.ts` (module store; `useBuddyPage(page)` sets it, unmount resets to `OTHER`) | current page |
| Buddy changes bus | `features/buddy-chat/utils/buddyChanges.ts` (`publishBuddyChanges`, `useBuddyChanges(handler)`) | in memory |

Removed: `localStorage["milos.chatPanel"]` preference (`CHAT_PANEL_KEY`, `CHAT_PANEL_STATES`).
