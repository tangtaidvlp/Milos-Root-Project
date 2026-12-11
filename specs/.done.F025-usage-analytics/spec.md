# Feature Specification: Usage analytics

**Feature Branch**: `F025-usage-analytics`

**Created**: 2026-12-11

**Status**: Draft

**Input**: User description: "track user behaviour & actions on the app, add it to context for AI for better notice & analytic - We're implement the Analytic feature and I'm not sure what to show to user too"

Builds on E002 ([F020](../.done.F020-activity-history/spec.md) plan history, [F021](../.done.F021-buddy-shared-context/spec.md) Buddy context and noticed items). Replaces the "Coming soon" Analytics page.

## Clarifications

### Session 2026-12-11

- Q: Which extra behaviour is tracked beyond F020's plan changes? → A: A small fixed set of key app events (app opened, Buddy message sent, Buddy change undone, reflection written, goal edited, routine edited). No page views.
- Q: What does the Analytics page show? → A: Plan outcomes only: completion trend, most-dropped and always-done routine items, best and hardest weekday, and the "What Buddy noticed" section. No AI call per view.
- Q: Where does "What Buddy noticed" live? → A: Moved from the Personal target page to the Analytics page; Personal target no longer shows it.
- Q: Must the user mark tasks done? → A: No. A task is done by default; it counts as dropped only when the user marks it not done. This replaces F020's rule (unmarked = dropped).
- Q: How does the user mark a task not done? → A: A task shows as done once its end time passes; unticking it marks it not done.
- Q: How does the app stay honest when the user rarely uses it? → A: By engagement: days in range with any app use. When low, the page and Buddy say the figures reflect app use, not real life.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See how my days went (Priority: P1)

The user opens Analytics and sees, for the last 7 or 30 days: completion rate and its change against the previous period, done/dropped per day, the routine items they drop most and the ones they always do, and their best and hardest weekday. Below the figures is "What Buddy noticed" (moved from Personal target). The user does not have to mark tasks done: a task counts as done unless they marked it not done.

**Why this priority**: The page is in the menu today as "Soon"; this is what the user asked to see.

**Independent Test**: Seed 30 finished days with known outcomes; the page shows the expected numbers for both ranges.

**Acceptance Scenarios**:

1. **Given** 7 finished days with 20 done and 5 dropped tasks, **When** the user opens Analytics on 7 days, **Then** completion shows 80% and each day's done/dropped count.
2. **Given** "Run 6:00" dropped on 4 of the last 7 days, **When** the page loads, **Then** "Run 6:00" is listed under most dropped with 4/7.
3. **Given** a routine item done every day it was planned (at least 3 days), **When** the page loads, **Then** it is listed under always done.
4. **Given** the user switches from 7 to 30 days, **When** the range changes, **Then** all figures cover the 30 finished days before today.
5. **Given** "What Buddy noticed" is on, **When** the page loads, **Then** it shows the active noticed items with their dates and lets the user clear one or all (F021); when off, the section is hidden.
6. **Given** any setting, **When** the user opens Personal target, **Then** "What Buddy noticed" is not shown there.
7. **Given** a finished day with 5 tasks, none touched, and 1 marked not done, **When** the day's outcome is read, **Then** it lists 4 done and 1 dropped.
8. **Given** the user used the app on 2 of the last 7 days, **When** the page loads, **Then** it shows a note that the figures reflect how they used the app and may not match their real days.

---

### User Story 2 - Key app events are recorded (Priority: P1)

While the user uses the app, a fixed set of events is recorded with the user's local time: app opened, Buddy message sent, Buddy change undone by the user, reflection written, goal edited, routine edited.

**Why this priority**: Buddy cannot see habits like "plans late at night" or "often undoes my changes" without it.

**Independent Test**: Perform each action once; each event appears once with the right kind and local time.

**Acceptance Scenarios**:

1. **Given** the user opens the app at 22:10 local time, **When** the visit starts, **Then** one "app opened" event at 22:10 local is recorded.
2. **Given** Buddy added a task, **When** the user undoes it, **Then** one "Buddy change undone" event is recorded.
3. **Given** recording an event fails, **When** the user performs the action, **Then** the action still succeeds and the user sees no error.

---

### User Story 3 - Buddy uses the user's habits (Priority: P2)

Buddy's context gains a short habit summary for the last 7 days: usual time the app is opened, days with a reflection, Buddy messages sent, and Buddy changes the user undid, and days the app was used. When app use is low (fewer than half the days), Buddy says its view reflects how the user uses the app, not how they are really doing. Buddy notices one new pattern: the user undid Buddy's changes 3 or more times in the last 7 days.

**Why this priority**: Better advice and fewer unwanted changes, but the page (US1) delivers value without it.

**Independent Test**: Seed a week where the user undoes 3 Buddy changes; ask Buddy "how am I doing?"; the context includes the habit summary and the new noticed item exists.

**Acceptance Scenarios**:

