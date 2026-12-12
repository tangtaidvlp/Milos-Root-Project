# Feature Specification: Task category

**Feature Branch**: `F026-task-category`

**Created**: 2026-12-11

**Status**: Draft

**Input**: User description: "I want to add TaskCategory, for example: coding, review code, read document belongs to Work, play, break belong to Play category"

## Clarifications

### Session 2026-12-11

- Q: Which categories can a task have? → A: User-managed (add, rename, edit, delete). Each user starts with 5 defaults: Work & Study, Health & Fitness, Meals & Nutrition, Life Caring, Rest & Leisure. Each category has a name, an "includes" text (what tasks belong to it) and a "purpose" text.
- Q: How does a task get its category when the user creates or edits it? → A: The user picks it from a dropdown (optional). Buddy picks one, using the categories' includes text, when it creates or edits a task.
- Q: Where are categories managed? → A: On the Personal Target page, renamed "Personal Setting".
- Q: Does a task store the category or link to it? → A: It links to the category. Editing a category shows on all its tasks, past and future; deleting one leaves them uncategorised.
- Q: Does a category have a colour? → A: Yes, one colour from the task palette (palette ids only, no custom colour). It colours the category's pill in the task dialog and its bars in Analytics. A task's own colour is unchanged.
- Q: How does the task dialog show categories? → A: As coloured pills in a 3-column grid, not a dropdown; plus a "No category" pill.
- Q: What are categories used for beyond the label? → A: Analytics: time spent per category each day and over the range, so the user sees where the day went without checking each task.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Give tasks a category (Priority: P1)

The user gives each routine item and daily task a category, e.g. "Coding", "Review code", "Read document" → Work & Study; "Gaming", "Break" → Rest & Leisure. The category shows on the task in the timeline and radial views.

The user picks the category from coloured pills (3 per row) in the task editor, placed above Overlay; it is optional ("No category" pill).

**Why this priority**: It is the feature; everything else reads the category.

**Independent Test**: Create "Coding" as Work & Study and "Break" as Rest & Leisure; both show their category after reload and on the next spawned day.

**Acceptance Scenarios**:

1. **Given** a new routine item "Coding", **When** the user sets category Work & Study and saves, **Then** the item shows Work & Study after reload.
2. **Given** a routine item with category Work & Study, **When** the next day is spawned from the routine, **Then** that day's task has category Work & Study.
3. **Given** a daily task with category Work & Study, **When** the user changes it to Rest & Leisure, **Then** only that day's task changes; the routine item keeps Work & Study.
4. **Given** a task with a category, **When** the user clears it, **Then** the task is uncategorised.

---

### User Story 2 - Manage categories (Priority: P1)

On the Personal Setting page (formerly Personal Target), the user sees their categories with colour, name, includes and purpose, and can add, edit and delete them. A new user starts with the 5 defaults:

| Name | Colour | Includes | Purpose |
|---|---|---|---|
| Work & Study | blue | Job tasks, meetings, coding, studying, side projects, skill building | High-focus cognitive output and career/academic progress |
| Health & Fitness | green | Workouts, stretching, sports, walking, hygiene, medical/self-care routines | Physical maintenance and energy generation |
| Meals & Nutrition | orange | Breakfast, lunch, dinner, snacks, coffee/tea, meal prep | Daily biological anchors that structure morning, midday and evening blocks |
| Life Caring | slate | Chores, groceries, bills, commuting, personal admin | Necessary daily logistics that keep life running smoothly |
| Rest & Leisure | purple | Sleep, naps, short breaks, gaming, movies, hobbies, time with friends or family | Mental recovery, downtime and social recharging |

**Why this priority**: Tasks can't be categorised without categories.

**Independent Test**: A new user sees the 5 defaults; add "Spiritual", rename it, delete it.

**Acceptance Scenarios**:

1. **Given** a new user, **When** they open categories, **Then** the 5 defaults are listed with includes and purpose.
2. **Given** the user adds "Spiritual" with includes "Meditation, prayer", **When** saved, **Then** it is listed and selectable on tasks.
3. **Given** "Work & Study" is renamed "Work", **When** saved, **Then** every task in it, past and future, shows "Work".
4. **Given** a category used by tasks, **When** the user deletes it, **Then** those tasks become uncategorised.
5. **Given** a category named "Work" exists, **When** the user adds another "work", **Then** it is rejected as a duplicate.

---

### User Story 3 - Buddy sets categories (Priority: P2)

When Buddy creates or edits a task, it picks the category whose includes text best fits the task, or leaves it uncategorised if none fits.

**Why this priority**: Buddy creates many tasks; without this they stay uncategorised.

**Independent Test**: Ask Buddy to "add coding 9-11"; the new task has category Work & Study.

**Acceptance Scenarios**:

