# Tasks: Unified Buddy chat (F022)

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: required by the constitution (II): a component test per main flow, a unit test per core rule; FE Vitest units for pure logic, one component test for the panel, one Playwright journey with an automated axe check (SC-005), touched journeys updated. Write each story's tests first and see them fail. No live LLM: tool calls are driven through the `buddyAi` spy calling the real tool beans with the turn's `ToolContext`.

**Prerequisite**: F020 and F021 merged into this branch (`UserTimeService`, `ActivityRecord`/`ActivityActor.BUDDY`, `BuddyContextService.build`, `BuddyPrompt`, `BuddyPage`, `BuddyCall`, `BuddyRolePrompt`, `BuddyBaseRules`, `BuddyToolContext`, tools without `userId`, F021 component tests).

## Format

`- [ ] T### [P?] [US#?] [BE|FE|ROOT] Description with path`

- **[BE]** = `ms-personal-routine-manager/`, **[FE]** = `ui-personal-routine-manager/`, **[ROOT]** = root repo.
- Paths: `be/` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/`, `bt/` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/`, `fe/` = `ui-personal-routine-manager/`, `bc/` = `ui-personal-routine-manager/src/features/buddy-chat/`.

## Two developers

- **BE developer**: T001–T002, T004–T009 (foundation), T014–T020 (US1), T028–T030 (US2), T036–T041 (US3), T049–T051 (US4), T053–T055.
- **FE developer**: starts at once from [buddy-chat-api.md](contracts/buddy-chat-api.md) and [ui-buddy-panel.md](contracts/ui-buddy-panel.md): T003, T010–T013, T021–T027 (US1), T031–T035 (US2), T042–T048 (US3), T052 (US4), then T056–T057. Fakes `bc/api/buddyChat.ts` in unit and component tests.
- **BE→FE dependency (contract first)**: only the e2e tasks T027, T048 and T057 need BE T019 (new endpoint) and T040 (mock `add <name> at HH:mm`, `changes`) running locally. No other FE task waits for BE. Release BE and FE together (old endpoints are removed).

---

## Phase 1: Setup

- [X] T001 [BE] Create `ms-personal-routine-manager/db/F022-unified-buddy-chat.sql` exactly per [data-model §3](data-model.md) (header: run once, before the new backend starts, on local and prod DBs; it empties the chat).
- [X] T002 [P] [BE] `app.ai.max-tool-calls: 8` in `ms-personal-routine-manager/src/main/resources/application.yml` and `maxToolCalls` (default 8, ≥ 1) in `be/config/AiCallProperties.java`.
- [X] T003 [P] [FE] Add dev dependency `@axe-core/playwright` (exact version, ≥ 2 weeks old) in `fe/package.json` + `pnpm-lock.yaml`.

## Phase 2: Foundational (blocks all stories)

### Backend

