# Contract: Buddy chat API

New controller `BuddyChatController`. Both routes: `CurrentUserGuard.requireUser` (404 unknown user, 403 another user, 401 no/invalid token); every error is an `ApiError`.

## `POST /api/v1/users/{userId}/buddy/messages`

Request (record `BuddyMessageRequest`, `@Valid`):

```json
{
  "message": "move gym to 7",
  "page": { "kind": "TODAY", "date": "2026-12-04" },
  "localTime": "08:05"
}
```

| Field | Rules |
|---|---|
| `message` | required, trimmed, not blank, ≤ 2000 chars |
| `page.kind` | required: `TODAY`, `REFLECTION`, `DEFAULT_ROUTINE`, `PERSONAL_TARGET`, `OTHER` |
| `page.date` | ISO date; required for `TODAY`, `REFLECTION`; ignored otherwise |
| `page.routineId` | UUID; required for `DEFAULT_ROUTINE`; must be the user's routine; ignored otherwise |
| `localTime` | optional `HH:mm` (F015); missing or malformed → ignored, never 400 |

Response 200 (record `BuddyMessageResponse`):

```json
{
  "reply": "Done: gym on Fri 4 Dec now starts at 07:00.",
  "goalProposal": null,
  "changes": [ { "scope": "DAY", "date": "2026-12-04" } ]
}
```

| Field | Notes |
|---|---|
| `reply` | Buddy's text (markdown, rendered sanitised, never raw HTML) |
| `goalProposal` | F013 `GoalProposalView` or null; never stored |
| `changes` | deduped, in first-change order: `{scope: "DAY", date}`, `{scope: "ROUTINE", routineType: "DAILY"|"WEEKEND"}`, `{scope: "REFLECTION", date}`. `[]` when nothing changed |

When Buddy changed data and the AI call then failed or returned no text: still **200**, `reply` = server text listing the changes (`BuddyFallbackReply`), `goalProposal` null, `changes` filled, exchange stored.

Errors (order: guard → body → rate limit → AI):

| Status | `message` | When |
|---|---|---|
| 400 | `message must not be blank` | blank or missing |
| 400 | `message must be at most 2000 characters` | too long |
| 400 | `page is required` | missing page or kind |
| 400 | (Spring's malformed-body message) | unknown `kind`, bad date/UUID format |
| 400 | `page.date is required` | `TODAY`/`REFLECTION` without date |
| 400 | `page.routineId is required` | `DEFAULT_ROUTINE` without id |
| 400 | `You can reflect once the day has happened` | `REFLECTION` after the user's today (F020 `UserTimeService.today`) |
| 404 | `Default routine not found` | routine missing or another user's |
| 429 | (rate-limit message, unchanged) | per-user limits `app.ai.rate-limit.*`; nothing stored, no AI call |
| 503 | `Buddy is unavailable right now` | AI failed and nothing changed; nothing stored |

Stored on 200: the user message (with `page` label) and the reply, as one exchange (`appendExchange`), after the AI call. Compaction runs after commit as today.

## `GET /api/v1/users/{userId}/buddy/messages?before=<seq>&limit=<n>`

Unchanged F004 paging and shape (`ChatHistoryPage`): `{messages: [{seq, role: "user"|"assistant", content, createdAt}], hasMore, nextBefore}`, oldest → newest, `limit` ≤ `app.chat.history-page-size` (20). No conversation yet → empty page; GET never creates one.

## Removed (no compatibility; frontend and backend release together)

`POST /api/ai/chat/default-routine/{userId}`, `POST /api/ai/chat/daily-routine/{userId}`, `POST /api/ai/chat/daily-reflection/{userId}`, `POST /api/ai/chat/personal-target/{userId}` and their `GET …/messages` routes; `AIController`; DTOs `ChatRequest`, `DailyRoutineChatRequest`, `ReflectionChatRequest`, `PersonalTargetChatRequest`, `ChatResponse`.

Unchanged: `POST /api/routine-manager/daily-reflection/{userId}/{date}/feedback` (Buddy's note), goals API (proposal confirm).
