# Implementation Plan: Morning check-in

**Branch**: `feat/F023-morning-check-in` (stacked on F022 → F021 → F020) | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F023-morning-check-in/spec.md`

## Summary

On the first view of the user's local day, the app shell sends one `POST …/buddy/check-in`. The server claims the day in a `buddy_check_in` row (unique per user and day, race-safe), builds F021's shared context plus a small facts brief, makes one Gemini call with no tools, checks the text (≤ 5 sentences, no blame words, dropped tasks named) or falls back to a fixed template, and posts it as an assistant message in F022's one conversation. The shell opens the panel with it. Failures are silent and retried on the next visit. A `morningCheckIn` setting (default on) turns it off. One new chat tool copies the routine into an empty day. Details: [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/).

## Technical Context

**Language/Version**: Java 25 (backend), TypeScript 5 strict / React 19 (frontend)

**Primary Dependencies**: Spring Boot 4.1, Spring AI 2.0.0 (Gemini), Vite 8, React Router 7. No new libraries.

**Storage**: PostgreSQL 17; `ddl-auto` until production phase 1; prod via `db/F023-morning-check-in.sql`

**Testing**: JUnit 5 component tests (`BaseComponentTest`, F022 `buddyAi` spy, `MutableClock`) + unit tests; Vitest units + component cases; Playwright journey `morning-check-in`

**Target Platform**: Linux server (EC2) + browser SPA (GitHub Pages)

**Project Type**: web application (two submodules)

**Performance Goals**: SC-002 check-in visible ≤ 5 s on 95% of days: request sent right after the shell mounts, page load not blocked; one Gemini round, no tools; ~12 indexed queries once per day per user (F021 context ~9, facts 3); other visits that day: 2 queries, no AI call

**Constraints**: F020 + F021 + F022 merged first; dev phase, no migration/compat; bug-0002, B014, B015, bug-0004/5/6 not fixed here; single backend instance

**Scale/Scope**: small user count; ≤ 1 row per user per visited day

## F020 / F021 / F022 dependencies

| From | Piece | Used for |
|---|---|---|
| F020 | `UserTimeService.today(User)`, `UserTimeService.zone(User)` | the local day; new-user check |
| F020 | `users.created_at` | `NEW_USER` |
| F020 | `ActivityHistoryService.dayOutcomes(User, from, to)` → `DayOutcomesView` | yesterday's done / dropped names |
| F020 | `DailyRoutineService.resetToDefault(User, LocalDate, ActivityActor)` | `copyRoutineToDay` (actor `BUDDY`) |
| F020 (FE) | `syncTimeZone` in `features/settings/hooks/useTimeZoneSync.ts` | zone sent before the re-check on a new day |
| F021 | `BuddyContextService.build(User, BuddyCall, BuddyPage, LocalTime, ChatContext)` → `BuddyPrompt` | check-in system text |
| F021 | `BuddyCall`, `BuddyRolePrompt.forCall`, `BuddyBaseRules.BLAME_WORDS`, `BuddyPage.Today` | new `CHECK_IN` call and role; text check |
| F021 | `NoticedItemRepository.findByUserIdAndStatusOrderByNoticedOnDescIdAsc` | nudge source |
| F021 | `UserSettingsRegistry` boolean pattern (`showBuddyNoticed`), FE `settingsSchema.ts` / `useUserSettings` / Profile switch | `morningCheckIn` setting |
| F022 | `BuddyAiService` / `GeminiBuddyAiService` / `MockBuddyAiService` | new `checkIn(BuddyPrompt, String)` |
| F022 | `ChatConversationService.getOrCreate(User)`, `buildContext`, `appendExchange` pattern | new `appendAssistant`; replay joins same-role turns |
| F022 | `DailyRoutineAiTools`, `BuddyToolContext.turn`, `BuddyTurn.allowToolCall/record`, `BuddyChange.day` | `copyRoutineToDay` tool |
| F022 | `ChatMessageDto`, `POST|GET /api/v1/users/{userId}/buddy/messages` | message shape; replies (FR-007) |
| F022 (FE) | `AppShell` panel open state, `BuddyPanel`, `BuddyChat`, `buddyChanges.ts` bus pattern, `bc/api/buddyChat.ts` | auto-open, append, API module |
| F022 | `BaseComponentTest` `buddyAi` spy, `sendBuddy`, `buddyHistory` helpers | tests |

## Constitution Check

*Pre-research and post-design: PASS.*

| Principle | Status |
|---|---|
| I. Contract-first | [check-in-api.md](contracts/check-in-api.md), [ui-check-in.md](contracts/ui-check-in.md) before code. Records `CheckInRequest`, `CheckInResponse`; `ApiError` for guard errors. Additive: new route, new setting key, new tool. Settings registry mirrored BE + FE in this feature |
| II. Testing | Component tests per flow (first visit, same day, two-devices race, setting off, failure + retry + cap, stale claim, not counted in limits, no plan + copy tool, back after break, new user, evening, zone). Unit tests per rule (facts/kind, brief, text check, template, replay join, settings key, tool schema). FE Vitest units (parse, append, gate, settings) + hook test + panel cases; Playwright `morning-check-in`. Mock AI only; `Clock` injected |
| III. Data | Additive table, ddl-auto + idempotent `db/F023-morning-check-in.sql`; no backfill. The check-in is a POST (writes on explicit intent); no GET writes. Claim + post are short transactions; the AI call runs outside any transaction |
| IV. Security | `CurrentUserGuard`; rows by (user, day) from the server; no client day/zone in the request. AI cost bounded: ≤ 3 attempts per user per day (config), so the endpoint can't loop AI calls although it skips the message limits (FR-010) |
| V. AI agency | Check-in call has no tools. New chat tool is non-destructive (empty day only), bound via `ToolContext`, counted by the F022 cap. Facts brief is server-made, names JSON-escaped under a "data" line. Output checked; failure → nothing stored, no error. No prompt/message content logged at INFO |
| VI. Frontend | TS strict; `features/buddy-chat/` building block; HTTP via `src/lib/api.ts`; effects only for visibility events and the message bus; WCAG: polite live region, no focus theft on wide screens, labelled switch |
| VIII. Ops | One `log.warn` per failed check-in (no content); fallback-to-template logged at DEBUG |
| IX. Simplicity | No job, no polling, no new library; one table that is claim, state and visit record; template reused as mock output |

## Key design

1. **API**: `BuddyCheckInController` `POST /api/v1/users/{userId}/buddy/check-in` → `MorningCheckInService.run(user, localTime)` → `CheckInResponse`.
2. **Claim** (`service/checkin/BuddyCheckInStore`): insert `PENDING` or conditional `UPDATE` (stale `PENDING` / `FAILED` under max attempts); `SKIPPED` when off; `lastVisit` before the claim.
3. **Text**: pure `funcs/CheckInRules` (facts, kind), `CheckInBrief`, `CheckInTextCheck`, `CheckInTemplate`; `BuddyRolePrompt.forCall(CHECK_IN)`; `BuddyAiService.checkIn`.
4. **Post**: one transaction: F022 `getOrCreate` + `appendAssistant` + `POSTED`.
5. **Chat**: `ChatReplayRules.join` in `buildContext`; `copyRoutineToDay` tool.
6. **UI**: `useMorningCheckIn` in `AppShell` → `publishBuddyMessage` + auto-open; `BuddyChat` appends by seq; Profile switch; e2e helper settles the check-in.

## Project Structure

### Documentation (this feature)

```text
specs/F023-morning-check-in/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md, tasks.md
└── contracts/ (check-in-api.md, ui-check-in.md)
```

### Source Code

```text
ms-personal-routine-manager/                              [BE]
├── db/F023-morning-check-in.sql                          new
├── src/main/java/com/tom/payment/routinemanager/
│   ├── api/ BuddyCheckInController (new)
│   ├── config/ CheckInProperties (new)
│   ├── dto/ CheckInRequest, CheckInResponse (new)
│   ├── funcs/ CheckInKind, CheckInFacts, CheckInRules, CheckInBrief, CheckInTextCheck,
│   │          CheckInTemplate, ChatReplayRules (new); BuddyRolePrompt (CHECK_IN)
│   ├── model/ BuddyCheckIn, CheckInStatus (new)
│   ├── repository/ BuddyCheckInRepository (new)
│   ├── service/ BuddyCall (CHECK_IN), BuddyAiService + Gemini/Mock (checkIn), UserSettingsRegistry (key)
│   ├── service/checkin/ MorningCheckInService, BuddyCheckInStore (new)
│   ├── service/chat/ ChatConversationService (appendAssistant, replay join)
│   └── service/aitools/ DailyRoutineAiTools (copyRoutineToDay)
├── src/main/resources/application.yml                    app.buddy.check-in.*
└── src/test/java/.../ component/, unit/; docs/test-flows.md

