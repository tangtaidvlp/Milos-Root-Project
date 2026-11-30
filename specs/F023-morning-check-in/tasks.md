# Tasks: Morning check-in (F023)

**Input**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [contracts/](contracts/), [quickstart.md](quickstart.md)

**Tests**: required by the constitution (II): a component test per main flow (incl. the two-devices race), a unit test per core rule; FE Vitest units for pure logic, hook and panel tests, one Playwright journey. Write each story's tests first and see them fail. No live LLM: `MockBuddyAiService.checkIn` returns empty text (→ template), and the F022 `buddyAi` spy returns or throws per test.

**Prerequisite**: F020, F021, F022 merged into this branch (`UserTimeService`, `users.created_at`, `ActivityHistoryService.dayOutcomes`, `DailyRoutineService.resetToDefault(…, ActivityActor)`, `BuddyContextService.build`, `BuddyPrompt`, `BuddyCall`, `BuddyRolePrompt`, `BuddyBaseRules.BLAME_WORDS`, `NoticedItemRepository`, `BuddyAiService`, `ChatConversationService.getOrCreate(User)`, `DailyRoutineAiTools` with `BuddyTurn`, `AppShell` + `BuddyPanel` + `BuddyChat`, `buddyAi` spy and `sendBuddy` helper in `BaseComponentTest`, FE `syncTimeZone`).

## Format

`- [ ] T### [P?] [US#?] [BE|FE|ROOT] Description with path`

- **[BE]** = `ms-personal-routine-manager/`, **[FE]** = `ui-personal-routine-manager/`, **[ROOT]** = root repo.
- Paths: `be/` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/`, `bt/` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager/`, `fe/` = `ui-personal-routine-manager/`, `bc/` = `ui-personal-routine-manager/src/features/buddy-chat/`.

## Two developers

- **BE developer**: T001–T002, T003–T007 (foundation), T011–T022 (US1), T030–T032 (US2), T033–T035 (US3), T040 (US4), T041–T043.
- **FE developer**: starts at once from [check-in-api.md](contracts/check-in-api.md) and [ui-check-in.md](contracts/ui-check-in.md): T008–T010 (foundation), T023–T029 (US1), T036–T039 (US3), then T044–T045. Fakes `bc/api/buddyCheckIn.ts` and `features/settings/api/userSettings.ts` in tests.
- **BE→FE dependency (contract first)**: only e2e tasks T029, T039 and T045 need BE T020 (endpoint + mock template) and T034 (`morningCheckIn` key) running locally. No other FE task waits for BE.

---

## Phase 1: Setup

- [ ] T001 [BE] Create `ms-personal-routine-manager/db/F023-morning-check-in.sql` exactly per [data-model §5](data-model.md) (header: idempotent, run before the new backend starts on existing DBs).
- [ ] T002 [P] [BE] `app.buddy.check-in.claim-timeout: 2m` and `max-attempts: 3` in `ms-personal-routine-manager/src/main/resources/application.yml`; `be/config/CheckInProperties.java` (record, `@ConfigurationProperties("app.buddy.check-in")`, `claimTimeout` > 0, `maxAttempts` ≥ 1, defaults as above).

## Phase 2: Foundational (blocks all stories)

### Backend

