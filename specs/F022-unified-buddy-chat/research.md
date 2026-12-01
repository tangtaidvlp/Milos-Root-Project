# Research: F022 Unified Buddy chat

Simplest design that meets the spec (constitution IX). No open questions. Builds on the F020 and F021 designs (`specs/F020-activity-history/`, `specs/F021-buddy-shared-context/`), not yet merged.

## R1 – One conversation per user (FR-001, FR-008)

- **Decision**: Keep the tables `chat_conversation` / `chat_message`, the summary + cursor and `ChatCompactionService` as they are. Drop `type`, `default_routine_id`, `routine_date` and the four partial unique indexes; add unique `(user_id)`. Delete every old row (dev phase, no in-flight data; owner). `ChatConversationType` is deleted. `ChatConversationService` keeps one `getOrCreate(User)` / `find(UUID userId)` pair (race on first message → unique index → re-read, as today).
- **Rationale**: The F004 storage, paging, row lock and compaction already work for one thread; only the "which thread" key changes.
- **Alternatives**: a new `buddy_conversation` table (more code, same result); keeping `type` with one value (dead column).

## R2 – Page in view per message (FR-003, US2)

- **Decision**: Each message carries `page {kind, date?, routineId?}`, kinds `TODAY`, `REFLECTION`, `DEFAULT_ROUTINE`, `PERSONAL_TARGET`, `OTHER` (Profile, Analytics). The controller maps it to F021's `BuddyPage` (`Today(date)`, `Reflection(date, view)`, `DefaultRoutine(routineId)`, `PersonalTarget()`, plus new `Other()`), and F021's `BuddyContextService.build` writes the "page in view" section from saved data. The user message is stored with a short server-made label (`Today 2026-12-04`, `Reflection 2026-12-03`, `Default routine WEEKEND`, `Personal Target`, `Other`) in `chat_message.page`; when history is replayed to Gemini, each user message is prefixed `[<label>] `. So "move it to 7" on Reflection after "gym on Friday" on Today stays understandable (SC-001).
- **Rationale**: The label is built from validated enum + date, never from user text, so it can't inject instructions. One VARCHAR column, no extra query.
- **Default target / unclear target**: role text (R4) says: the page in view is the default target; if the target is unclear, ask one short question.

## R3 – One ChatClient, all tools per request (FR-004)

- **Decision**: One `BuddyAiService` (`GeminiBuddyAiService` / `MockBuddyAiService`) replaces `AiChatService`, `PersonalTargetAiService`, `ReflectionAiService` and their six impls. One `ChatClient` built with **no** `defaultSystem` and **no** `defaultTools`. Chat: `.system(prompt.systemText()).messages(history).user(message).tools(dailyTools, defaultRoutineTools, reflectionTools, readTools, turn.goalTool()).toolContext(BuddyToolContext.of(turn))`. Reflection note: same client, `.system(...).user(...)`, no tools.
- **Rationale**: Verified (epic findings, Spring AI 2.0.0 bytecode): `.tools()` only adds to defaults, so with no defaults each request gets exactly what it passes; `.system()` replaces a single system text. The note keeps zero tools with the same client.
- **Least agency**: the chat has every tool because the owner decided "all actions from any page" (E002 decision 2026-11-30). The note has none.

## R4 – Acting on data not in view (FR-004, US3)

