# POST /api/v1/users/{userId}/events

Owner only (`CurrentUserGuard`): 403 otherwise.

Request:

```json
{ "kind": "APP_OPENED" }
```

- `kind` ∈ `APP_OPENED, BUDDY_MESSAGE, BUDDY_UNDONE, REFLECTION_WRITTEN, GOAL_EDITED, ROUTINE_EDITED`; anything else → 400 `ApiError`.
- No other fields are read. Time and local date/time are set by the server.

Response: `204`, also when `APP_OPENED` is skipped by the 30-minute rule.

FE: `recordAppEvent(userId, kind)` in `features/app-events/api/appEvents.ts`, never awaited by the action, errors swallowed.

| Kind | Sent from |
|---|---|
| `APP_OPENED` | `AppShell` mount + tab becomes visible |
| `BUDDY_MESSAGE` | `BuddyChat` after `sendBuddyMessage` succeeds |
| `BUDDY_UNDONE` | `useUndoRedo` undo of a step labelled `BUDDY_CHANGES_LABEL` |
| `REFLECTION_WRITTEN` | `useReflectionMode` after create/update succeeds |
| `GOAL_EDITED` | `PersonalTargetPage` / `GoalProposalCard` after create/update succeeds |
| `ROUTINE_EDITED` | `useDefaultRoutines` after create/update succeeds |