ui-personal-routine-manager/                              [FE]
├── src/features/buddy-chat/ api/buddyCheckIn.ts (+test), utils/buddyMessages.ts (+test),
│                            hooks/useMorningCheckIn.ts (+test), components/BuddyChat.tsx,
│                            components/BuddyPanel.tsx (+test cases)
├── src/components/layout/AppShell.tsx                    hook + auto-open
├── src/features/settings/ types/settings.ts, utils/settingsSchema.ts (+test), hooks/useUserSettings.ts (+test)
├── src/features/profile/pages/ProfilePage.tsx            switch
└── e2e/ morning-check-in.spec.ts (new), helpers.ts (settle check-in), settings-persistence.spec.ts
```

**Structure Decision**: existing two-submodule web app; backend packages and frontend feature folders as above.

## Parallel work

- **BE** and **FE** start together from the contracts. FE fakes `bc/api/buddyCheckIn.ts` and `features/settings/api/userSettings.ts` in unit/component tests.
- **BE→FE dependency**: FE e2e (`morning-check-in`, updated helpers and journeys) needs BE `POST …/buddy/check-in`, the `morningCheckIn` settings key and `MockBuddyAiService.checkIn` (template) running locally. No other FE task waits for BE. Release order: BE first or together (FE calling a missing route gets 404 and shows nothing).

## Analysis (2026-11-30)

`/speckit-analyze`: FR 10/10 and SC 4/4 covered (SC-001–SC-004 live runs in T046; their logic by component/unit tests). No constitution violations. Fixed: spec "visit" excluded onboarding and FR-005 gap made exact (last visit ≥ 2 days before today); a check-in arriving while the panel's first history page loads could be lost → merged after load (T025, T027, ui contract); e2e helper would hang in `signIn` before onboarding → only `registerAndOnboard` settles the check-in (T029); FR-006 tone not asserted → T016; "next visit" for the retry defined (R9); claim wording (R2); a no-work FE task removed and tasks renumbered.

## Complexity Tracking

None.
