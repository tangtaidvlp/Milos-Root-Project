# Implementation Plan: Unified Buddy chat

**Branch**: `feat/F022-unified-buddy-chat` (stacked on F021 → F020) | **Date**: 2026-11-30 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F022-unified-buddy-chat/spec.md`

## Summary

Replace the four per-page chats with one conversation per user and one Buddy panel in the app shell. Each message sends the page in view; F021's context builder turns it into the "page in view" section. One Gemini `ChatClient` with no default tools gets every tool per request (plan, routine, reflection, three new read tools, goal proposal). A per-message `BuddyTurn` in the `ToolContext` records what tools changed: the reply returns those `changes` so the page in view reloads, and when the AI fails after a change the server still answers with the list of changes and stores it. Old chats and per-page chat code are deleted. Details: [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/).

## Technical Context

**Language/Version**: Java 25 (backend), TypeScript 5 strict / React 19 (frontend)

**Primary Dependencies**: Spring Boot 4.1, Spring AI 2.0.0 (Gemini; `ToolContext`), Vite 8, React Router 7. New dev dependency: `@axe-core/playwright` (SC-005).

**Storage**: PostgreSQL 17; `ddl-auto` until production phase 1; every existing DB via `db/F022-unified-buddy-chat.sql`

**Testing**: JUnit 5 component tests (`BaseComponentTest`, `buddyAi` spy, `MutableClock`) + unit tests; Vitest units + one component test (`BuddyPanel`); Playwright journey `buddy-panel` with axe

**Target Platform**: Linux server (EC2) + browser SPA (GitHub Pages)

**Project Type**: web application (two submodules)

**Performance Goals**: per message ~17 indexed queries once (not per round); Gemini rounds = 1 + tool rounds (+1 only when the target is off-page); ≤ 8 tool calls per message (`app.ai.max-tool-calls`); system text ≤ 12000 chars (F021); history page loaded on first panel open only; SC-003 board update ≤ 2 s after the reply (one GET)

**Constraints**: F020 + F021 merged first; dev phase, old chats deleted, no compatibility for removed endpoints (BE and FE release together); bug-0002, B014, B015, bug-0004/5/6 not fixed here; F023 not built

**Scale/Scope**: single backend instance; small user count

## F020 / F021 dependencies

| From | Piece | Used for |
|---|---|---|
| F020 | `UserTimeService.today(User)` | `REFLECTION` future check; past-day rule in tools |
| F020 | `ActivityRecord` actor `BUDDY` written by `DailyRoutineService` from Buddy's day-plan tools | Buddy keeps knowing its plan changes after a failed reply (via F021 `buddyChanges`) |
| F021 | `BuddyContextService.build(User, BuddyCall, BuddyPage, LocalTime, ChatContext)` → `BuddyPrompt(userId, systemText)` | the one system text per message and for the note |
| F021 | `BuddyPage` (`Today`, `Reflection`, `DefaultRoutine`, `PersonalTarget`) | page in view; F022 adds `Other()` and `replyKind()` |
| F021 | `BuddyCall` | F022 merges the four chat values into `CHAT`; `REFLECTION_FEEDBACK` stays |
| F021 | `BuddyRolePrompt.forCall`, `BuddyBaseRules` (+ `BLAME_WORDS`) | one merged chat role; fallback text check |
| F021 | `BuddyToolContext` (`USER_ID`, `of(UUID)`, `userId(ctx)`), tools without `userId` | F022 adds `TURN`, `of(BuddyTurn)`, `turn(ctx)` |
| F021 | `SharedContextComponentTest`, `PromptInjectionComponentTest`, `BuddyToolSchemaTest`, `LocalTimeComponentTest` | re-pointed to the new endpoint / extended to read tools |
| F021 | `ReflectionFeedbackService` building the `REFLECTION_FEEDBACK` prompt | now calls `BuddyAiService.feedback` |

## Constitution Check

*Pre-research and post-design: PASS with the deviations in Complexity Tracking.*

| Principle | Status |
|---|---|
| I. Contract-first | [buddy-chat-api.md](contracts/buddy-chat-api.md), [buddy-tools.md](contracts/buddy-tools.md), [ui-buddy-panel.md](contracts/ui-buddy-panel.md) before code. DTOs are records; errors `ApiError`. Old chat endpoints removed without expand/contract (deviation, owner decision) |
| II. Testing | Component tests: one conversation across pages, page validation + prompt per page, actions from any page via the `buddyAi` spy calling real tools, partial failure, rate limit, compaction, locking. Unit tests: page rules, page label, turn (record, dedupe, cap), fallback text, tool schema. FE: Vitest units for page store, changes bus, reply parsing; `BuddyPanel` component test; Playwright `buddy-panel` journey + axe; touched journeys updated. Mock AI only |
| III. Data | Destructive one-time script (delete chats, drop columns) instead of expand/contract (deviation, dev phase). Read tools and history GET never write. Writes stay `@Transactional` in services |
| IV. Security | `CurrentUserGuard` on both routes; default routine by (user, id); page label server-made; message ≤ 2000 chars; no prompts/messages logged at INFO |
| V. AI agency | User bound via `ToolContext` (F021); all tools in the one chat by owner decision; note has no tools; tool arguments validated as today; cap on tool calls per message; failures: 503 when nothing changed. Storing the exchange after a failure that changed data is a deviation required by FR-006 |
| VI. Frontend | TS strict; `features/buddy-chat/` building block; HTTP via `src/lib/api.ts`; WCAG 2.2 AA per [ui-buddy-panel.md](contracts/ui-buddy-panel.md), checked by axe; tokens only; 320 px |
| VIII. Ops | One `log.warn` per failed AI call (no content); DEBUG only for message text |
| IX. Simplicity | Six AI service classes → three; four conversation kinds → one; per-page chat code, `ChatPanelRail`, chat preference deleted |

## Key design

1. **API**: `BuddyChatController` `POST|GET /api/v1/users/{userId}/buddy/messages`. Flow: guard → `BuddyPageRules.parse` (400s) → page resolve (`DefaultRoutine` owner check 404; `Reflection` view read-only) → rate limit (429) → conversation `getOrCreate(user)` → `buildContext` → F021 `build(user, CHAT, page, localTime, history)` → `BuddyTurn` → `BuddyAiService.chat` → success: append exchange, return `{reply, goalProposal, changes}`; failure/empty: changes ? fallback 200 + append : 503.
2. **AI service**: `BuddyAiService` (`chat`, `feedback`) with `GeminiBuddyAiService` (one client, no defaults) and `MockBuddyAiService`. Deleted: `AiChatService`, `PersonalTargetAiService`, `ReflectionAiService` and their Gemini/Mock impls, `AIController`, old chat DTOs, `ChatConversationType`.
3. **Tools**: F021 tools + `BuddyReadTools`; every tool checks `turn.allowToolCall()`; write tools `turn.record(...)`.
4. **Storage**: one conversation per user; `chat_message.page` label; replay prefixes it.
5. **UI**: `BuddyPanel` in `AppShell`; `BuddyChat` talks to `api/buddyChat.ts`; pages call `useBuddyPage`; hooks subscribe to `useBuddyChanges`; `ReflectionNote` moves into the page; onboarding uses one `BuddyChat`.

## Project Structure

### Documentation (this feature)

```text
specs/F022-unified-buddy-chat/
├── spec.md, plan.md, research.md, data-model.md, quickstart.md, tasks.md
└── contracts/ (buddy-chat-api.md, buddy-tools.md, ui-buddy-panel.md)
```

### Source Code

```text
ms-personal-routine-manager/                              [BE]
├── db/F022-unified-buddy-chat.sql                        new
├── src/main/java/com/tom/payment/routinemanager/
│   ├── api/ BuddyChatController (new); AIController (deleted)
│   ├── config/ AiCallProperties (maxToolCalls)
│   ├── dto/ BuddyMessageRequest, BuddyPageRef, BuddyMessageResponse, BuddyChangeView (new);
│   │        ChatRequest, DailyRoutineChatRequest, ReflectionChatRequest,
│   │        PersonalTargetChatRequest, ChatResponse (deleted)
│   ├── funcs/ BuddyPageRules, BuddyPageLabel, BuddyFallbackReply (new); BuddyRolePrompt (CHAT)
│   ├── model/ ChatConversation, ChatMessage (changed); ChatConversationType (deleted)
│   ├── repository/ ChatConversationRepository (findByUser_Id)
│   ├── service/ BuddyAiService, GeminiBuddyAiService, MockBuddyAiService (new); BuddyCall (CHAT),
│   │            BuddyPage (Other, replyKind), BuddyReply (changes), BuddyContextService (CHAT);
│   │            AiChatService, GeminiAiChatService, MockAiChatService, PersonalTargetAiService,
│   │            GeminiPersonalTargetAiService, MockPersonalTargetAiService (deleted)
│   ├── service/aitools/ BuddyTurn, BuddyChange, BuddyReadTools (new); BuddyToolContext (TURN);
│   │                    DailyRoutineAiTools, DefaultRoutineAiTools, ReflectionAiTools (cap + record)
│   ├── service/chat/ ChatConversationService (one per user, page label, replay prefix)
│   └── service/reflection/ ReflectionFeedbackService (BuddyAiService.feedback);
│                           ReflectionAiService, GeminiReflectionAiService, MockReflectionAiService (deleted)
├── src/main/resources/application.yml                    app.ai.max-tool-calls
└── src/test/java/.../ component/, unit/, integration/, support/BaseComponentTest; docs/test-flows.md