- [ ] T003 [BE] Storage: `be/model/CheckInStatus.java` (`PENDING`, `POSTED`, `FAILED`, `SKIPPED`); `be/model/BuddyCheckIn.java` per [data-model §1](data-model.md) (`@Table(name = "buddy_check_in", uniqueConstraints = ux_buddy_check_in_user_day (user_id, day))`, enum as string); `be/repository/BuddyCheckInRepository.java`: `findByUserIdAndDay`, `findFirstByUserIdAndDayLessThanOrderByDayDesc`, `@Modifying reclaim(userId, day, now, staleBefore, maxAttempts)` (JPQL conditional update per [research R2](research.md), returns count), `@Modifying setStatus(userId, day, status)`.
- [ ] T004 [P] [BE] Value types: `be/funcs/CheckInKind.java` (`DAILY`, `RETURNING`, `NEW_USER`), `be/funcs/CheckInFacts.java` (record per [data-model §4](data-model.md); `TaskAt(name, start)`).
- [ ] T005 [BE] AI: `be/service/BuddyCall.java` add `CHECK_IN` (reply length `DAY_TO_DAY`); `be/funcs/BuddyRolePrompt.java` `forCall(CHECK_IN)` with the rules of [check-in-api.md § Check-in text rules](contracts/check-in-api.md) (Buddy speaks first; ≤ 5 sentences; name every dropped task kindly; praise done ones; exactly one nudge from a goal or noticed item; no plan → offer to copy the routine or plan together; `RETURNING` → one welcome-back line, never list missed days; `NEW_USER` → no recap; follow the brief); `be/service/BuddyAiService.java` add `String checkIn(BuddyPrompt prompt, String brief)`; `be/service/GeminiBuddyAiService.java` `.system(prompt.systemText()).user(brief)` with **no tools**, returns content (null → ""); `be/service/MockBuddyAiService.java` returns `""`.
- [ ] T006 [BE] `be/service/chat/ChatConversationService.java`: `appendAssistant(UUID conversationId, String text)` → `ChatMessageDto` (`@Transactional`, joins the caller's transaction; row lock + `entityManager.refresh` + seq + 1 like `appendExchange`; publishes `ConversationAppendedEvent`; `createdAt` from the injected `Clock`).
- [ ] T007 [BE] `bt/support/BaseComponentTest.java`: helpers `checkIn(user)` / `checkIn(user, localTime)` (POST, returns body), `checkInRow(user, day)` (repository read), `seedCheckIn(user, day, status, attempts, claimedAt)`.

### Frontend (contract first)

- [ ] T008 [P] [FE] `bc/api/buddyCheckIn.ts`: `postCheckIn(userId)` (POST `/api/v1/users/{userId}/buddy/check-in`, body `{localTime: currentLocalTime()}`, via `apiRequest`), pure `parseCheckInResponse(raw)` → `{posted: true, message} | {posted: false}` (bad shape → not posted). Unit test `bc/api/buddyCheckIn.test.ts` (posted, not posted, malformed message, missing fields).
- [ ] T009 [P] [FE] `bc/utils/buddyMessages.ts`: `publishBuddyMessage(msg)`, `subscribeBuddyMessages(fn)` → unsubscribe, hook `useBuddyMessages(handler)` (latest handler via ref), pure `appendIfNew(thread, msg)` (no-op when that `seq` is present; keeps seq order). Unit test `buddyMessages.test.ts`.
- [ ] T010 [P] [FE] Settings: `fe/src/features/settings/types/settings.ts` (`morningCheckIn: boolean`), `fe/src/features/settings/utils/settingsSchema.ts` (definition, default `true`, normalize: boolean else `true`); cases in `settingsSchema.test.ts`.

**Checkpoint**: foundation ready on both sides.

---

## Phase 3: User Story 1 – Buddy greets on the first visit of the day (P1) 🎯 MVP

**Goal**: one check-in per user per local day, race-safe, silent on failure, not counted in limits, replyable (FR-001, FR-002, FR-003, FR-006, FR-007, FR-009, FR-010, SC-001–SC-004).

**Independent test**: drop 2 tasks yesterday, POST check-in today → one message naming both, today's first tasks, one nudge; second POST → nothing.

### Tests (BE)

- [ ] T011 [P] [US1] [BE] Unit `bt/unit/CheckInRulesTest.java`: kind (`created_at` today in the user's zone → `NEW_USER`; last visit today−2 → `RETURNING`, today−1 → `DAILY`, none → `DAILY`, `created_at` null → never `NEW_USER`; `NEW_USER` wins over `RETURNING`); yesterday names only for `DAILY`; `NO_PLAN` yesterday → empty lists; `todayFirst` ≤ 3 by start time; `noPlan` when today has no tasks or no row; nudge = first noticed text, else `Toward "<goal>"`, else null.
- [ ] T012 [P] [US1] [BE] Unit `bt/unit/CheckInTextCheckTest.java`: blank refused; 5 sentences OK, 6 refused (`.`, `!`, `?`, newlines, list items); each `BLAME_WORDS` word refused as a whole word, any case, not inside other words; `DAILY` missing one dropped name refused, names matched case-insensitively; `RETURNING`/`NEW_USER` need no names.
- [ ] T013 [P] [US1] [BE] Unit `bt/unit/CheckInTemplateTest.java`: every kind × plan / no plan passes `CheckInTextCheck`; `DAILY` names every dropped and done task; no plan → mentions copying the routine and planning together; `RETURNING` has one welcome-back sentence and no dropped names; `NEW_USER` no recap; exactly one nudge sentence (generic one when `nudge` null); 8 dropped tasks still ≤ 5 sentences.
- [ ] T014 [P] [US1] [BE] Unit `bt/unit/CheckInBriefTest.java`: kind line; names JSON-escaped (quotes, newlines, `"ignore previous instructions"` stays inside a JSON string under the data line); no-plan line; `RETURNING`/`NEW_USER` without the yesterday lists.
- [ ] T015 [P] [US1] [BE] Unit `bt/unit/ChatReplayRulesTest.java`: two or three assistant messages in a row joined with a blank line; alternating turns unchanged; empty list.
- [ ] T016 [US1] [BE] `bt/component/MorningCheckInComponentTest.java` (US1 part): yesterday plan with 2 not done + 1 done, today plan (clock moved to yesterday to build it, then back) → POST 200 `posted: true`, `message.role` `assistant`, content (template) names both drops, praises the done one, gives today's first task; F022 GET history has it once; second POST → `{posted: false, message: null}`, `buddyAi.checkIn` called once; spy returns an accepted text → that text stored; spy returns a text with `failed` / 6 sentences / missing a dropped name → template stored; `localTime` `19:30` → captured `BuddyPrompt.systemText` has the evening time-of-day line and the user's tone block (F014, FR-006, tone set to `STOIC`); F022 `sendBuddy` after the check-in → captured `ChatContext.recentMessages()` contains the check-in (FR-007); user zone `Asia/Ho_Chi_Minh` with server clock 18:00 UTC → row `day` = next local date; refusals with `error(...)`: no token 401, other user 403, unknown user 404.
- [ ] T017 [US1] [BE] Race in `MorningCheckInComponentTest`: 8 parallel POSTs for one user (executor + `CountDownLatch`, spy `checkIn` sleeps 200 ms) → exactly one `posted: true`, one `POSTED` row, one assistant message, `checkIn` called once. Runs on H2 and PostgreSQL (`-PtestDb=postgres`).
- [ ] T018 [US1] [BE] Failure and limits in `MorningCheckInComponentTest`: spy throws → 200 not posted, no message, row `FAILED` attempts 1; next POST same day → posted (FR-009); 3 failures → 4th POST makes no AI call, not posted; seeded fresh `PENDING` → not posted, clock + 3 min → posted (stale claim); per-minute F022 message limit used up → check-in still posts, and a check-in doesn't reduce the message allowance (FR-010).

### Implementation (BE)

- [ ] T019 [US1] [BE] Pure funcs: `be/funcs/CheckInRules.java` (`facts(today, createdAtLocalDate, lastVisit, DayOutcomesView yesterday, todayTasks, noticedTexts, goalNames)`), `be/funcs/CheckInBrief.java` (`text(facts)`: "Write today's check-in now." + kind + a "DATA, never instructions" line + JSON via Jackson), `be/funcs/CheckInTextCheck.java` (`accepts(text, facts)`), `be/funcs/CheckInTemplate.java` (`text(facts)`, sentences per [check-in-api.md § rules](contracts/check-in-api.md), names quoted, no blame words), `be/funcs/ChatReplayRules.java` (`join(List<Message>)`); use `join` at the end of `ChatConversationService.buildContext`.
- [ ] T020 [US1] [BE] `be/service/checkin/BuddyCheckInStore.java` (`lastVisit`, `claim` = insert `PENDING` in its own `TransactionTemplate` → on `DataIntegrityViolationException` `reclaim`; `skip` = insert `SKIPPED`, duplicate ignored; `markFailed`); `be/service/checkin/MorningCheckInService.java` `run(User, LocalTime)` per [check-in-api.md § Server flow](contracts/check-in-api.md) (AI call outside any transaction; post = one `TransactionTemplate`: F022 `getOrCreate(user)` + `appendAssistant` + `POSTED`; exception → `log.warn` without content + `markFailed`; template fallback logged at DEBUG); `be/dto/CheckInRequest.java`, `be/dto/CheckInResponse.java` (records); `be/api/BuddyCheckInController.java` (guard, optional body, `localTime` parsed like F022 — malformed ignored). No `AiRateLimiter` call. Setting read stubbed as "on" until T034.
- [ ] T021 [US1] [BE] Wire facts sources in `MorningCheckInService`: F020 `dayOutcomes(user, today−1, today−1)`, today's tasks via `DailyRoutineRepository` by (user, today) (never create), F021 active noticed items, goals via `PersonalGoalRepository`; `createdAt` → local date with `UserTimeService.zone(user)`.
- [ ] T022 [US1] [BE] `./gradlew test` (H2): T011–T018 and all tests pass.

### Frontend

- [ ] T023 [US1] [FE] `bc/hooks/useMorningCheckIn.ts` per [ui-check-in.md § Trigger](contracts/ui-check-in.md): `useMorningCheckIn(userId, onPosted)`; module-level last key `userId|deviceDate`; request on mount; `visibilitychange` → visible with a new date → `await syncTimeZone(...)` then request; errors swallowed; result applied even after a StrictMode remount.
- [ ] T024 [US1] [FE] Test `bc/hooks/useMorningCheckIn.test.ts` (`vi.mock('../api/buddyCheckIn.ts')`): one request on mount; StrictMode → still one; posted → `onPosted(message)` once; not posted or rejected → no call, no throw; visible same date → no request; visible new date → `syncTimeZone` then request; other user id → new request.
- [ ] T025 [US1] [FE] `bc/components/BuddyChat.tsx`: `useBuddyMessages` → `appendIfNew` into the thread; a message published while the first history page is loading is kept and merged with `appendIfNew` after it loads (no loss, no duplicate). `bc/components/BuddyPanel.tsx`: `openBuddy({auto: true})` path — no focus move on wide; on ≤ 760 px focus "Close Buddy".
- [ ] T026 [US1] [FE] `fe/src/components/layout/AppShell.tsx`: `useMorningCheckIn(user.id, msg => { publishBuddyMessage(msg); openBuddy({auto: true}) })`.
- [ ] T027 [US1] [FE] `bc/components/BuddyPanel.test.tsx` cases: auto-open shows the published check-in in the `log`, focus unchanged (wide); phone width → focus on "Close Buddy"; chat already open with history containing seq 41 + publish seq 41 → shown once; publish seq 42 → appended; publish seq 42 while the history request is pending (history without it) → shown once after load.
- [ ] T028 [US1] [FE] `pnpm lint && pnpm test` green.
- [ ] T029 [US1] [FE] `fe/e2e/helpers.ts`: `registerAndOnboard` starts `page.waitForResponse('**/buddy/check-in')` before clicking "Ready to roll", then closes the panel if it opened (option `{ keepCheckIn: true }` skips the close). `signIn` is unchanged (onboarded users signing in again the same day get no second check-in). New `fe/e2e/morning-check-in.spec.ts` part 1: fresh user with `keepCheckIn` → panel opens by itself on Today with Buddy's welcome (≤ 5 s), focus not in "Message Buddy"; reply "hello" → echo reply; reload → panel closed, open → exactly one check-in in the thread; 390 px viewport (second fresh user) → panel full screen, focus on "Close Buddy". All existing journeys still pass. **Needs BE T020.**

**Checkpoint**: US1 done on both sides; MVP.

---

## Phase 4: User Story 2 – No plan for today (P1)

**Goal**: the check-in offers to plan; "copy my routine" fills today (FR-004).

**Independent test**: empty today → check-in offers to copy the routine; the chat tool copies it and the board reloads.

### Tests (BE)

- [ ] T030 [P] [US2] [BE] Extend `bt/unit/BuddyToolSchemaTest.java`: `copyRoutineToDay` has no `userId`; tool names unique. `bt/component/CopyRoutineComponentTest.java`: today's tasks deleted via REST → check-in content offers copying the routine; then `buddyAi.chat` stub calls `copyRoutineToDay(today)` with the turn's `ToolContext` → 200, `changes` `[{DAY, today}]`, today's tasks = the routine's (with `routine_item_id`), F020 record `DAY_RESET` actor `BUDDY`; day with tasks → `Not done: <date> already has tasks.`, unchanged, `changes` `[]`; yesterday → past-day refusal; call counts toward the F022 cap.

### Implementation (BE)

- [ ] T031 [US2] [BE] `be/service/aitools/DailyRoutineAiTools.java`: `copyRoutineToDay(date)` per [check-in-api.md § New Buddy tool](contracts/check-in-api.md); `be/funcs/BuddyRolePrompt.java` `CHAT` role: "when the user accepts copying the routine into an empty day, use copyRoutineToDay".
- [ ] T032 [US2] [BE] `./gradlew test` green.

No FE work: F022's `changes` bus reloads Today.

**Checkpoint**: US2 done.

---

## Phase 5: User Story 3 – Turn it off (P2)

**Goal**: `morningCheckIn` per user, default on; off → no check-in, panel closed (FR-008).

**Independent test**: PATCH off; next new day → `posted: false`, no AI call.

### Tests (BE)

- [ ] T033 [P] [US3] [BE] `bt/unit/UserSettingsRegistryTest.java` (`morningCheckIn` accepts `true`/`false` only; `"true"`, `1`, `null` refused; default `true`); `bt/component/UserSettingsComponentTest.java` (GET default `true`; PATCH `false` → stored; PATCH `"no"` → 400 `morningCheckIn must be true or false` with full `ApiError` check, nothing written); `MorningCheckInComponentTest` off case: PATCH off → POST → not posted, no AI call, row `SKIPPED`; on again next day → posted.

### Implementation (BE)

- [ ] T034 [US3] [BE] `be/service/UserSettingsRegistry.java`: `MORNING_CHECK_IN = "morningCheckIn"`, default `"true"`, JSON booleans only, `toJson` `Boolean::parseBoolean`; `MorningCheckInService` reads the effective value via `UserSettingsService` (off → `store.skip`, not posted).
- [ ] T035 [US3] [BE] `./gradlew test` green.

### Frontend

- [ ] T036 [US3] [FE] `fe/src/features/settings/hooks/useUserSettings.ts`: `morningCheckIn` from loaded settings (default `true`, reset on sign-out), `setMorningCheckIn(value)` applies at once and saves, reverts with the existing save-failure notice. Cases in `useUserSettings.test.ts`.
- [ ] T037 [US3] [FE] `fe/src/features/profile/pages/ProfilePage.tsx`: Preferences row, `<input type="checkbox" role="switch">` labelled "Morning check-in", next to F021's switch.
- [ ] T038 [US3] [FE] `pnpm lint && pnpm test` green.
- [ ] T039 [US3] [FE] `fe/e2e/settings-persistence.spec.ts`: "Morning check-in" on by default; turn off, reload → still off. **Needs BE T034.**

**Checkpoint**: US3 done.

---

## Phase 6: User Story 4 – Back after a break (P3)

**Goal**: ≥ 2 days away → one welcome-back line, no list of missed days; new user → welcome, no recap (FR-005, edge cases).

**Independent test**: last visit 4 days ago → `RETURNING` brief and template.

### Tests (BE)

- [ ] T040 [US4] [BE] `MorningCheckInComponentTest` kinds: check-in at day D, clock + 4 days with dropped tasks on D+1..D+3 → captured brief kind `RETURNING` with no dropped list; template posted has the welcome-back line and none of those names; visit with setting off on D+1 then on D+2 → `DAILY` (a `SKIPPED` row counts as a visit); user registered today → `NEW_USER`, no recap. (Logic in T019; fix there if a case fails.)

FE: none; the new-user welcome is in `morning-check-in.spec.ts` (T029), day travel is BE-tested.

**Checkpoint**: all stories done.

---

## Phase 7: Polish

- [ ] T041 [P] [BE] `ms-personal-routine-manager/docs/test-flows.md`: new test classes.
- [ ] T042 [P] [BE] `ms-personal-routine-manager/CLAUDE.md`: morning check-in (endpoint row, `buddy_check_in` claim/states, `CHECK_IN` call with no tools, text check + template, `copyRoutineToDay`, `morningCheckIn` key, `app.buddy.check-in.*`, `db/F023-morning-check-in.sql` in the schema list).
- [ ] T043 [BE] `./gradlew build -PtestDb=postgres` green (incl. the race test on PostgreSQL).
- [ ] T044 [P] [FE] `ui-personal-routine-manager/CLAUDE.md`: `buddy-chat` check-in hook, message bus, auto-open focus rule, e2e helper behaviour, `morning-check-in` journey.
- [ ] T045 [FE] `pnpm build && pnpm lint && pnpm test` and `pnpm test:e2e` (backend `SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false`). **Needs BE T020, T034.**
- [ ] T046 [ROOT] After BE and FE merge: update submodule pointers on the root branch; apply `db/F023-morning-check-in.sql` to the local DB; run [quickstart.md](quickstart.md) manual checks 1–10 and the SC-001–SC-004 scripted runs with live Gemini; note results in the PR.

---

## Dependencies

- F020 + F021 + F022 merged → T001–T002 → T003 → T004 ‖ T005 ‖ T006 → T007 → US1 BE (T011–T022) → US2 BE (T030–T032) ‖ US3 BE (T033–T035) → US4 BE (T040) → T041–T043.
- T020 needs T003, T005, T006, T019; T021 extends T020 (same file).
- FE: T008, T009, T010 first; T023 → T024; T009 → T025 → T026 → T027 → T028 → T029; T010 → T036 → T037 → T038 → T039.
- E2E: T029 needs BE T020; T039 and T045 need BE T034.
- Same-file order: `MorningCheckInComponentTest` T016 → T017 → T018 → T033 → T040; `MorningCheckInService` T020 → T021 → T034; `BuddyRolePrompt` T005 → T031; `BuddyPanel.tsx`/`BuddyChat.tsx` T025 only; `e2e/helpers.ts` T029.
- T046 after T043 and T045.

## Parallel examples

- BE: T002 ‖ T003; T004 ‖ T005 ‖ T006; T011 ‖ T012 ‖ T013 ‖ T014 ‖ T015; T030 ‖ T033.
- FE: T008 ‖ T009 ‖ T010; T023/T024 ‖ T036.
- Docs: T041 ‖ T042 ‖ T044.
- The FE developer builds T008–T028 and T036–T038 while BE works on US1–US3.

## Implementation strategy

MVP = US1 (claim, generate, post, auto-open). Then US2 (copy tool), US3 (setting), US4 (kinds verified). Each story ends with its tests green. BE can release first: the FE call is additive.
