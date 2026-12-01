# Contract: Morning check-in API

New controller `BuddyCheckInController`. `CurrentUserGuard.requireUser` (404 unknown user, 403 another user, 401 no/invalid token); every error is an `ApiError`.

## `POST /api/v1/users/{userId}/buddy/check-in`

Called by the app shell on the first view of a local day (see [ui-check-in.md](ui-check-in.md)). Safe to call many times: it posts at most one check-in per user per local day.

Request (record `CheckInRequest`, body optional):

```json
{ "localTime": "07:42" }
```

| Field | Rules |
|---|---|
| `localTime` | optional `HH:mm` (F015); missing or malformed → ignored, never 400 |

Response 200 (record `CheckInResponse`):

```json
{
  "posted": true,
  "message": { "seq": 41, "role": "assistant", "content": "Morning! Nice work on \"Read\" yesterday. …", "createdAt": "2026-12-01T00:42:10Z" }
}
```

| Field | Notes |
|---|---|
| `posted` | `true` only for the call that posted today's check-in |
| `message` | F004 `ChatMessageDto` of the posted message (same shape as F022 history); `null` when `posted` is false |

`{"posted": false, "message": null}` when: setting `morningCheckIn` is off; today's check-in is posted, in progress on another request, or out of attempts; or the AI failed (FR-009: no error, retried on the next visit).

Errors: only the guard's 401 / 403 / 404. Never 429 (not counted in `app.ai.rate-limit.*`, FR-010) and never 503.

## Server flow

guard → `today = UserTimeService.today(user)` → `lastVisit` → setting off: record `SKIPPED`, return not posted → claim ([data-model §1](../data-model.md)) → not claimed: return not posted → `CheckInRules.facts` → F021 `BuddyContextService.build(user, CHECK_IN, Today(today), localTime, ChatContext.empty())` → `BuddyAiService.checkIn(prompt, CheckInBrief.text(facts))` → `CheckInTextCheck.accepts` else `CheckInTemplate.text(facts)` → one transaction: F022 `getOrCreate(user)` conversation, `appendAssistant`, status `POSTED` → 200 with the message. AI exception → `log.warn` (no content) → `FAILED` → 200 not posted.

## Check-in text rules (`BuddyRolePrompt.forCall(CHECK_IN)` and `CheckInTemplate`)

| Kind | Content (≤ 5 sentences, user's tone, no blame words) |
|---|---|
| `DAILY` | yesterday: praise done tasks, name every dropped task kindly; today: first tasks with times, or the plan offer; exactly one nudge |
| `RETURNING` | one welcome-back line (no list of missed days); today; one nudge |
| `NEW_USER` | a welcome, no recap; today; one nudge |
| any, today has no tasks | today part = offer to plan: copy the routine or plan together |

## New Buddy tool (F022 `DailyRoutineAiTools`, chat only)

| Tool | Rules |
|---|---|
| `copyRoutineToDay(date yyyy-MM-dd)` | user from `ToolContext`; F022 tool-call cap; past day → existing refusal; day has tasks → `Not done: <date> already has tasks.`; else F020 `DailyRoutineService.resetToDefault(user, date, BUDDY)` and `turn.record(BuddyChange.day(date, "Copied the routine into the plan for <date>"))` → reply `changes` `[{scope: "DAY", date}]` |

The check-in call itself has no tools.

## Changed: `GET/PATCH /api/v1/users/{userId}/settings` (F006)

New key `morningCheckIn` (boolean, default `true`). PATCH with a non-boolean → 400 `morningCheckIn must be true or false`, nothing written. Backward compatible (additive key).
