# Quickstart: F023 Morning check-in

## Prerequisites

- F020, F021 and F022 merged into this branch.
- Existing local DB: `psql "postgresql://…:5469/…" -f ms-personal-routine-manager/db/F023-morning-check-in.sql` once. Fresh DB / H2 / tests: nothing to do.

## Automated

```bash
cd ms-personal-routine-manager
./gradlew test --tests '*CheckIn*' --tests '*ChatReplayRules*' --tests '*UserSettings*' --tests '*BuddyToolSchema*'
./gradlew build -PtestDb=postgres

cd ../ui-personal-routine-manager
pnpm lint && pnpm test
# backend with mock AI (template check-ins): SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false ./gradlew bootRun
pnpm dev &
pnpm test:e2e
```

## Manual checks (live Gemini, `SPRING_AI_ACTIVE=true`)

Move days with the DB (`UPDATE buddy_check_in SET day = day - 1 WHERE user_id = …`) or by changing the device date.

| # | Steps | Expected |
|---|---|---|
| 1 | Yesterday: 2 tasks not done, 1 done; today has tasks. Open the app | Panel opens within 5 s; ≤ 5 sentences; both dropped tasks named, the done one praised; today's first tasks; one nudge (US1-1) |
| 2 | Reload; open on a second device | No second check-in; history shows one (US1-2, FR-002) |
| 3 | Reply "thanks, move the first task to 9" | Buddy answers with full context and moves it (US1-3) |
| 4 | Today empty; new day; open; answer "yes, copy my routine" | Check-in offers to plan; today gets the routine's tasks, board reloads (US2) |
| 5 | Profile → Morning check-in off; new day; open | No check-in, panel closed (US3) |
| 6 | Last visit 4 days ago; open | One welcome-back line, no list of missed days, then today (US4) |
| 7 | New account, finish onboarding | Welcome + today, no recap (edge) |
| 8 | First visit at 19:30 | Evening style (edge) |
| 9 | Stop network to Gemini (bad key); open; fix; reload | No error shown; check-in appears after the reload (FR-009) |
| 10 | Phone width: auto-open | Panel full screen, focus on "Close Buddy"; screen reader reads the message |

## Scripted runs (before merge, record counts in the PR)

- **SC-001**: 7 days (move `buddy_check_in` days back), user A on, user B off → A 7/7, B 0.
- **SC-002**: 20 first visits on a deployed-like setup; time from page open to the message visible ≤ 5 s on ≥ 19.
- **SC-003**: 10 runs with 2 dropped tasks yesterday → both names in every check-in.
- **SC-004**: 30 runs, 5 per tone (6 tones), mixed kinds → 0 words from `BuddyBaseRules.BLAME_WORDS`. Note how many runs fell back to the template (server DEBUG log).
