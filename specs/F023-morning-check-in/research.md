# Research: F023 Morning check-in

Simplest design that meets the spec (constitution IX). No open questions. Builds on the F020, F021 and F022 designs (`specs/F020-activity-history/`, `specs/F021-buddy-shared-context/`, `specs/F022-unified-buddy-chat/`), not yet merged.

## R1 – Trigger: one POST from the app shell (FR-001, SC-002)

- **Decision**: The shell calls `POST /api/v1/users/{userId}/buddy/check-in` once after it mounts (after F020's session start has sent the time zone), and again when the tab becomes visible on a new device date. The page loads in parallel; the call does not block it. The server decides everything (setting, day, claim) and generates the check-in in the request (one Gemini round, no tools). If one was posted, the response carries the message; the shell opens the panel and shows it.
- **Rationale**: One request, no polling, no job. Gemini with no tools answers in ~2–4 s, so the check-in is visible within 5 s on most days. POST because it writes (constitution III: reads never write).
- **Alternatives**: a job that prepares check-ins at local midnight (wasted AI calls for users who don't visit, needs a "who visits today" guess); generate async + poll (more code, same latency); write on `GET` history (violates III).

## R2 – Exactly one per local day, race-safe (FR-002, edge "two devices")

- **Decision**: New table `buddy_check_in`, one row per (user, local day), unique `(user_id, day)`. Claim = one atomic statement:
  1. insert the row as `PENDING` (attempts 1) → claimed. Unique violation → step 2;
  2. one conditional `UPDATE … SET status = PENDING, attempts = attempts + 1, claimed_at = now WHERE user, day AND attempts < max AND (status = FAILED OR (status = PENDING AND claimed_at < now − claim-timeout))`; 1 row updated = claimed.
  Only the claimer calls the AI. The message append and `POSTED` are written in one transaction. AI failure → `FAILED` (FR-009: retried on the next visit).
- **Stale claim**: a `PENDING` row older than `app.buddy.check-in.claim-timeout` (2 min; > 30 s timeout × 2 tries) can be re-claimed, so a crash mid-call doesn't block the day.
- **Cost cap**: `app.buddy.check-in.max-attempts` (3 per day). Check-ins don't use the message limits (FR-010), but a broken client can't loop AI calls (constitution IV, V).
- **Day**: F020 `UserTimeService.today(user)` (user's stored zone). Zone change overnight → new local day decides (edge case).
- **Alternatives**: a `users.check_in_day` column with a conditional update (can't keep "failed, retry" and "last visit" stable for retries); an in-memory lock (single instance today, but wrong after a restart mid-call).

## R3 – Last visit and "back after a break" (FR-005, key entity "Last visit")

- **Decision**: The same row records the visit. With the setting off, the call still inserts a `SKIPPED` row (no AI call), so visits are always known. Last visit = newest row with `day < today` (indexed by the unique key), read before the claim, so it is the same on a retry later that day.
- **Break rule**: `days(lastVisit, today) ≥ 2` → `RETURNING` (yesterday was not visited). `= 1` → normal. No earlier row → normal (users from before F023; dev phase, no backfill).
- **New user** (edge case): local date of F020 `users.created_at` = today → `NEW_USER`: welcome + today, no recap. F020 `dayOutcomes` already clips to the account's first day.
- **Retention**: none; ≤ one small row per user per visited day (YAGNI at current scale).

## R4 – What goes into the check-in (FR-003, FR-004, FR-006)

- **Decision**: pure `funcs/CheckInRules.facts(...)` builds `CheckInFacts`: `kind` (`DAILY`, `RETURNING`, `NEW_USER`), yesterday's `done` and `dropped` names (F020 `ActivityHistoryService.dayOutcomes(user, today−1, today−1)`, `DAILY` only), today's first 3 tasks or `noPlan` (`DailyRoutineRepository` by (user, today), never creates the day), and one nudge source (first active F021 noticed item, else first goal, else none).
- **Prompt**: F021 `BuddyContextService.build(user, BuddyCall.CHECK_IN, new BuddyPage.Today(today), localTime, ChatContext.empty())` gives base rules, tone (FR-006), goals, today's plan, last days, noticed items and time of day (evening style). New `BuddyRolePrompt.forCall(CHECK_IN)` holds the check-in rules. The facts go as the user turn, built by pure `funcs/CheckInBrief.text(facts)` (names JSON-escaped; data, never instructions).
- **AI call**: new `BuddyAiService.checkIn(BuddyPrompt, String brief)` on F022's one client, **no tools** (least agency: the check-in only talks). F022 `MockBuddyAiService.checkIn` returns empty text → the template is used (R5), so tests and e2e are deterministic.
- **Alternatives**: no brief, let the model read the context (can't guarantee the right type or naming the drops); a new AI client (F022 has one).

## R5 – Guarantees on the text (FR-003, FR-006, SC-003, SC-004)

- **Decision**: pure `funcs/CheckInTextCheck.accepts(text, facts)`: not blank, ≤ 5 sentences, none of F021 `BuddyBaseRules.BLAME_WORDS` (whole words, case-insensitive), and for `DAILY` every dropped name present. Rejected → pure `funcs/CheckInTemplate.text(facts)`: fixed, blame-free sentences that meet every rule (welcome / yesterday's praise and drops / today's first tasks or the plan offer / one nudge). AI exception or timeout → not posted, `FAILED` (FR-009 says retry, not substitute).
- **Rationale**: SC-003 (100% names) and SC-004 (0 blame words) become guaranteed instead of hoped for, with ~60 lines of pure code. Same pattern as F022 `BuddyFallbackReply`.

## R6 – Posting into the one conversation (FR-007)

- **Decision**: F022 `ChatConversationService.getOrCreate(User)` + new `appendAssistant(conversationId, text)` (row lock + seq like `appendExchange`, publishes `ConversationAppendedEvent` for compaction). The check-in is a normal assistant message: it shows in F022 history and the user replies through F022 `POST …/buddy/messages` with full context.
- **Replay**: a check-in after Buddy's last reply makes two assistant messages in a row. F022 `buildContext` joins consecutive same-role messages with a blank line (pure `funcs/ChatReplayRules.join`) so Gemini always gets alternating turns.

## R7 – "Copy my routine" (US2, FR-004)

- **Decision**: one new tool in F022 `DailyRoutineAiTools`: `copyRoutineToDay(date)` → F020 `DailyRoutineService.resetToDefault(user, date, ActivityActor.BUDDY)` only when the day has **no tasks** (`Not done: <date> already has tasks.`) and is not past (existing rule). Records F022 `BuddyChange.day(date, "Copied the routine into the plan for <date>")`; Today reloads via F022 `changes`. Copied tasks keep their `routine_item_id` (F020), so F021 pattern checks still work.
- **Rationale**: non-destructive (empty day only), so no UI confirmation needed (constitution V); one tool round instead of read + add, and the right routine type (weekday/weekend) is picked by the existing service.
- **Alternatives**: `getDefaultRoutine` + `addDailyTasks` (two rounds, loses `routine_item_id`, can pick the wrong type).

## R8 – Setting (FR-008, US3)

`morningCheckIn` in F006 `user_setting` (`UserSettingsRegistry` + FE `settingsSchema.ts`), JSON boolean, default `true`, message `morningCheckIn must be true or false`. Switch "Morning check-in" in Profile → Preferences next to F021's "Show What Buddy noticed". The server reads it on each check-in call; the FE never needs it for the trigger.

## R9 – UI (FR-001, constitution VI)

- **Trigger hook** `features/buddy-chat/hooks/useMorningCheckIn.ts` in F022 `AppShell`: request on mount and on `visibilitychange` → visible when the device date changed since the last request (after F020 `syncTimeZone`). A module-level key `userId|date` prevents a second request for the same day in this tab (React StrictMode double mount, remounts). Errors are swallowed (FR-009). "Next visit" for the retry = the next app load (open, reload, sign-in) or a return to the tab on a new date; in-app navigation and tab switches on the same date send nothing (no extra POST per click).
- **Show**: on `posted`, `publishBuddyMessage(message)` (small bus like F022 `buddyChanges`) then `AppShell` opens the panel. A mounted `BuddyChat` appends it unless its `seq` is already shown (a message arriving during the first history load is merged after it); an unmounted one loads it with its first history page.
- **Focus**: auto-open doesn't take focus on wide screens (the `role="log"` region announces the message); on phones (`main` is `inert`) focus goes to "Close Buddy". User-initiated open keeps F022 behaviour.
- **E2E side effect**: fresh e2e users would get an auto-opened panel; `e2e/helpers.ts` `registerAndOnboard` waits for the check-in response after onboarding and closes the panel, so other journeys are unchanged.
- **Visit**: a page of the app shell (after onboarding). Onboarding itself is not a visit: the user has no plan yet, and the first shell page right after it gets the `NEW_USER` welcome.
