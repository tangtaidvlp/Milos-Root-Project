# Tasks: Toggle off Reflection

**Input**: Design documents from `specs/F024-toggle-off-reflection/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/app-config-api.md

**Tests**: included (constitution II). Write each test first and see it fail.

**Paths**
- `BE` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager`
- `BT` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager`
- `UI` = `ui-personal-routine-manager/src`

## Format: `[ID] [P?] [Story] Description`

---

## Phase 1: Setup

- [X] T001 Add `app.reflection.enabled: false` (comment: "F024: Reflection on/off for everyone; env APP_REFLECTION_ENABLED") under `app:` in `ms-personal-routine-manager/src/main/resources/application.yml`.
- [X] T002 Add `app.reflection.enabled: true` in `ms-personal-routine-manager/src/test/resources/application-test.yml`, so the existing reflection tests keep running with it on.

---

## Phase 2: Foundational (switch + app-config contract)

**Blocks every story.**

- [X] T003 Create `BE/config/ReflectionProperties.java`: `@ConfigurationProperties("app.reflection") record ReflectionProperties(boolean enabled)`, default `false` when missing. Register it the same way as `CheckInProperties`.
- [X] T004 [P] Create `BE/dto/AppConfigView.java`: `record AppConfigView(boolean reflectionEnabled)`.
- [X] T005 Write the failing component test `BT/component/AppConfigComponentTest.java`. Signed in, `GET /api/v1/app-config` returns 200 `{"reflectionEnabled": true}` (test profile). With `@TestPropertySource(properties = "app.reflection.enabled=false")` in a nested or second class, it returns `false`. With no token, it returns 401 with the full `ApiError` body. Follow `UserSettingsComponentTest` for setup.
- [X] T006 Create `BE/api/AppConfigController.java`: `GET /api/v1/app-config` returns `AppConfigView` from `ReflectionProperties`. Make sure the security config requires authentication for it, like other `/api/v1/**` paths. T005 must pass.
- [X] T007 [P] Create `UI/features/app-config/api/appConfig.ts` with `fetchAppConfig(): Promise<{ reflectionEnabled: boolean }>`, calling `GET /api/v1/app-config` through the `src/lib/api.ts` wrapper.
- [X] T008 Create `UI/features/app-config/hooks/useAppConfig.ts` with `useAppConfig(): { reflectionEnabled: boolean }`. It shares one request per app load, cached at module level, with a reset helper for tests. It returns `false` until loaded and after an error. Write `UI/features/app-config/hooks/useAppConfig.test.ts` first, covering four cases: loading = false, loaded true, loaded false, and error = false.

**Checkpoint**: both sides can read the switch.

---

## Phase 3: User Story 1 – No Reflection in the app while off (P1) 🎯 MVP

**Goal**: no Reflection control or view while off. Reflection endpoints refuse.

**Independent test**: with the switch off, Today for a past, current and future date shows no switch and no hint, and every reflection endpoint returns 404 `ApiError`.

- [X] T009 [P] [US1] Write the failing component test `BT/component/ReflectionDisabledComponentTest.java` with `@TestPropertySource(properties = "app.reflection.enabled=false")`. Each of `GET`, `POST`, `POST /tasks`, `PUT /tasks`, `DELETE /tasks` and `POST /feedback` on `/api/routine-manager/daily-reflection/{userId}/{date}` must return 404 with the full `ApiError` body: `status` 404, `error` "Not Found", `message` "Reflection is not available", `timestamp`. Also assert that a reflection saved before the call is still in the repository afterwards, unchanged (FR-007).
- [X] T010 [US1] In `BE/api/DailyReflectionController.java`, inject `ReflectionProperties`. At the start of every handler, before `userGuard` and before any parsing, throw `new ResponseStatusException(HttpStatus.NOT_FOUND, "Reflection is not available")` while off. Use one private `requireEnabled()` method. T009 must pass, and the existing `ReflectionComponentTest` must stay green.
- [X] T011 [P] [US1] Write the failing test in `UI/features/reflection/hooks/useReflectionMode.test.ts`: with a new `enabled = false` argument, `inReflection` stays false after `toggle()`, and no reflection fetch is made.
- [X] T012 [US1] Add an `enabled: boolean` parameter to `UI/features/reflection/hooks/useReflectionMode.ts`. While false, `reflectionOn`/`inReflection` are always false and nothing is fetched.
- [X] T013 [US1] Write a failing Testing Library test for `UI/features/daily/pages/DailyRoutinePage.tsx`. Use the nearest existing page test, or create `DailyRoutinePage.test.tsx` mocking `useAppConfig`. While off: there's no Plan/Reflection switch (`ReflectionToggle`), no future-day hint, and the plan board is shown, for a past, current and future date. While on: the switch is shown.
- [X] T014 [US1] In `UI/features/daily/pages/DailyRoutinePage.tsx`, read `useAppConfig().reflectionEnabled`, pass it to `useReflectionMode`, and don't render `reflectionToggle` or the `FUTURE_REFLECTION_HINT` line while off. T013 must pass.

**Checkpoint**: US1 works on its own.

---

## Phase 4: User Story 2 – Buddy leaves reflections alone while off (P1)

**Goal**: no reflection tools, notes or rules for Buddy while off. A stale `REFLECTION` page is treated as `TODAY`.

**Independent test**: with the switch off, "I skipped reading yesterday" changes no reflection, and the reply's `changes` has no `REFLECTION` item.

- [X] T015 [P] [US2] Write the failing test in `BT/unit/BuddyPageRulesTest.java`: `parse(new BuddyPageRef(REFLECTION, d, null), today, false)` returns `TODAY` with date `d`, with no future-date error. With `true`, the behaviour is unchanged.
- [X] T016 [US2] Add a `boolean reflectionEnabled` parameter to `BuddyPageRules.parse` in `BE/funcs/BuddyPageRules.java` and map `REFLECTION` to `TODAY` while off. Update the caller in `BE/api/BuddyChatController.java` (inject `ReflectionProperties`) and any other callers or tests.
- [X] T017 [P] [US2] Write the failing test `BT/unit/BuddyRolePromptTest.java` (create it if missing). `forCall(CHAT, false)` must not contain "getReflection" or "Reflection page", and must contain "Reflections are turned off". `forCall(CHAT, true)` must equal today's text.
- [X] T018 [US2] In `BE/funcs/BuddyRolePrompt.java`, change `forCall(BuddyCall)` to `forCall(BuddyCall, boolean reflectionEnabled)`. While off, the `CHAT` text leaves out `getReflection` from the read-tool list and the two reflection sentences ("The reflection is what really happened …" and the past-days line keeps only "Past days: no new tasks and no time changes in the plan."). It adds: "Reflections are turned off. If the user tells you what really happened, don't try to record it: say reflections aren't available and offer to change the plan instead." `REFLECTION_FEEDBACK` and `CHECK_IN` don't change. Update the caller in `BE/service/BuddyContextService.java`.
- [X] T019 [US2] Write the failing test for `BE/service/BuddyContextService.java`. Extend the existing context test, or add `BT/component/BuddyContextReflectionOffComponentTest.java` with the property off. A user with saved reflection notes gets a prompt with no `reflectionNotes` entries and no note text.
- [X] T020 [US2] In `BE/service/BuddyContextService.java`, inject `ReflectionProperties`. Use 0 reflection notes while off (skip the repository query) and pass `reflectionEnabled` to `BuddyRolePrompt.forCall`.
- [X] T021 [US2] Move the `getReflection` `@Tool` method (with its `ReflectionService`/`UserService` use and its date validation) from `BE/service/aitools/BuddyReadTools.java` into `BE/service/aitools/ReflectionAiTools.java`, unchanged in behaviour. Remove the now-unused fields from `BuddyReadTools`. Update the tests that call `getReflection` on `BuddyReadTools`.
- [X] T022 [US2] Write a failing test, `BT/unit/GeminiBuddyToolsTest.java`, using the fake `ChatModel` pattern from `BT/unit/GeminiBuddyPageTagTest.java`. With `ReflectionProperties(false)`, the tool names sent to the model contain none of `getReflection`, `addReflectionTasks`, `updateReflectionTasks`, `deleteReflectionTasks`. With `true`, they contain all four.
- [X] T023 [US2] In `BE/service/GeminiBuddyAiService.java`, inject `ReflectionProperties` and register `reflectionAiTools` in `chat(...)` only while on. Update `GeminiBuddyPageTagTest`'s constructor call. T022 must pass.
- [X] T024 [US2] Check `BE/service/MockBuddyAiService.java` still compiles and behaves the same (it doesn't use reflection tools). Then run the targeted backend tests: `./gradlew test --tests '*BuddyPageRules*' --tests '*BuddyRolePrompt*' --tests '*GeminiBuddy*' --tests '*Reflection*' -q 2>&1 | tail -40`.

**Checkpoint**: US1 and US2 work together. This is the full feature while off.

---

## Phase 5: User Story 3 – Turning it back on restores Reflection (P3)

**Goal**: with the switch on, everything behaves as before.

**Independent test**: the existing reflection tests (backend component and e2e) pass with the switch on.

- [X] T025 [US3] Run the existing `BT/component/ReflectionComponentTest.java` and the reflection-related unit tests with the test profile (switch on). All must pass unchanged. If one fails, fix the code, not the test.
- [X] T026 [P] [US3] In `ui-personal-routine-manager/e2e/reflection.spec.ts`, at the start of each test (or in a `beforeEach` after sign-in), read `GET /api/v1/app-config` with the page's token and call `test.skip(!reflectionEnabled, 'Reflection is off (F024)')`.

---

## Phase 6: Polish & cross-cutting

- [X] T027 [P] Create `ui-personal-routine-manager/e2e/reflection-off.spec.ts`. It skips when `reflectionEnabled` is true. After `registerAndOnboard`, it checks there's no Plan/Reflection switch on Today for today, yesterday and tomorrow.
- [X] T028 [P] Document the switch in `ms-personal-routine-manager/CLAUDE.md`: `app.reflection.enabled` / `APP_REFLECTION_ENABLED`, default off, and that existing tests run it on. Add one line in `ui-personal-routine-manager/CLAUDE.md` about `useAppConfig`.
- [X] T029 Full backend build:
  ```
  DOCKER_HOST=unix://$HOME/.colima/default/docker.sock TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock ./gradlew build -PtestDb=postgres -q 2>&1 | tail -60
  ```
- [X] T030 Frontend checks: `pnpm lint && pnpm test --reporter=dot 2>&1 | tail -30`, then `pnpm exec playwright test --reporter=line 2>&1 | tail -30` against a local backend with the switch off. Expect `reflection-off` to pass and `reflection` to be skipped.

---

## Dependencies & order

- Setup (T001–T002) → Foundational (T003–T008) → US1 and US2 (independent of each other) → US3 → Polish.
- Backend chain: T003 → T005 → T006, then T009 → T010 and T015 → T023 in order.
- Frontend chain: T007 → T008 → T011 → T014, then T026 and T027.
- Backend and frontend tasks can run in parallel after T003/T004 (the contract is fixed in `contracts/app-config-api.md`).

## Parallel examples

- After Phase 2: a backend agent runs T009–T010 and T015–T025 while a frontend agent runs T011–T014 and T026–T027.
- These test-writing tasks touch different files and can run at the same time: T015, T017, T022.

## Implementation strategy

- **MVP**: Phase 1 + 2 + US1, which hides Reflection in the UI and refuses the endpoints.
- **Full off state**: add US2, the Buddy changes. Ship US1 and US2 together, because the feature isn't really off until Buddy stops too.
- **US3**: proves nothing broke for the on state.
