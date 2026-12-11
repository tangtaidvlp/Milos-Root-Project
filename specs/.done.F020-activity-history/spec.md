# Feature Specification: Activity history

**Feature Branch**: `F020-activity-history`

**Created**: 2026-11-30

**Status**: Draft

**Input**: Draft [F020-activity-history.md](F020-activity-history.md), epic [E002](../E002-ai-context-enhancement/E002-ai-context-enhancement.md)

## Clarifications

### Session 2026-11-30

- Q: What happens to existing data when data shapes change? → A: Ignore it. Dev phase, no in-flight data; no backfill or migration (applies to all E002 features).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - The day follows the user's clock (Priority: P1)

The app learns the user's time zone from their device and uses it for everything that depends on "today": which day the Today page opens on, which days count as past, and when the next day's plan is created.

**Why this priority**: Every other part of this epic ("dropped yesterday", "first visit of the day") is wrong if the day boundary is wrong.

**Independent Test**: Set the device to UTC+7 while the server runs in UTC. At 01:00 local time the Today page shows the new local date and the previous local date counts as past.

**Acceptance Scenarios**:

1. **Given** a user in UTC+7 and a server in UTC, **When** the user opens Today at 06:30 local time, **Then** the page shows the local date, not the server's.
2. **Given** a user who travels and their device time zone changes, **When** they next use the app, **Then** the new time zone is used from then on and earlier days keep the dates they had.
3. **Given** a user whose time zone has never been received, **When** the app needs "today", **Then** it uses the server's time zone.

---

### User Story 2 - Every plan change is remembered (Priority: P1)

Whenever a task is added, changed, marked done, marked not done, removed, or a day is reset, the app records what happened, to which task and day, when, and whether the user or Buddy did it.

**Why this priority**: Buddy can only understand the user from what actually happened.

**Independent Test**: Make one change of each kind (by hand and through Buddy) and confirm each appears once in the history with the right actor.

**Acceptance Scenarios**:

1. **Given** a task on today's plan, **When** the user marks it done, **Then** the history has one "done" record for that task with the time it happened, by the user.
2. **Given** Buddy adds two tasks for tomorrow, **When** the change is saved, **Then** the history has two "added" records marked as done by Buddy.
3. **Given** saving a change fails, **When** the user sees the error, **Then** no history record exists for that change.

---

### User Story 3 - Each finished day has an outcome (Priority: P1)

When the user's local day is over, the day gets an outcome: for each planned task, done or dropped. A day with no tasks is a "no plan" day. Tasks copied from the user's routine stay linked to that routine item, so the app can count how often the same routine item is dropped.

**Why this priority**: "Routine dropping, task dropping, no planning" (epic summary) are exactly these outcomes.

**Independent Test**: Over 7 simulated days, skip the routine item "Run 6:00" on 3 of them and leave one day empty. The history reports 3 drops of "Run 6:00" and 1 no-plan day.

**Acceptance Scenarios**:

1. **Given** a finished day with 5 tasks of which 3 were done, **When** the day's outcome is read, **Then** it lists 3 done and 2 dropped.
2. **Given** a task removed during the day, **When** the day ends, **Then** that task is not counted as dropped.
3. **Given** a past day whose tasks are marked done afterwards (allowed for past days), **When** the outcome is read, **Then** it reflects the change.
4. **Given** a routine item renamed or deleted later, **When** older outcomes are read, **Then** they still show the name the task had that day.

---

### Edge Cases

- A task that crosses midnight belongs to the day it starts on.
- A day that is reset: tasks removed by the reset are not dropped; the fresh copies count from then on.
- The user never opens the app on a day: the day still gets an outcome (planned tasks dropped, or no plan).
- Daylight-saving changes: the local day is 23 or 25 hours long; outcomes still cover the whole local day.
- Time zone changes mid-day: days already stored keep their dates; the new zone applies from the moment it is received, so "today" always matches the device's date.
- Two devices with different time zones: the most recent one wins.
- Days before the account was created have no outcome (they are not "no plan" days).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST receive the user's time zone from their device on each visit and keep the latest one per user.
- **FR-002**: The system MUST use the user's time zone for "today", for past-day rules, and for creating each day's plan from the routine. It falls back to the server's time zone when none was ever received.
- **FR-003**: The system MUST record each plan change (added, changed, done, not done, removed, day reset) with the task, the day, the time, and the actor (user or Buddy).
- **FR-004**: A plan change and its history record MUST be saved together: both or neither.
- **FR-005**: A daily task copied from a routine item MUST keep a link to that item. History MUST keep the task's own name even if the item later changes or is deleted.
- **FR-006**: The system MUST give every finished local day an outcome: each planned task done or dropped, or "no plan" when the day had no tasks. Removed tasks MUST NOT count as dropped.
- **FR-007**: A change to a past day's tasks (still allowed for completion status) MUST update that day's outcome.
- **FR-008**: The system MUST be able to answer, for one user and a date range of up to 90 days: per day done/dropped/no plan, and per routine item how many times it was dropped.
- **FR-009**: History MUST be kept for 90 days and removed after that.
- **FR-010**: A user MUST only be able to read or affect their own history.

### Key Entities

- **User time zone**: the user's latest known time zone.
- **Activity record**: one plan change: kind, task, day, time, actor (user/Buddy), task name at that moment.
- **Day outcome**: one finished local day of one user: done tasks, dropped tasks, or no plan.
- **Routine item link**: on a daily task, which routine item it was copied from, if any.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every finished day in range, the day's outcome matches that day's saved tasks (done or not done, removed tasks excluded), in 100% of a scripted 7-day test.
- **SC-002**: A user in UTC+7 sees the Today page move to the new date at their local midnight, with the server in UTC.
- **SC-003**: A routine item skipped on 3 of the last 7 days is reported with exactly 3 drops.
- **SC-004**: Every change made by Buddy is told apart from the user's own changes, with 0 mislabelled records in the scripted test.
- **SC-005**: Saving a task change takes no noticeably longer for the user than before this feature (within 10% in the same test).

## Assumptions

- Dev phase: history starts empty; no backfill of past days.
- A "visit" (FR-001) is signing in, opening or reloading the app, and returning to its tab.
- The device's reported time zone is trusted; it only affects the user's own data.
- Ownership checks on routine endpoints (bug-0002) and one daily plan per user and date (B015) are fixed after E002, for backend production v1. Until then this feature assumes one plan per user and date.
- Buddy's use of this history is out of scope here (F021, F023). There is no screen for raw history.