1. **Given** the user asks Buddy to add "Review code 14:00", **When** Buddy adds it, **Then** the task has category Work & Study.
2. **Given** Buddy sends an unknown category, **When** the change is applied, **Then** it is rejected like an unknown colour today.

---

### User Story 4 - See where my time went (Priority: P1)

On Analytics, for the selected range (7 or 30 finished days, F025), the user sees hours per category for each day and the total per category over the range. Time spent = duration of tasks counted as done (F025: done unless marked not done).

**Why this priority**: This is why categories exist; the user should not reconcile tasks one by one.

**Independent Test**: Seed 7 days with known done/dropped minutes per category; Analytics shows the expected per-day and total hours.

**Acceptance Scenarios**:

1. **Given** 7 days with 30h of done Work & Study tasks and 10h of done Rest & Leisure tasks, **When** the user opens Analytics on 7 days, **Then** the totals show 30h and 10h.
2. **Given** a 2h Work & Study task marked not done, **When** Analytics loads, **Then** those 2h are not counted.
3. **Given** a day with 1h of uncategorised done tasks, **When** Analytics loads, **Then** that day shows 1h under "Uncategorised".
4. **Given** a category renamed after the tasks happened, **When** Analytics loads, **Then** those hours show under the new name.

---

### Edge Cases

- Uncategorised tasks: allowed; shown without a label and counted as "Uncategorised" where totals appear.
- Overlay tasks (F017) and the sleep task (F011): can have a category like any task.
- Reset day to default routine (F012): daily tasks take the routine item's category.
- Undo (F018): undoing a change restores the previous category.
- Overlapping tasks (Overlay on, F017): each task's full duration counts in its own category, so a day's total can exceed the time covered.
- No finished days in range: the category section shows the F025 empty state.
- Deleting a category: tasks using it become uncategorised; past activity history is unaffected.
- Duplicate names (case-insensitive) per user: rejected.
- User deletes all categories: allowed; tasks are uncategorised; defaults are not re-added.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Routine items and daily tasks MUST have an optional category.
- **FR-002**: A daily task spawned or reset from a routine item MUST copy the item's category.
- **FR-003**: Changing a daily task's category MUST NOT change its routine item, and vice versa.
- **FR-004**: The category MUST be visible on the task in the timeline and radial views and editable in the task editor.
- **FR-005**: Buddy's task create/edit tools MUST accept a category; unknown values are rejected server-side.
- **FR-006**: The server MUST accept only valid categories for the owner; any other value is rejected with `ApiError` 400.
- **FR-007**: Category changes MUST be recorded in activity history (F020) and undoable (F018) like other task edits.
- **FR-008**: Users MUST be able to list, add, edit (name, includes, purpose) and delete their own categories on the Personal Setting page.
- **FR-009**: Each new user MUST start with the 5 default categories in User Story 2.
- **FR-010**: Category name MUST be required, at most 40 characters and unique per user (case-insensitive); includes and purpose are optional, at most 300 characters each.
- **FR-011**: Deleting a category MUST leave its tasks uncategorised, not delete them.
- **FR-015**: Each category MUST have a colour from the task palette (palette id). A new category without one gets the next palette colour by count; an unknown id is rejected (400).
- **FR-016**: The task editor MUST show categories as coloured pills in a 3-column grid with a "No category" pill, keyboard-selectable, one selected at a time.
- **FR-012**: The Personal Target page MUST be renamed "Personal Setting" everywhere it is named (menu, page title).
- **FR-013**: A task MUST link to its category, so editing a category shows on all its tasks without changing the tasks.
- **FR-014**: Analytics MUST show, for the selected range, hours per category for each finished day and in total, counting only done tasks; uncategorised time shows as "Uncategorised".

### Security & Performance Notice

- Security: category fields are user and Buddy input; validated server-side, scoped to the owner, and rendered as plain text.
- Performance: one extra field per task; no new query per task. Analytics category hours come from one aggregate query over the bounded 7/30-day range; no AI call.

### Key Entities

- **Task category**: owned by one user; name, colour (palette id), includes (what tasks belong to it), purpose.
- **Routine item / Daily task**: gain an optional link to a category of the same user.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The user can set or change a task's category in 2 clicks or fewer from the task editor.
- **SC-002**: 100% of daily tasks spawned from categorised routine items carry the same category.
- **SC-003**: Buddy-created tasks matching a category's includes text (e.g. "coding", "break") get the right category in at least 9 of 10 tries.
- **SC-004**: The user can tell how many hours went to each category on any day in range from the Analytics page alone, without opening a task.

## Assumptions

- Existing users get the 5 defaults when the change ships; existing tasks start uncategorised.
- Category is independent of colour; colour stays as today.
- One category per task; no sub-categories.
