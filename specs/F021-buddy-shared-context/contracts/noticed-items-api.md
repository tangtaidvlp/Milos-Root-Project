# Contract: What Buddy noticed

New `NoticedItemController`. All routes: `CurrentUserGuard` (404 unknown user, 403 another user, 401 no/invalid token, all `ApiError`). Not gated by the `showBuddyNoticed` setting (it only hides the UI).

## `GET /api/v1/users/{userId}/noticed-items`

Read-only. Active items, newest `noticedOn` first.

```json
{
  "items": [
    { "id": "5d1…", "kind": "REPEATED_DROP", "text": "\"Run 6:00\" didn't get done on 4 of the last 7 days. A different time or a shorter version might fit better.", "noticedOn": "2026-11-17" },
    { "id": "8a0…", "kind": "ALWAYS_DONE", "text": "\"Read\" got done every day it was planned (6 of 6). Lovely consistency.", "noticedOn": "2026-11-16" }
  ]
}
```

| Field | Notes |
|---|---|
| `kind` | `REPEATED_DROP` \| `NO_PLAN_DAYS` \| `COMPLETION_CHANGE` \| `ALWAYS_DONE` (UI shows `text`; `kind` only for an icon/label) |
| `text` | plain text, ≤ 300 chars; render as text, never HTML |
| `noticedOn` | ISO date, the user's local day it was noticed |

## `DELETE /api/v1/users/{userId}/noticed-items/{itemId}`

Clears one item → 204. Already cleared → 204 (no change). Item missing or another user's → 404 `Noticed item not found`. Invalid UUID → 400.

## `DELETE /api/v1/users/{userId}/noticed-items`

Clears every active item → 204 (also when there are none).

A cleared item is not deleted: it stays hidden and returns only when the pattern shows up again after the clear ([data-model §1](../data-model.md)).
