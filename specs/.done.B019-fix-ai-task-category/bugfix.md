# Bugfix: Buddy can't change a default-routine task's category

**Bugfix Branch**: `fix/B019-fix-ai-task-category`
**Created**: 2026-12-12
**Status**: Closed (PR #29 merged `13d2e9b`, deployed 2026-12-12, CD run 48963357888)
**Affected project(s)**: ms-personal-routine-manager
**Input**: "AI can't update the default task category, dry review"

## 1. Report

**Expected behavior**: User asks Buddy "set Coding in my weekday routine to Work & Study"; Buddy updates the task's category (F026 FR-005, US3).

**Actual behavior**: Buddy does not change the category (says it can't, or changes nothing).

**Environment**: Any profile, Buddy chat on the Default routine page (or via `getDefaultRoutine`).

**Severity**: Medium (F026 Buddy story broken for edits; manual edit still works)

## 2. Reproduction

**Smallest reproduction**: On the Default routine page, ask Buddy to change one task's category to an existing category name.

**Reproduced?**: Not run (dry review). Regression test below makes it reproducible without the model.

## 3. Investigation

| # | Hypothesis | How it was tested | Result |
|---|------------|-------------------|--------|
| H1 | Tool → service fails | Live log: `LazyInitializationException` on `DefaultRoutine.tasks` in `updateDefaultRoutineTasks`. Dry review missed it: tests wrap tool calls in `tx.execute` | **Confirmed (main cause)** |
| H2 | Tool description hides the capability | `updateDefaultRoutineTasks`: "Can change name, time, duration or color (palette id)." — no category. Same in `DailyRoutineAiTools.updateDailyTasks`. Add tools also omit it | Confirmed |
| H3 | Buddy can't see a task's current category | `BuddyContextService.pageText` and `BuddyReadService` `TaskLine` = id, name, start, duration, completed, color — no category | Confirmed |
| H4 | Category list cut from the prompt by size budget | `BuddyContextPrompt.fit` cuts categories before goals' howToHelp | Possible on long contexts; not checked |

## 4. Root Cause

**Location**: `service/aitools/DefaultRoutineAiTools.java` (update/add `@Tool` descriptions), `service/aitools/DailyRoutineAiTools.java` (same), `service/BuddyContextService.java` + `service/aitools/BuddyReadService.java` (`TaskLine`)

**Cause**:
1. `DefaultRoutineAiTools` update/delete read the lazy `routine.getTasks()` with no session (open-in-view off), so every Buddy update/delete of a default-routine task fails. Daily tools were fixed the same way in bug-0005 (`tasksOf`); default tools were missed.
2. The model is told the update tool changes only name/time/duration/color and never sees tasks' current category.

**Blast radius**: All Buddy updates/deletes of default-routine tasks (1); Buddy category edits on any task (2). Manual edits unaffected.

## 5. Regression Test

**Test kind**: Unit

**Tests** (all failed before the fix, as expected):
- `component/BuddyActionsComponentTest.defaultRoutineWriteToolsWorkOutsideAnyTransaction`: update + delete tools called with no transaction. Before: `Failed to update tasks: Cannot lazily initialize collection of role '...DefaultRoutine.tasks'`.
- `component/TaskCategoryComponentTest.buddyChangesATaskCategoryAndSeesCategoryNamesWhenReading`: Buddy update sets the category; `getDefaultRoutine` / `getDayPlan` show its name. Before: no `category` field.
- `unit/BuddyToolSchemaTest.taskAddAndUpdateToolDescriptionsMentionCategory`. Before: `addDefaultRoutineTasks` description had no "category".
- `component/BuddyChatComponentTest.buddyGetsTheSavedDataOfThePageInView`: Today and Default routine task lines carry the category name. Before: missing.

## 6. Fix

- `DefaultRoutineService.tasksOf(routine)` (repository query, read-only tx), used by update/delete tools.
- `@Tool` descriptions of add/update (default + daily) name category.
- `TaskCategoryService.namesById`; `TaskLine` + `category` (name, null = none) in `BuddyContextService` page text and `BuddyReadService` (`ReflectionAiTools` passes null).
- No API, FE or schema change. Low-impact follow-ups in `AI-project-docs/bugs/low-impact.MD`.

## 7. Verification

- [x] Regression tests pass
- [x] Full suite: H2 468 tests, 0 failures, 7 skipped (Postgres-only)
- [x] Build
- [x] Manual: Buddy changes a default-routine task's category on the Default routine page (owner, local, 2026-12-12)
- [x] CI (Postgres) green on PR and `main`
