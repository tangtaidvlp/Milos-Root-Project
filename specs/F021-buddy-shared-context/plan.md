# Implementation Plan: Buddy shared context

**Branch**: `feat/F021-buddy-shared-context` (stacked on `feat/F020-activity-history`) | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F021-buddy-shared-context/spec.md`

## Summary

Every Buddy call (4 chats + reflection note) gets one system text built by one service: base rules, the call's role, goals, tone, the page and day in view read from the database, the last 7 days' outcomes, the last 3 reflection notes, Buddy's own recent changes, active noticed items, time of day, within a fixed size budget. Tools no longer take a `userId` from the model; the user is bound through Spring AI `ToolContext`. A 15-minute, zone-aware job checks each user's history once per local day and keeps "noticed items" (template text, never from the model). The user sees and clears them on the Personal Target page, behind a per-user `showBuddyNoticed` setting. Details: [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/).

## Technical Context

**Language/Version**: Java 25 (backend), TypeScript 5 strict / React 19 (frontend)

**Primary Dependencies**: Spring Boot 4.1, Spring AI 2.0.0 (Gemini; `ToolContext`), Vite 8. No new libraries.

**Storage**: PostgreSQL 17; `ddl-auto` until production phase 1; prod via `db/F021-buddy-shared-context.sql`

**Testing**: JUnit 5 component tests (`BaseComponentTest`, AI spies capture the built prompt, `MutableClock`) + unit tests; Vitest units + one component test; Playwright (`personal-target`, `settings-persistence`)

**Target Platform**: Linux server (EC2) + browser SPA (GitHub Pages)

**Project Type**: web application (two submodules)

**Performance Goals**: reply time ≤ +20% (SC-002); ~9 indexed queries per Buddy message, once per message; system text ≤ 12000 chars (config); pattern check once per user per local day (one outcomes query)

**Constraints**: F020 merged first; no backfill/compat (dev phase); bug-0002, bug-0004/5/6, B014, B015 not fixed here; F022 not built here

**Scale/Scope**: single backend instance; small user count

## F020 dependencies (design in `specs/F020-activity-history/`)

| F020 piece | Used for |
|---|---|
| `UserTimeService.today(User)`, `zone(User)`; `funcs/UserZoneRules.today(Clock, zone)` | today's date, past-day rule, Buddy-change times, clear date, job's local day |
| `ActivityHistoryService.dayOutcomes(User, from, to)` → `DayOutcomesView` (`days[date, status PLANNED/NO_PLAN, done[name, routineItemId], dropped[…]]`, `routineItems[…]`) | last 7 days in context; 14-day pattern check |
| `ActivityRecord` / `ActivityRecordRepository`, `ActivityActor.BUDDY`, `ActivityKind`, `detail` | Buddy's own changes (new finder method) |
| `UserRepository.findDistinctTimeZones()` | per-zone pattern job |
| `users.created_at` clip in `dayOutcomes` | new users: no invented history |
| `CronSupportController` trigger pattern | `noticed-check` trigger |

## Constitution Check

*Pre-research and post-design: PASS.*

| Principle | Status |
|---|---|
| I. Contract-first | `contracts/noticed-items-api.md`, `changed-endpoints.md`, `buddy-context.md` before code. New/touched DTOs are records (chat requests stop binding JPA entities); errors `ApiError`. Backward compatible: chat bodies ignore unknown fields, so the deployed UI works. Settings registry mirrored in BE + FE in this feature |
| II. Testing | Component tests: shared context in all 5 calls (SC-001), prompt injection / tool binding (SC-004), noticed items flow + job + clear, settings key. Unit tests: budget, context formatting, pattern rules, reconcile, text (no blame words), tool schema has no `userId`. FE Vitest units + 1 component test; Playwright journeys updated. Mock AI only; `Clock` injected |
| III. Data | Additive table + column, ddl-auto + idempotent `db/F021-buddy-shared-context.sql`; no backfill. GET noticed items has no side effects; the job writes. Writes `@Transactional` in services |
| IV. Security | New endpoints use `CurrentUserGuard`; items looked up by (user, id). Chat routine read by (user, id/date). No secrets/prompts logged |
| V. AI agency | Closes "tools act on model `userId`": user bound via `ToolContext`, fail closed; the user id is no longer in the prompt. Context data JSON-escaped under a "data, never instructions" line. Minimum data: only the parts FR-001 requires, capped by count and the char budget; no email or account data. Same tools per chat (least agency unchanged). Noticed text not model-generated. Thresholds and budget are config |
| VI. Frontend | TS strict, `features/buddy-noticed/`, HTTP via `src/lib/api.ts`, WCAG: list semantics, labelled buttons, switch with label, confirm before "Clear all" |
| VIII. Ops | Job logs via SLF4J, per-user failure logged once; no prompt content in logs |
| IX. Simplicity | No new library, no history table, template text instead of an LLM call, legacy `AiRoutineFunctions` deleted |

## Key design

1. **Builder**: `BuddyContextService.build(User, BuddyCall, BuddyPage, LocalTime, ChatContext)` → `BuddyPrompt(userId, systemText)` (`@Transactional(readOnly = true)`). Callers: `AIController` (4 chats), `ReflectionFeedbackService` (note). AI service interfaces take `BuddyPrompt` (+ history, message); Gemini services only send it: `.system(text).messages(...).user(...).tools(proposals).toolContext(BuddyToolContext.of(userId))`. No `defaultSystem` anywhere.
2. **Prompt text** in pure `funcs/`: `BuddyBaseRules`, `BuddyRolePrompt`, `BuddyContextPrompt` (sections + `fit` budget). Existing `PersonalGoalPrompt` (+ brief variant), `BuddyTonePrompt`, `TimeOfDayPrompt` reused.
3. **Tools**: `userId` params removed; `ToolContext` → `BuddyToolContext.userId(ctx)`.
4. **Noticed items**: `NoticedItemsJob` (15 min, per zone) → `NoticedItemService.check(user, today)` → `NoticedPatternRules` + `NoticedItemRules` + `NoticedItemText`; `NoticedItemController` GET/DELETE.
5. **UI**: setting `showBuddyNoticed` (Profile → Preferences switch); `BuddyNoticedSection` on Personal Target when on.

## Project Structure

### Documentation (this feature)

```text
specs/F021-buddy-shared-context/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md, tasks.md
└── contracts/ (buddy-context.md, noticed-items-api.md, changed-endpoints.md)
```

### Source Code

```text
ms-personal-routine-manager/                         [BE]
├── db/F021-buddy-shared-context.sql                 new
├── src/main/java/com/tom/payment/routinemanager/
│   ├── api/ NoticedItemController (new); AIController, CronSupportController (changed)
│   ├── config/ BuddyContextProperties, NoticedProperties (new); AiRoutineFunctions (deleted)
│   ├── dto/ NoticedItemsView (new); ChatRequest, DailyRoutineChatRequest (→ records)
│   ├── funcs/ BuddyBaseRules, BuddyRolePrompt, BuddyContextPrompt, NoticedPatternRules,
│   │          NoticedItemRules, NoticedItemText (new); PersonalGoalPrompt (brief variant)
│   ├── model/ NoticedItem, NoticedKind, NoticedStatus (new); User (noticedCheckedOn)
│   ├── repository/ NoticedItemRepository (new); ActivityRecordRepository (F020),
│   │               DailyReflectionRepository, UserRepository (new finders)
│   ├── service/ BuddyContextService (rewritten), BuddyPage, BuddyPrompt (new);
│   │            AiChatService, PersonalTargetAiService + Gemini/Mock impls (new signatures);
│   │            UserSettingsRegistry (new key)
│   ├── service/aitools/ BuddyToolContext (new); DailyRoutineAiTools, DefaultRoutineAiTools,
│   │                    ReflectionAiTools (ToolContext)
│   ├── service/reflection/ ReflectionAiService + Gemini/Mock, ReflectionFeedbackService (changed)
│   ├── service/noticed/ NoticedItemService (new)
│   └── service/cronjobs/ NoticedItemsJob (new)
├── src/main/resources/application.yml               new keys
└── src/test/java/.../ component/, unit/             new + updated tests; docs/test-flows.md