- **Decision**: Three read-only tools in a new `BuddyReadTools` bean: `getDayPlan(date)`, `getDefaultRoutine(type DAILY|WEEKEND)` (DAILY = weekday), `getReflection(date)`. They return the same JSON shape as the F021 page section (ids, names, times), are bound to the user by `ToolContext`, and never create rows (a day with no plan → "no plan saved"; constitution III). Role text (`BuddyRolePrompt.forCall(CHAT)`, merged from F021's four chat roles): page in view = default target; for another day or routine, read it first; the reflection is separate from the plan (on the Reflection page "I skipped reading" changes the reflection); past-day rules; goals are only proposed.
- **Rationale**: Update/delete tools need task ids. Sending every routine and nearby day in each prompt would grow every tool round; a read tool costs one extra Gemini round only when the target is off-page.
- **Alternatives**: always include both default routines + today + tomorrow in the context (≈ +2–4k chars per round, every round).

## R5 – Telling the user what changed when the reply fails (FR-006, US4)

- **Decision**: A per-message `BuddyTurn` (user id, page, change list, goal tool, tool-call count) goes into the `ToolContext`. Every write tool, after its service call succeeds, records a `BuddyChange(scope, date | routineType, summary)` (e.g. `Added "Yoga" to the plan for 2026-12-04`). If the Gemini call then throws, or returns an empty reply:
  - changes recorded → the server builds the reply with pure `funcs/BuddyFallbackReply.text(changes)` ("I made these changes but couldn't finish my reply: …"), stores the exchange (user message + that reply) and returns **200** with `changes`;
  - no changes → **503** `Buddy is unavailable…`, nothing stored (unchanged).
- **Buddy remembers**: the stored fallback reply is in the next prompt's history; plan changes are also F020 `activity_record` rows (actor `BUDDY`) that F021 puts in `buddyChanges`.
- **Why not read F020 records after the failure**: F020 records only day-plan tasks, not default-routine or reflection changes; the in-memory list covers all three and costs 0 queries.
- **Constitution V** ("nothing stored for the failed exchange"): deviation required by FR-006; recorded in plan Complexity Tracking.

## R6 – Page refresh after Buddy's changes (FR-005, SC-003)

- **Decision**: The reply carries `changes: [{scope: DAY, date} | {scope: ROUTINE, routineType} | {scope: REFLECTION, date}]` (deduped, from `BuddyTurn`). The FE publishes them on a small in-memory bus (`features/buddy-chat/utils/buddyChanges.ts`); `useDailyPlan`, `useReflectionMode` and `useDefaultRoutines` reload when a change matches what they show. The plan reload is recorded as one undo step labelled "Buddy's changes" (keeps F018). A goal confirmed from the panel publishes a FE-only `GOALS` change so Personal Target reloads its list.
- **Rationale**: One fetch, only for the data in view; no polling, no websocket.

## R7 – Bounding cost per message (epic finding "Performance", Medium → F022)

- **Decision**: `app.ai.max-tool-calls` (default 8): each tool call (read or write) counts in `BuddyTurn`; past the cap a tool returns `Not done: too many steps in one message. Tell the user what you did and ask them to continue.` without acting. With the existing per-call timeout (30 s) and 1 retry, rounds and time per message are bounded.
- **Per message** (once, not per round): ~17 indexed queries (user, page check, conversation, recent messages, F021 context ~9, append ~5). Gemini rounds: 1 + tool rounds (+1 when a read tool is needed). Payload per round: system text ≤ 12000 chars (F021 budget) + 13 tool schemas + recent messages (≤ compaction threshold 20).
- **Alternatives**: an overall wall-clock deadline (needs cancelling a blocking call mid-tool; more code).

## R8 – One panel on every page (FR-002, FR-011)

- **Decision**: `AppShell` renders `BuddyPanel` (launcher button + `<aside>` panel) next to the `<Outlet>`, so it survives route changes with its thread, scroll position and unsent text. It starts closed after a full reload (spec assumption) and mounts `BuddyChat` (loads history) on first open. Wide screens (> 760 px): a right-hand column; phones: full screen, `main` `inert` while open. Pages register what is in view with `useBuddyPage(page)` (module store, reset to `OTHER` on unmount); the panel reads it at send time. The per-page `BuddyChat` instances, the F016 hide/show rail and `milos.chatPanel` preference, and the phone "chat / View schedule" swaps go away. Onboarding (outside the shell) shows one `BuddyChat` in its aside, page = the active tab's default routine.
- **A11y**: launcher `aria-expanded`/`aria-controls`; on open focus goes to the message input; Escape or Close closes and focus returns to the launcher; the thread is `role="log"` (polite live region) so replies are announced; 24×24 px targets; works at 320 px.
- **Two tabs**: each loads the newest page when its panel first opens; a full reload shows messages from the other tab (edge case "after a refresh at the latest").
- **Sign-out**: `AppShell` unmounts, so the panel and its thread are gone; the page store is reset by unmount.

## R9 – Reflection note stays on the page (FR-009)

`ReflectionNote` moves from the reflection chat's `topSlot` into the Reflection intro area of `DailyRoutinePage`. Its API (`ReflectionFeedbackService`, F021 `REFLECTION_FEEDBACK` call) is unchanged except that it uses `BuddyAiService.feedback`.

## R10 – Onboarding wrapper dropped

The old `Onboarding: [ … ]` message wrapper (and its strip in `chatHistory.ts`) existed to share the default-routine thread. Onboarding now sends page `DEFAULT_ROUTINE` (the active tab) like the Default routine page; F021's page section already shows an empty routine. No old messages remain to strip.

## R11 – Message size

`message` gets a 2000-character cap (400 `message must be at most 2000 characters`; input `maxLength` 2000 in the UI). Constitution IV (validate all input) and V (cost limits); today it is unbounded.

## R12 – Mock AI for the journey (SC-003)

`MockBuddyAiService` answers `add <name> at HH:mm` on a `TODAY` page by calling `DailyRoutineAiTools.addDailyTasks` with the turn's `ToolContext` (precedent: `MockGoalReviewer` refuses "impossible"). Everything else echoes as today. This lets the Playwright journey prove the board updates after Buddy's reply without a live model. Component tests drive other tool calls through the `buddyAi` spy.

## R13 – Automated accessibility check (SC-005)

`@axe-core/playwright` (dev dependency) runs in the Buddy panel journey with tags `wcag2a, wcag2aa, wcag21a, wcag21aa, wcag22aa`, scoped to the open panel, on a wide and a 320 px viewport, in light and dark theme. New dev dependency recorded in plan Complexity Tracking.
