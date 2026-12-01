# Contract: Morning check-in (UI)

Builds on F022 [ui-buddy-panel.md](../../F022-unified-buddy-chat/contracts/ui-buddy-panel.md).

## Trigger (`features/buddy-chat/hooks/useMorningCheckIn.ts`, used in `AppShell`)

| When | Action |
|---|---|
| Shell mounts (signed-in, onboarded user) | `postCheckIn(userId)` once for `userId|deviceDate` |
| `visibilitychange` → visible and the device date differs from the last request | `await syncTimeZone(...)` (F020), then `postCheckIn` |
| Same `userId|date` already requested in this tab | no request (covers StrictMode double mount, remounts) |
| Request fails (network, 4xx, 5xx) | nothing shown, no retry in this tab for that date |

`postCheckIn` lives in `features/buddy-chat/api/buddyCheckIn.ts` (POST via `src/lib/api.ts`, body `{localTime: currentLocalTime()}`), parsed by pure `parseCheckInResponse` (bad shape → `{posted: false}`).

## When `posted` is true

1. `publishBuddyMessage(message)` (`features/buddy-chat/utils/buddyMessages.ts`).
2. `AppShell` opens the panel with `openBuddy({ auto: true })`.
3. `BuddyChat` (if already mounted) appends the message via `useBuddyMessages` unless that `seq` is in the thread (pure `appendIfNew(thread, message)`); a message that arrives while the first history page loads is merged after it loads. If not mounted, its first history page contains it.

| Element | Contract |
|---|---|
| Message | normal Buddy bubble in the `role="log"` thread; announced politely; reply with the usual input |
| Focus on auto-open | wide (> 760 px): unchanged; phone (≤ 760 px, `main` inert): "Close Buddy" button |
| Close | as F022 (focus to launcher) |
| Not posted | panel stays as it was (closed after a reload) |

## Setting

Profile → Preferences: `<input type="checkbox" role="switch">` labelled "Morning check-in", on by default, saved via `useUserSettings().setMorningCheckIn` (applies at once, reverts with the F006 save-failure notice on error).