1. **Given** the user opened the app mostly between 21:00 and 23:00 this week, **When** they ask Buddy about their week, **Then** Buddy's context states the usual open time as evening.
2. **Given** 3 Buddy changes undone in the last 7 days, **When** the daily pattern check runs, **Then** a noticed item is added, phrased without blame (e.g. Buddy will ask before changing the plan).
3. **Given** the user used the app on 2 of the last 7 days, **When** they ask "how am I doing?", **Then** Buddy says it can only speak to how they've used the app.
4. **Given** the context is over its size budget, **When** parts are cut, **Then** the habit summary is cut before noticed items and after older days.

---

### Edge Cases

- No finished days yet: the page shows an empty state, not zeros or errors.
- Account younger than the range: figures use the finished days that exist and say how many.
- No-plan days: counted and shown separately; excluded from the completion rate.
- Today is not finished and is never included.
- A day the user never opened: its tasks count as done; it lowers the app-use figure.
- Task marked not done, then done again: counts as done.
- Weekday ranking needs each weekday at least twice in range; otherwise it is hidden.
- The user switches tabs often: "app opened" is recorded at most once per 30 minutes.
- Routine item renamed or deleted: past figures keep the name the task had that day (F020).
- Time zone change: events keep the local time they had when recorded.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The Analytics page MUST replace the placeholder and offer two ranges: last 7 and last 30 finished local days.
- **FR-002**: The page MUST show, for the range: completion rate (done ÷ (done + dropped)), change against the previous equal range, done/dropped per day, and the number of no-plan days.
- **FR-003**: The page MUST list up to 3 most-dropped routine items (at least 2 drops) and up to 3 always-done routine items (planned at least 3 times, never dropped), each with its count.
- **FR-004**: The page MUST show the best and hardest weekday by completion rate when each weekday has at least 2 finished days in range.
- **FR-004a**: Every finished day's outcome MUST count each planned task as done unless the user marked it not done (then dropped). Removed tasks are not counted. This replaces F020's rule.
- **FR-004b**: The page MUST show the number of days in range with app use, and a note when it is under half the days, saying the figures reflect app use and may not match real days.
- **FR-005**: The page MUST show the "What Buddy noticed" section (active items, dates, clear one / clear all, per F021) when that setting is on, and hide it when off. The Personal target page MUST no longer show it.
- **FR-006**: The system MUST record these events with time and the user's local date: app opened, Buddy message sent, Buddy change undone, reflection written, goal edited, routine edited. No other behaviour is tracked.
- **FR-007**: Events MUST NOT contain message, reflection, goal or task text.
- **FR-008**: "App opened" MUST be recorded at most once per 30 minutes per user.
- **FR-009**: A failure to record an event MUST NOT fail or slow the user's action.
- **FR-010**: Buddy's context MUST include a habit summary of the last 7 days: usual open time (morning / afternoon / evening / night), days with a reflection, Buddy messages sent, Buddy changes undone, days with app use. When app use is under half the days, Buddy MUST say its view reflects app use, not real life. It is cut after older days and before noticed items when over budget.
- **FR-011**: The daily pattern check MUST add a noticed item when Buddy changes were undone 3 or more times in the last 7 days, following F021's clear and no-blame rules.
- **FR-012**: Events MUST be kept 90 days, then removed.
- **FR-013**: A user MUST only be able to read their own figures and events.

### Security & Performance Notice

- **Security**: New personal data (event times). Events carry no free text (FR-007), are owner-scoped (FR-013), and only the 7-day summary reaches the AI provider.
- **Performance**: One event write per tracked action, bounded by FR-008. The figures load with one request over at most 60 days of outcomes, with no AI call; noticed items reuse F021's existing request. The habit summary is a small fixed size.

### Key Entities

- **App event**: one key action of one user: kind, time, local date. No content.
- **Analytics summary**: figures for one user and range, computed from F020 day outcomes; not stored.
- **Habit summary**: the 7-day digest of app events for Buddy's context.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For a seeded 30-day history, every figure on the page matches the expected values in 100% of cases.
- **SC-002**: The Analytics page shows its figures within 2 seconds of opening.
- **SC-003**: Each tracked action produces exactly one event (app opened: at most one per 30 minutes) in a scripted test.
- **SC-004**: Tracked actions take no noticeably longer than before (within 10% in the same test).
- **SC-005**: Asked "when do I usually use the app?", Buddy answers in line with the seeded week.

## Assumptions

- Day outcomes, routine item links and the 90-day retention come from F020; noticed items and their setting from F021.
- "App use" on a day = any recorded event (FR-006) on that local day.
- A task whose end time has passed shows as done on the board; unticking it marks it not done. A ticked task unticked before its end time goes back to untouched. Future tasks show unticked.
- Dev phase: past days are recomputed with the new rule; no migration.
- "Buddy change undone" uses the existing undo action (F018) on a change marked as Buddy's.
- No opt-out for event tracking: data is the user's own, content-free and never shown to others.
- Dev phase: no backfill; habit figures start empty.
- Out of scope: page-view tracking, AI-written summaries, export, charts beyond the listed figures, comparison with other users.
