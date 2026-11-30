# Contract: Buddy panel (UI)

## Placement

- `AppShell` renders `BuddyPanel` beside the page `<Outlet>`: every shell page (Today, Default routine, Personal Target, Analytics, Profile) has it; it is never remounted by navigation.
- Onboarding (outside the shell) renders one `BuddyChat` in its aside (page = active tab's routine); the phone board/chat swap there stays.
- Removed: `BuddyChat` in `DailyRoutinePage`, `DefaultRoutinePage`, `PersonalTargetPage`; `ChatPanelRail`; the "Chat with Routine Buddy" floating buttons and "View schedule" buttons on those pages; `milos.chatPanel` preference.

## Launcher and panel

| Element | Contract |
|---|---|
| Launcher | `<button>` "Open Buddy" (`aria-expanded`, `aria-controls="buddy-panel"`), fixed bottom-right, ≥ 44×44 px, hidden while the panel is open on phones |
| Panel | `<aside id="buddy-panel" aria-label="Buddy">`, `hidden` when closed (stays mounted). Header: title "Buddy", Close button `aria-label="Close Buddy"` |
| Wide (> 760 px) | right-hand column of the shell (~380 px); the page area narrows |
| Phone (≤ 760 px) | full screen over the page; `main` is `inert` while open; usable at 320 px with no horizontal scroll |
| Start state | closed after a full reload; history loads on the first open |
| Open | focus moves to the message input |
| Close (button or Escape inside the panel) | focus returns to the launcher |
| Thread | `role="log"` (`aria-live="polite"`), labelled "Buddy conversation"; new replies are announced; "Show earlier messages" and scroll-to-top paging as today (F004) |
| Input | `<input>` labelled "Message Buddy", `maxLength=2000`; Send `aria-label="Send message"` |
| Kept across pages and close/reopen | open state, thread, scroll position, unsent text |
| Errors | 4xx/5xx `ApiError.message` as an error bubble (429 shows its message, as today) |

## Page in view

`useBuddyPage(page)` (in `features/buddy-chat/`): a page calls it with its current `BuddyPage`; unmount resets to `{kind: 'OTHER'}`. The panel sends `currentBuddyPage()` with each message.

| Page | `page` sent |
|---|---|
| Today (plan) | `{kind: 'TODAY', date: selectedDate}` |
| Today with reflection mode on | `{kind: 'REFLECTION', date: selectedDate}` |
| Default routine, Onboarding | `{kind: 'DEFAULT_ROUTINE', routineId: routines[tab].id}` (`OTHER` until loaded) |
| Personal Target | `{kind: 'PERSONAL_TARGET'}` |
| Analytics, Profile | `{kind: 'OTHER'}` (default) |

## Changes → page refresh (FR-005)

After each reply the panel calls `publishBuddyChanges(reply.changes)`. Subscribers (`useBuddyChanges`):

| Hook | Reloads when | How |
|---|---|---|
| `useDailyPlan(date)` | `DAY` with its date | `refresh({label: "Buddy's changes"})` → one undo step (F018) |
| `useReflectionMode(date)` | `REFLECTION` or `DAY` with its date, while reflecting | `refresh()` |
| `useDefaultRoutines` | `ROUTINE` with a loaded tab's type (`DAILY` = Weekday) | recorded reload of that tab, label "Buddy's changes" |
| `PersonalTargetPage` | `GOALS` (FE-only, published by the goal card's `onSaved`) | reload goals |

Goal proposals render `GoalProposalCard` under the reply (unchanged F013 behaviour).

## Reflection note

`ReflectionNote` renders in the Reflection intro area of `DailyRoutinePage` (above the board), not in the chat.
