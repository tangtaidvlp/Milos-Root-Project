# Feature Specification: Same drag rules (Push mode) on the Circle chart

**Feature Branch**: `feat/F019-update-same-push-mode-to-circle-chart`

**Created**: 2026-11-29

**Status**: Draft

**Input**: User description: "Bring push mode to circle chart. Push mode works well in the Timeline chart; use the same mechanism in the Circle chart. Share the same business rules as the Timeline, re-used, no duplicate code, so changes work the same for both charts. Verified by unit and end-to-end tests."

## Clarifications

### Session 2026-11-29

- Q: Which Timeline drag rules should the Circle chart share? → A: All drag rules: Push mode (push other tasks, live preview, stop at 24:00 with the "No space left" message) and the Normal-mode rules (Overlay-off tasks swap or stop, at most 3 tasks at one moment). One shared rule set.
- Q: Should the Circle chart also let users resize a task? → A: No, move only.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Push mode on the Circle (Priority: P1)

With Push mode on, a user drags a task round the Circle. The tasks after it move along, exactly as they would on the Timeline, and the user sees where every task will land before letting go.

**Why this priority**: This is the request. Without it, users who plan on the Circle must switch to the Timeline to shift their day.

**Independent Test**: On the Circle, turn Push mode on and drag a task later onto the next one. The next tasks move with it while dragging, and after the drop the saved times match what the Timeline would give for the same drag.

**Acceptance Scenarios**:

1. **Given** the Circle view and tasks at 09:00 and 10:00, **When** the user turns Push mode on and drags the 09:00 task to 09:30, **Then** the 10:00 task is pushed so the two don't overlap, both move live during the drag, and the new times are saved on drop.
2. **Given** Push mode on and tasks near the end of the day, **When** the user drags a task later than there is room for, **Then** the gaps close from the bottom up, nothing passes 24:00, and the "No space left to push. The day ends at 24:00." message shows.
3. **Given** the same tasks and the same drag, **When** done once on the Timeline and once on the Circle, **Then** the saved times are identical.
4. **Given** the Circle toolbar, **When** the user looks for Push mode, **Then** the same Push mode button as on the Timeline is there, and turning it on shows the same "Push mode is on" hint.

---

### User Story 2 - Normal-mode rules on the Circle (Priority: P2)

With Push mode off, dragging on the Circle follows the Timeline's Normal-mode rules: an Overlay-off task swaps with or stops at its neighbours, an Overlay-on task may overlap, and a 4th task at the same moment is refused.

**Why this priority**: Today the Circle lets any task land on top of others, unlike the Timeline. Users get different results depending on the view.

**Independent Test**: On the Circle with Push mode off, drag an Overlay-off task past a neighbour by more than half; they swap, as on the Timeline.

**Acceptance Scenarios**:

1. **Given** Push mode off and two Overlay-off tasks next to each other, **When** the user drags the first past half of the second, **Then** they swap places, as on the Timeline.
2. **Given** Push mode off and an Overlay-off task, **When** the user drags it onto a task it newly touches without passing half, **Then** it stops at the near edge of that task.
3. **Given** three tasks already share a moment, **When** the user drops a 4th task there, **Then** the move is refused, the task goes back, and "A time slot can hold at most 3 tasks." shows.
4. **Given** an Overlay-on task, **When** the user drags it onto other tasks, **Then** it may overlap them (up to the 3-task limit).

---

### User Story 3 - One rule set for both charts (Priority: P3)

The drag rules exist once and both charts use them, so a future rule change behaves the same in both views without extra work.

**Why this priority**: Prevents the two views drifting apart again; it is the owner's explicit constraint.

**Independent Test**: The shared rule tests cover both charts; changing one rule (in a test) changes the outcome on both charts.

**Acceptance Scenarios**:

1. **Given** the drag rules, **When** a rule changes, **Then** both the Timeline and the Circle follow it with no change to either chart's own code.

### Edge Cases

- A drag that crosses midnight on the Circle: with overnight tasks off, a task still ends by 24:00, and Push mode never pushes past 24:00, as on the Timeline.
- A drag towards earlier times with Push mode on: same as the Timeline (pushing the tasks above stays behind the existing off switch; an Overlay-off task stops at the end of the task above).
- A failed save after a drop: every moved task goes back to where it was and the error message shows, as on the Timeline.
- Switching between Timeline and Circle while Push mode is on: the choice is kept on that page.
- Reality tasks in reflection: same as the Timeline (they have no Overlay flag; Push mode acts on the plan only).
- A short click on an arc still opens the task; it never starts a push.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The Circle chart MUST show the Push mode button and the "Push mode is on" hint, as the Timeline does, wherever the Circle can be used (Today, including Compare, and the Default routine page).
- **FR-002**: With Push mode on, moving a task on the Circle MUST move the other tasks by the same rules as the Timeline, including never passing 24:00 and closing gaps from the bottom up.
- **FR-003**: While dragging on the Circle, the other tasks MUST show where they will land, before the drop.
- **FR-004**: When a push runs out of room, the Circle MUST show the same "No space left to push" message as the Timeline.
- **FR-005**: With Push mode off, moving a task on the Circle MUST follow the Timeline's Normal-mode rules: Overlay-off tasks swap or stop, Overlay-on tasks may overlap.
- **FR-006**: The Circle MUST refuse a move that puts a 4th task at one moment, with the same message as the Timeline.
- **FR-007**: A drop on the Circle MUST save all the moved tasks in one save, and on failure put them all back and show the error.
- **FR-008**: For the same tasks, settings and drag, the Circle and the Timeline MUST produce identical saved times.
- **FR-009**: The drag rules MUST be defined once and used by both charts; neither chart keeps its own copy.
- **FR-010**: The Push mode choice MUST be kept when switching between Timeline and Circle on the same page.
- **FR-011**: Every Circle drop MUST remain one undo step (F018), including all the tasks it pushed.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For every drag rule case in the shared tests, the Circle and the Timeline give the same result (100% match).
- **SC-002**: A user can shift the rest of the day on the Circle in one drag, without switching to the Timeline.
- **SC-003**: Other tasks visibly follow the drag with no noticeable lag on a typical day (up to 30 tasks).
- **SC-004**: No drag on the Circle leaves overlapping Overlay-off tasks or more than 3 tasks at one moment.

## Assumptions

- Move only on the Circle; resizing stays in the task dialog and the Timeline (clarified).
- Onboarding keeps the Timeline only, so it is unaffected.
- Existing switches keep their current settings and apply to both charts: overnight tasks (off) and pushing tasks above (off).
- The Push mode choice is not saved to the account and resets when the page is left, as today.
- No server change: the Circle uses the same save as the Timeline.
- Verified by unit tests on the shared rules and end-to-end tests of Push mode and the 3-task limit on the Circle.

## Out of Scope

- Resizing tasks on the Circle.
- New drag rules or changes to how the Timeline behaves.
- Saving the Push mode choice across visits.
