# Contract: user time zone

`PUT /api/v1/users/{userId}/time-zone` (new, `UserSettingsController`)

The UI sends the device's IANA time zone. Used for "today", past-day rules and the midnight job.

## Request

```json
{ "timeZone": "Asia/Ho_Chi_Minh" }
```

| Field | Rules |
|---|---|
| `timeZone` | required, not blank, ≤ 64 chars, accepted by `java.time.ZoneId.of` |

## Responses

| Status | When | Body |
|---|---|---|
| 204 | Stored (or unchanged: no write) | none |
| 400 | missing, blank, too long or unknown zone | `ApiError`, message `Unknown time zone` |
| 401 | no/invalid token | `ApiError` |
| 403 | `{userId}` is another user | `ApiError` |
| 404 | unknown user | `ApiError` |

## UI usage (`ui-personal-routine-manager`)

- Value: `Intl.DateTimeFormat().resolvedOptions().timeZone`; skip when empty.
- Sent in `startSession` (sign-in and silent refresh), awaited in parallel with the onboarding-status fetch and before the user is set, so the first Today load already uses it. Failure is logged and ignored.
- Sent again on `visibilitychange` → visible when the device zone differs from the last value sent successfully. Last-sent value is cleared on sign-out.