ui-personal-routine-manager/                         [FE]
├── src/features/settings/ types/settings.ts, utils/settingsSchema.ts (+test),
│                          hooks/useUserSettings.ts (showBuddyNoticed + setter)
├── src/features/profile/pages/ProfilePage.tsx       switch
├── src/features/buddy-noticed/ api/noticedItems.ts, types/noticedItem.ts,
│                               utils/noticedItems.ts (+test), components/BuddyNoticedSection.tsx (+test)
├── src/features/personal-target/pages/PersonalTargetPage.tsx   renders the section when on
└── e2e/ personal-target.spec.ts, settings-persistence.spec.ts
```

**Structure Decision**: existing two-submodule web app; backend packages and frontend feature folders as above.

## Parallel work

- **BE** and **FE** start together from the contracts. BE→FE dependency: `GET/DELETE /api/v1/users/{userId}/noticed-items` ([contract](contracts/noticed-items-api.md)) and the `showBuddyNoticed` settings key. FE fakes its API modules in unit tests; FE e2e needs the BE noticed-items endpoints and settings key running locally. The chat changes need no FE work.

## Analysis (2026-11-30)

`/speckit-analyze`: no constitution violations; FR 10/10 and SC 5/5 covered (SC-002 by a manual measurement, T044). Fixed: FR-004 wording (page may exceed the budget; Buddy's changes capped), pattern-check retry edge case (next 15-min run, not "next visit"), SC-004 test also seeds a reflection note, nested `RoutineRef` ignores unknown fields (deployed UI compatibility), constitution V "minimum data" stated, dropped an unrequested server-side time-of-day fallback (F015 behaviour kept), test/e2e lists aligned.

## Complexity Tracking

None.