- [X] T004 [BE] Storage: `be/model/ChatConversation.java` (remove `type`, `defaultRoutineId`, `routineDate` and the four factories; add `of(User)`; `@Table(uniqueConstraints = ux_chat_conversation_user (user_id))`); delete `be/model/ChatConversationType.java`; `be/model/ChatMessage.java` add nullable `page` (`VARCHAR(64)`) and a constructor taking it; `be/repository/ChatConversationRepository.java` keep `findByIdForUpdate`, replace the three typed finders with `findByUser_Id(UUID)`.
- [X] T005 [P] [BE] Value types: `be/service/aitools/BuddyChange.java` (record `scope` enum `DAY|ROUTINE|REFLECTION`, `date`, `routineType` (`RoutineTypeEnum`), `summary`; factories `day(date, summary)`, `routine(type, summary)`, `reflection(date, summary)`); `be/service/aitools/BuddyTurn.java` (`userId`, `page`, `goalTool` = `new GoalProposalTool(userId, goals)`, `record(BuddyChange)`, `changes()`, `changeScopes()` deduped by (scope, date, routineType) in first-change order, `allowToolCall()` increments and is false past `maxToolCalls`); `be/service/aitools/BuddyToolContext.java` add `TURN`, `of(BuddyTurn)` (map with `USER_ID` and `TURN`), `turn(ToolContext)` → `Optional<BuddyTurn>`.
- [X] T006 [P] [BE] F021 types: `be/service/BuddyCall.java` replace `DEFAULT_ROUTINE_CHAT`, `DAILY_CHAT`, `REFLECTION_CHAT`, `PERSONAL_TARGET_CHAT` with `CHAT` (in chat, `DEEP`); `be/service/BuddyPage.java` add `Other()` and `replyKind()` (`Today` → `ChatKind.DAY_TO_DAY`, else `DEEP`); `be/service/BuddyContextService.java` use `page.replyKind()` for `CHAT` in the time-of-day block and write `Other` as "a page with no plan data"; `be/funcs/BuddyRolePrompt.java` one `CHAT` role per [buddy-tools.md § Role text](contracts/buddy-tools.md) (merge the four F021 chat roles; keep `REFLECTION_FEEDBACK`); `be/service/BuddyReply.java` add `List<BuddyChange> changes` (`text(...)` → empty list).
- [X] T007 [BE] AI service: `be/service/BuddyAiService.java` (`BuddyReply chat(BuddyPrompt, ChatContext, String message, BuddyTurn)`, `String feedback(BuddyPrompt, ReflectionView)`); `be/service/GeminiBuddyAiService.java` (`spring.ai.active=true`; one `ChatClient` from the builder with no `defaultSystem`/`defaultTools`; chat per [research R3](research.md) with `.tools(dailyRoutineAiTools, defaultRoutineAiTools, reflectionAiTools, buddyReadTools, turn.goalTool()).toolContext(BuddyToolContext.of(turn))`; feedback `.system(...).user("Date: … Comparison: …")` with no tools; returns `new BuddyReply(content, turn.goalTool().proposal().orElse(null), turn.changeScopes())`); `be/service/MockBuddyAiService.java` (`spring.ai.active=false`, `matchIfMissing`): echo `Mock Buddy (<page label>): <message>`, the `add <name> at HH:mm` command on `Today` per [buddy-tools.md § Mock](contracts/buddy-tools.md), note text moved from `MockReflectionAiService`. Depends on T005, T006 and T037 (`BuddyReadTools`; create it as an empty `@Service` here if T037 isn't done yet).
- [X] T008 [BE] `be/service/reflection/ReflectionFeedbackService.java`: call `buddyAi.feedback(prompt, view)`; delete `be/service/reflection/ReflectionAiService.java`, `GeminiReflectionAiService.java`, `MockReflectionAiService.java`.
- [X] T009 [BE] `bt/support/BaseComponentTest.java`: replace the `aiChatService`, `reflectionAi`, `personalTargetAi` spies with one `@MockitoSpyBean BuddyAiService buddyAi`; add helper `sendBuddy(user, message, pageJson)` (POST new route) and `buddyHistory(user)`.

### Frontend (contract first)

- [X] T010 [P] [FE] `bc/types/buddyPage.ts` (`BuddyPage` union per [ui-buddy-panel.md](contracts/ui-buddy-panel.md); `BuddyChange` = `{scope:'DAY', date} | {scope:'ROUTINE', routineType:'DAILY'|'WEEKEND'} | {scope:'REFLECTION', date} | {scope:'GOALS'}`); `bc/types/buddyReply.ts` add `changes: BuddyChange[]`; `bc/utils/buddyReply.ts` parse `changes` (drop malformed items, missing → `[]`) + cases in `buddyReply.test.ts`.
- [X] T011 [FE] `bc/api/buddyChat.ts`: `sendBuddyMessage(userId, message, page)` (POST `/api/v1/users/{userId}/buddy/messages` with `localTime: currentLocalTime()`, parsed with `parseBuddyReply`) and `fetchBuddyHistory(userId, before?)` (GET, `assertChatHistoryPage`), via `apiRequest`.
- [X] T012 [P] [FE] `bc/utils/buddyPageStore.ts`: `currentBuddyPage()` (default `{kind:'OTHER'}`), `setBuddyPage(page)`, hook `useBuddyPage(page)` (effect sets it, cleanup resets to `OTHER`; re-runs when kind/date/routineId change). Unit test `buddyPageStore.test.ts` (default, set, reset).
- [X] T013 [P] [FE] `bc/utils/buddyChanges.ts`: `publishBuddyChanges(changes)`, `subscribeBuddyChanges(fn)` → unsubscribe, hook `useBuddyChanges(handler)` (latest handler via ref); pure `hasDay(changes, date)`, `hasReflection(changes, date)`, `routineTypesIn(changes)`, `hasGoals(changes)`. Unit test `buddyChanges.test.ts` (pub/sub, unsubscribe, empty list publishes nothing, each matcher).

**Checkpoint**: foundation ready on both sides.

---

## Phase 3: User Story 1 – One conversation, everywhere (P1) 🎯 MVP

**Goal**: one conversation per user, one endpoint, one panel in the shell that keeps state across pages (FR-001, FR-002, FR-007, FR-008, FR-010, FR-011, SC-004, SC-005).

**Independent test**: send on Today, go to Personal Target: the message and reply are there; panel stayed open with unsent text.

### Tests (BE)

- [X] T014 [P] [US1] [BE] `bt/component/BuddyChatComponentTest.java` (replaces `ChatHistoryComponentTest` and `PersonalTargetChatComponentTest`: delete both): message with page `TODAY` then `PERSONAL_TARGET` then `OTHER` → 200 `{reply, goalProposal: null, changes: []}`; GET history = 6 messages in order, roles, `hasMore`/`nextBefore` paging with `limit` (FR-007); exactly one `chat_conversation` row for the user; GET before any message → empty page and no row created; user B's GET doesn't show A's messages. Refusals with `error(...)`: no token 401, other user 403, unknown user 404, blank message 400 `message must not be blank`, 2001 chars 400 `message must be at most 2000 characters`; AI throws (spy, no tool call) → 503 `Buddy is unavailable right now` and nothing stored.
- [X] T015 [P] [US1] [BE] Update to the new route and the `buddyAi` spy (behaviour unchanged): `bt/component/AiRateLimitComponentTest.java` (limits count messages on the one conversation, 429 with nothing stored; FR-010), `ChatCompactionComponentTest.java` (threshold reached on the one conversation), `GoalProposalComponentTest.java` (proposal returned once, not stored), F021's `LocalTimeComponentTest.java`, `SharedContextComponentTest.java`, `PromptInjectionComponentTest.java` (send with `page`; capture `BuddyPrompt` from `buddyAi.chat`), `ReflectionComponentTest.java` and `OnboardingComponentTest.java` (drop chat parts; note via `buddyAi.feedback`); `bt/integration/ChatSequenceLockingIntegrationTest.java` (concurrent messages to the one conversation get gap-free seqs; concurrent first messages of a new user create one conversation).

### Implementation (BE)

- [X] T016 [US1] [BE] `be/service/chat/ChatConversationService.java`: keep `find(UUID userId)` (read-only) and `getOrCreate(User)` (race → unique index → re-read); `buildContext(ChatConversation)` (no second conversation read); `appendExchange(conversationId, userText, page, assistantText)` stores `page` on the user message; `getHistory` unchanged. Remove the per-kind methods.
- [X] T017 [P] [US1] [BE] DTOs (records): `be/dto/BuddyPageRef.java` (`kind` enum `TODAY|REFLECTION|DEFAULT_ROUTINE|PERSONAL_TARGET|OTHER`, `LocalDate date`, `UUID routineId`), `be/dto/BuddyMessageRequest.java` (`message`, `page`, `localTime`; message rules checked in the controller after trim so the 400 texts match the contract), `be/dto/BuddyChangeView.java` (`scope`, `date`, `routineType`; `@JsonInclude(NON_NULL)`), `be/dto/BuddyMessageResponse.java` (`reply`, `goalProposal`, `changes`).
- [X] T018 [US1] [BE] `be/api/BuddyChatController.java` per [buddy-chat-api.md](contracts/buddy-chat-api.md) (US1 part: guard, message rules, `OTHER`/`PERSONAL_TARGET` pages, rate limit outside the AI `try`, getOrCreate → buildContext → F021 `build(user, CHAT, page, localTime, history)` → `new BuddyTurn(...)` → `buddyAi.chat` → `appendExchange` → response; AI exception → `log.warn` (no content) → 503; GET history). Message text logged at DEBUG only.
- [X] T019 [US1] [BE] Delete per-page chat code in one change: `be/api/AIController.java`; `be/service/AiChatService.java`, `GeminiAiChatService.java`, `MockAiChatService.java`, `PersonalTargetAiService.java`, `GeminiPersonalTargetAiService.java`, `MockPersonalTargetAiService.java`; DTOs `ChatRequest`, `DailyRoutineChatRequest`, `ReflectionChatRequest`, `PersonalTargetChatRequest`, `ChatResponse`. Fix every compile reference.
- [X] T020 [US1] [BE] `./gradlew test` (H2): T014, T015 and all tests pass.

### Frontend

- [X] T021 [US1] [FE] `bc/components/BuddyChat.tsx`: take `userId`, `greeting`, `renderProposal?`, `tourId?`, `inputRef?`; history via `fetchBuddyHistory`, send via `sendBuddyMessage(userId, message, currentBuddyPage())`, then `publishBuddyChanges(reply.changes)`; thread `role="log"` `aria-label="Buddy conversation"`; input labelled "Message Buddy", `maxLength={2000}`; remove `onSend`, `loadHistory`, `onAfterSend`, `topSlot`, `compactHeader`, `panelId`, `onHide`, `focusHideButton`, `isHidden`, `title`/`subtitle`/`placeholder` props (one text each). `bc/utils/chatHistory.ts`: remove `ONBOARDING_WRAPPER` and its test cases.
- [X] T022 [US1] [FE] `bc/components/BuddyPanel.tsx` per [ui-buddy-panel.md](contracts/ui-buddy-panel.md): launcher "Open Buddy" (`aria-expanded`, `aria-controls="buddy-panel"`), `<aside id="buddy-panel" aria-label="Buddy" hidden={!open}>` with "Close Buddy"; `BuddyChat` mounted on first open and kept mounted; open → focus input; Close/Escape → focus launcher; scroll position kept across close/reopen (save `scrollTop` on close, restore on open); goal card via `goalProposalRenderer(() => publishBuddyChanges([{scope:'GOALS'}]))`; `BuddyPanel.module.css` with tokens only, ≥ 44 px launcher, works at 320 px.
- [X] T023 [US1] [FE] Component test `bc/components/BuddyPanel.test.tsx` (`vi.mock('../api/buddyChat.ts')`): closed at start and no history request; open → history loaded, focus in input; send → user bubble, reply in the `log`, `sendBuddyMessage` called with the current page; close and reopen → thread and unsent text kept, focus back on launcher after close; Escape closes; send failure shows the error bubble; 2000-char cap on the input; "Show earlier messages" loads the older page and keeps order (FR-007).
- [X] T024 [US1] [FE] `fe/src/components/layout/AppShell.tsx` + `AppShell.css`: `open` state (starts closed) and `<BuddyPanel key={user.id}>` beside `<main>`; wide: panel column; ≤ 760 px: full screen, `main` `inert` while open; `data-buddy="open|closed"` on `.app-shell`.
- [X] T025 [US1] [FE] Remove per-page chats (SC-004): `fe/src/features/daily/pages/DailyRoutinePage.tsx` (both `BuddyChat`, `ChatPanelRail`, chat FAB, "View schedule", `mobileView`, `chatPanel`); `fe/src/features/default-routine/pages/DefaultRoutinePage.tsx` and `components/DefaultRoutineEditor.tsx` (`chatPanel` prop; `renderAside`/`extraFabs` stay for onboarding); `fe/src/features/personal-target/pages/PersonalTargetPage.tsx` (chat column, `data-mobile-view`, "View goals"); FR-009: `ReflectionNote` moves from the reflection chat's `topSlot` into the reflection intro (`.rf-intro`) of `DailyRoutinePage.tsx`, shown when `reflectionReady`; delete `fe/src/components/layout/ChatPanelRail.tsx`, `fe/src/features/default-routine/api/defaultRoutineChat.ts`, `fe/src/features/personal-target/api/personalTargetChat.ts`, `submitDailyRoutineChat`/`fetchDailyRoutineChatHistory` in `daily/api/dailyRoutineTasks.ts`, `submitReflectionChat`/`fetchReflectionChatHistory` in `reflection/api/reflection.ts`, `sendToBuddy` in `useDailyPlan.ts`/`useDefaultRoutines.ts`, `sendChat` in `useReflectionMode.ts`, `CHAT_PANEL_KEY`/`CHAT_PANEL_STATES`/`ChatPanelState` in `fe/src/lib/devicePreference.ts` (+ test cases); unused `.ob-*`/`.dr-*` chat CSS in `fe/src/App.css` that only the removed markup used.
- [X] T026 [US1] [FE] `fe/src/features/onboarding/pages/OnboardingPage.jsx`: one `BuddyChat` (onboarding greeting, `tourId="routine-buddy"`) in `renderAside` instead of one per tab; `useBuddyPage` with the active tab's routine id; delete `submitOnboardingChat` in `onboarding/api/completeOnboarding.ts`. Walkthrough step targeting `routine-buddy` still works.
- [X] T027 [US1] [FE] Playwright `fe/e2e/buddy-panel.spec.ts` (journey, part 1): on Today open "Open Buddy" → focus in "Message Buddy"; send "hello" → echo reply in the log; type unsent text; go to Personal Target via the sidebar → panel open, both messages and the text kept; no "Chat with Routine Buddy" / "Show Buddy chat" buttons anywhere (SC-004); Close → focus on launcher; reload → panel closed, reopen → messages loaded; **axe** (`@axe-core/playwright`, tags `wcag2a, wcag2aa, wcag21a, wcag21aa, wcag22aa`, `include('#buddy-panel')`) with the panel open at 1440 px and 320 px, light and dark theme → 0 violations (SC-005). Update `fe/e2e/radial-view.spec.ts` (remove "Hide Buddy chat"), `fe/e2e/personal-target.spec.ts` (chat test moves to the panel), `fe/e2e/undo.spec.ts` (open the panel before typing in "Message Buddy"), `fe/e2e/today-board.spec.ts` (width comment), `fe/e2e/reflection.spec.ts` ("Buddy's note" region is on the page, not in the chat). Sign out with the panel open, sign in as a new user → panel closed and none of the first user's messages shown (edge case). **Needs BE T018–T019.**

**Checkpoint**: US1 done on both sides; MVP.

---

## Phase 4: User Story 2 – Buddy knows the page in view (P1)

**Goal**: every message carries the page; Buddy gets it from saved data and the history keeps it (FR-003, SC-001 context, SC-002).

**Independent test**: Today = Friday → the captured prompt's page section is Friday's plan; Reflection Tuesday → Tuesday's reflection.

### Tests (BE)

- [X] T028 [P] [US2] [BE] Unit `bt/unit/BuddyPageRulesTest.java` (each 400 of [buddy-chat-api.md](contracts/buddy-chat-api.md): missing page/kind, `TODAY`/`REFLECTION` without date, `DEFAULT_ROUTINE` without id, `REFLECTION` after today, `REFLECTION` today OK; extra fields ignored per kind) and `bt/unit/BuddyPageLabelTest.java` (all five labels; ≤ 64 chars).
- [X] T029 [US2] [BE] Page part of `bt/component/BuddyChatComponentTest.java`: for `TODAY` Fri (plan with "Gym"), `REFLECTION` Tue (reflection exists), `REFLECTION` with no reflection, `DEFAULT_ROUTINE` (weekend id), `PERSONAL_TARGET`, `OTHER` → captured `BuddyPrompt.systemText` holds that page's saved data / name (F021 section 5) and the `CHAT` role's "ask one short question when unclear" line; Today page uses the day-to-day length rule, others deep. Another user's routine id → 404 `Default routine not found`; future reflection → 400. History replay: send on Today Fri, then on Reflection → the second captured `ChatContext.recentMessages()` starts with `[Today 2026-11-20] …` (SC-001 context).

### Implementation (BE)

- [X] T030 [US2] [BE] `be/funcs/BuddyPageRules.java` (`parse(BuddyPageRef, LocalDate today)` → validated kind/date/id or `ResponseStatusException(400, msg)`), `be/funcs/BuddyPageLabel.java`; `BuddyChatController` resolves `BuddyPage` (`DefaultRoutine` by (user, id) else 404; `Reflection(date, reflectionService.getView(user, date))` read-only; `today` = F020 `UserTimeService.today(user)`) and stores the label; `ChatConversationService.buildContext` prefixes `[label] ` to user messages with a page. `./gradlew test` green.

### Frontend

- [X] T031 [P] [US2] [FE] `fe/src/features/daily/pages/DailyRoutinePage.tsx`: `useBuddyPage(inReflection ? {kind:'REFLECTION', date: selectedDate} : {kind:'TODAY', date: selectedDate})`.
- [X] T032 [P] [US2] [FE] `fe/src/features/default-routine/pages/DefaultRoutinePage.tsx`: `useBuddyPage` with `routines[scheduleMode]?.id` (`OTHER` while unknown).
- [X] T033 [P] [US2] [FE] `fe/src/features/personal-target/pages/PersonalTargetPage.tsx`: `useBuddyPage({kind:'PERSONAL_TARGET'})`.
- [X] T034 [US2] [FE] `BuddyPanel.test.tsx` case: after `setBuddyPage` changes (simulated navigation) the next send carries the new page.
- [X] T035 [US2] [FE] `pnpm lint && pnpm test` green.

**Checkpoint**: US2 done.

---

## Phase 5: User Story 3 – Any action from any page (P1)

**Goal**: every tool from every page, read tools for off-page targets, `changes` returned and the page in view reloads (FR-004, FR-005, SC-003).

**Independent test**: on Personal Target, Buddy adds a weekday routine task → Default routine shows it; on Today, Buddy adds to today → board shows it without reload.

### Tests (BE)

- [X] T036 [P] [US3] [BE] Unit `bt/unit/BuddyTurnTest.java` (record order; `changeScopes` dedupe; cap: 8 allowed, 9th false; config ≥ 1). Extend F021 `bt/unit/BuddyToolSchemaTest.java`: `BuddyReadTools` schemas have no `userId`; all 13 tool names unique.
- [X] T037 [US3] [BE] `be/service/aitools/BuddyReadTools.java` per [buddy-tools.md § Read tool results](contracts/buddy-tools.md) (`@Transactional(readOnly = true)`; plan by (user, date) via `DailyRoutineRepository.findByUserAndDate`, never `getOrCreate`; routine by `findByUserAndRoutineType`; reflection via `ReflectionService.getView`; JSON via Jackson; `allowToolCall` first).
- [X] T038 [US3] [BE] `bt/component/BuddyActionsComponentTest.java` (stub `buddyAi.chat` with `doAnswer` that calls the real tool beans with `BuddyToolContext.of(turn)` then returns text): page `PERSONAL_TARGET` + `addDefaultRoutineTasks` (weekday id from `getDefaultRoutine(DAILY)`) → 200, `changes` `[{ROUTINE, DAILY}]`, task stored; page `REFLECTION` yesterday + `updateDailyTasks` on tomorrow (ids from `getDayPlan`) → `[{DAY, tomorrow}]`, tomorrow changed, F020 record actor `BUDDY`; page `TODAY` + `updateReflectionTasks` → `[{REFLECTION, date}]`; `addDailyTasks` on yesterday → refusal text, no row, `changes` `[]` (past-day rule); `proposeGoal` → `goalProposal` set, goals unchanged (US3-4); `getDayPlan` on a date with no plan → no `daily_routine` row created; 9 tool calls → 9th returns the cap text and only 8 acted; `MockBuddyAiService` (spy real method) `add Yoga at 18:00` on `TODAY` → task "Yoga" 18:00 on that day and `changes` `[{DAY, date}]`.

### Implementation (BE)

- [X] T039 [US3] [BE] `be/service/aitools/DailyRoutineAiTools.java`, `DefaultRoutineAiTools.java`, `ReflectionAiTools.java`: at the start of every tool `BuddyToolContext.turn(ctx)` → `allowToolCall()` else the cap text; after a successful service call `turn.record(...)` with the summary per [buddy-tools.md § Per-tool rules](contracts/buddy-tools.md) (names quoted; routine type from the loaded routine). No change to validation, ownership, past-day rules.
- [X] T040 [US3] [BE] `BuddyChatController`: response `changes` from `reply.changes()` mapped to `BuddyChangeView`; finish `MockBuddyAiService` `add <name> at HH:mm` (T007). `./gradlew test`: T036, T038 and all tests pass.
- [X] T041 [US3] [BE] Write the 20-row SC-002 script and the 5-case SC-001 script into [quickstart.md](quickstart.md) (replace the excerpt).

### Frontend

- [X] T042 [P] [US3] [FE] `fe/src/features/daily/hooks/useDailyPlan.ts`: `useBuddyChanges` → `hasDay(changes, date)` → recorded reload `refresh({label: "Buddy's changes"})` (one undo step, F018), then `onChanged`. Test in `useDailyPlan.test.ts`: matching change reloads and records one step; other date ignored.
- [X] T043 [P] [US3] [FE] `fe/src/features/reflection/hooks/useReflectionMode.ts`: while reflecting, `hasReflection` or `hasDay` for its date → `refresh()`. Test in `useReflectionMode.test.ts`.
- [X] T044 [P] [US3] [FE] `fe/src/features/default-routine/hooks/useDefaultRoutines.ts`: `routineTypesIn(changes)` → recorded reload of the matching tab(s) (`DAILY` = Weekday), label "Buddy's changes".
- [X] T045 [P] [US3] [FE] `fe/src/features/personal-target/pages/PersonalTargetPage.tsx`: `hasGoals` → reload the goals list.
- [X] T046 [US3] [FE] `BuddyPanel.test.tsx` case: a reply with `changes` publishes them once; a confirmed goal card publishes `GOALS`.
- [X] T047 [US3] [FE] `pnpm lint && pnpm test` green.
- [X] T048 [US3] [FE] `fe/e2e/buddy-panel.spec.ts` part 2: on Today send `add Yoga at 18:00` → "Yoga" on the board within 2 s of the reply without reload (SC-003); Undo removes it (one step). **Needs BE T040.**

**Checkpoint**: US3 done.

---

## Phase 6: User Story 4 – Nothing is lost when a reply fails (P2)

**Goal**: changes made before a failure are told, returned and remembered (FR-006).

**Independent test**: tool adds a task, then the AI throws → 200 reply naming the task; next prompt's history has it.

### Tests (BE)

- [X] T049 [P] [US4] [BE] Unit `bt/unit/BuddyFallbackReplyTest.java`: one line per change in order; quotes names as given (markdown-safe plain text); contains none of `BuddyBaseRules.BLAME_WORDS`; one change and many changes.
- [X] T050 [US4] [BE] `bt/component/BuddyPartialFailureComponentTest.java`: stub calls `addDailyTasks` ("Yoga") then throws → 200, `reply` lists `Added "Yoga"…`, `changes` `[{DAY, date}]`, `goalProposal` null, history has the user message + fallback reply; next message's captured `ChatContext` contains the fallback and the captured system text's `buddyChanges` lists "Yoga" (F020/F021); stub returns blank text after a change → same 200 path; stub throws with no change → 503, nothing stored; rate-limit counter counted once.

### Implementation (BE)

- [X] T051 [US4] [BE] `be/funcs/BuddyFallbackReply.java` per [buddy-tools.md § Fallback reply](contracts/buddy-tools.md); `BuddyChatController`: on exception or blank text, `turn.changes()` non-empty → fallback reply, `appendExchange`, 200 with `changes`; else 503 as today. `./gradlew test` green.

### Frontend

- [X] T052 [US4] [FE] `BuddyPanel.test.tsx` case: a 200 fallback reply renders as a normal Buddy message and its `changes` are published (no FE code change expected; fix if the test fails).

**Checkpoint**: all stories done.

---

## Phase 7: Polish

- [X] T053 [P] [BE] `ms-personal-routine-manager/docs/test-flows.md`: new/removed test classes.
- [X] T054 [P] [BE] `ms-personal-routine-manager/CLAUDE.md`: AI integration (one `BuddyAiService`, one client, no default tools, tools per request, read tools, `BuddyTurn`, cap, fallback), chat history (one conversation per user, `page` label, new routes), endpoint table (`/api/v1/users/{userId}/buddy/messages` replaces `/api/ai/chat/**`), schema list `db/F022-unified-buddy-chat.sql`; remove per-chat paragraphs (Personal Target chat, reflection chat client, "one chat per screen").
- [X] T055 [BE] `./gradlew build -PtestDb=postgres` green.
- [X] T056 [P] [FE] `ui-personal-routine-manager/CLAUDE.md`: `buddy-chat` building block (panel in `AppShell`, `useBuddyPage`, `useBuddyChanges`, API), remove per-page chat, F016 chat-rail and onboarding-wrapper notes; reflection note location; e2e list (`buddy-panel`).
- [X] T057 [FE] `pnpm build && pnpm lint && pnpm test` and `pnpm test:e2e -- buddy-panel today-board reflection personal-target undo radial-view` (backend `SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false`). **Needs BE T040.**
- [ ] T058 [ROOT] After BE and FE merge: update submodule pointers on the root branch; apply `db/F022-unified-buddy-chat.sql` to the local DB; run [quickstart.md](quickstart.md) manual checks 1–10 and the SC-001/SC-002 scripts with live Gemini; note results in the PR.

---

## Dependencies

- F020 + F021 merged → T001–T002 → T004 → T005 ‖ T006 → T007 → T008 → T009 → US1 BE (T014–T020) → US2 BE (T028–T030) → US3 BE (T036–T041) → US4 BE (T049–T051) → T053–T055.
- T007 needs T037's class to exist (stub first, fill in T037). T019 must land with T016–T018 (compiles only together).
- FE: T010 → T011 → T021 → T022 → T023/T024 → T025 → T026; T012, T013 before T021; US2 FE T031–T034 after T024; US3 FE T042–T046 after T013; T052 after T046.
- E2E: T027 needs BE T018–T019; T048 and T057 need BE T040.
- Same-file order: `BuddyChatController` T018 → T030 → T040 → T051; `BuddyChatComponentTest` T014 → T029; `BuddyPanel.test.tsx` T023 → T034 → T046 → T052; `DailyRoutinePage.tsx` T025 → T031; `PersonalTargetPage.tsx` T025 → T033 → T045; `buddy-panel.spec.ts` T027 → T048.
- T058 after T055 and T057.

## Parallel examples

- BE: T002 ‖ T004; T005 ‖ T006; T014 ‖ T015 ‖ T017; T028 ‖ T036 ‖ T049 (different files).
- FE: T003 ‖ T010 ‖ T012 ‖ T013; T031 ‖ T032 ‖ T033; T042 ‖ T043 ‖ T044 ‖ T045.
- The FE developer builds all FE through T047 while BE works on US1–US3.

## Implementation strategy

MVP = US1 (one conversation, one panel, old chats gone). Then US2 (page in view), US3 (all tools + page refresh), US4 (fallback). Each story ends with its tests green; BE and FE merge and release together.