ui-personal-routine-manager/                              [FE]
├── package.json                                           @axe-core/playwright (dev)
├── src/components/layout/ AppShell.tsx, AppShell.css (panel column, inert); ChatPanelRail.tsx (deleted)
├── src/features/buddy-chat/
│   ├── api/buddyChat.ts                                   new: sendBuddyMessage, fetchBuddyHistory
│   ├── types/buddyPage.ts, types/buddyReply.ts            BuddyPage, BuddyChange, BuddyReply.changes
│   ├── utils/buddyPageStore.ts, buddyChanges.ts (+ tests) new
│   ├── utils/buddyReply.ts, chatHistory.ts (+ tests)      changes parsing; onboarding wrapper removed
│   └── components/BuddyChat.tsx, BuddyPanel.tsx (+ test)  refactor / new
├── src/features/daily/ pages/DailyRoutinePage.tsx, hooks/useDailyPlan.ts, api/dailyRoutineTasks.ts
├── src/features/reflection/ hooks/useReflectionMode.ts, api/reflection.ts
├── src/features/default-routine/ pages/DefaultRoutinePage.tsx, components/DefaultRoutineEditor.tsx,
│                                 hooks/useDefaultRoutines.ts; api/defaultRoutineChat.ts (deleted)
├── src/features/onboarding/ pages/OnboardingPage.jsx, api/completeOnboarding.ts
├── src/features/personal-target/ pages/PersonalTargetPage.tsx; api/personalTargetChat.ts (deleted)
├── src/lib/devicePreference.ts                            chat panel preference removed
└── e2e/ buddy-panel.spec.ts (new); radial-view, personal-target, reflection, undo, today-board (updated)
```

**Structure Decision**: existing two-submodule web app; backend packages and frontend feature folders as above.

## Parallel work

- **BE** and **FE** start together from the contracts. FE fakes `features/buddy-chat/api/buddyChat.ts` in unit/component tests.
- **BE→FE dependency**: the FE e2e journeys need BE `POST|GET /api/v1/users/{userId}/buddy/messages` and the mock `add <name> at HH:mm` running locally. FE must not be released before BE (old endpoints are gone in BE, new ones absent in the deployed BE).
- **F023 hooks (not built here)**: `ChatConversationService.getOrCreate(User)` + an assistant-only append can post the check-in; `AppShell` owns the panel's open state, so F023 adds its "open on check-in" there.

## Analysis (2026-11-30)

`/speckit-analyze`: FR 11/11 and SC 5/5 covered (SC-001/SC-002 behaviour by live-Gemini scripts, T041/T058; their context path by component tests). Constitution deviations only those in Complexity Tracking. Fixed: FR-009 had no task (reflection note would vanish with the reflection chat) → T025 moves `ReflectionNote` into the page, T027 updates `reflection.spec`; sign-out edge case untested → T027; FE history paging (FR-007) untested → T023; message validation split between DTO and controller → controller only (T017); two-tabs edge case wording in spec made testable ("after a page reload"); research/contract mismatch on `inert`; quickstart script ownership → T041.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| III: chats deleted and columns dropped in one step (no expand/contract) | Owner: dev phase, no in-flight data; one conversation key | Keeping old columns/rows leaves dead NOT NULL `type` that blocks inserts under `ddl-auto: update` |
| I: old chat endpoints removed without a compatibility period | Owner: remove dead per-page chat code; BE + FE released together | Keeping 8 old routes means keeping four conversation kinds and three AI services |
| V: exchange stored after an AI failure when data changed | FR-006: the user must be told and Buddy must remember | Returning 503 hides committed changes (the epic's finding) |
| New dev dependency `@axe-core/playwright` | SC-005 needs an automated WCAG 2.2 AA check | Hand-written role/label assertions don't cover contrast, names, landmarks |
