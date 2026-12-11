# Contract: Buddy's tools and turn (internal, the model's interface)

Builds on F021 ([buddy-context.md](../../F021-buddy-shared-context/contracts/buddy-context.md), [changed-endpoints.md](../../F021-buddy-shared-context/contracts/changed-endpoints.md)): no tool takes a `userId`; the user comes from `ToolContext`.

## Tools per chat request

All passed with `.tools(...)` on one `ChatClient` that has no default tools:

| Bean | Tools | Writes |
|---|---|---|
| `DailyRoutineAiTools` | `addDailyTasks`, `updateDailyTasks`, `deleteDailyTasks` | day plan (F020 actor `BUDDY`, past-day rules unchanged) |
| `DefaultRoutineAiTools` | `addDefaultRoutineTasks`, `updateDefaultRoutineTasks`, `deleteDefaultRoutineTasks` | default routine |
| `ReflectionAiTools` | `addReflectionTasks`, `updateReflectionTasks`, `deleteReflectionTasks` | reflection (must exist, unchanged) |
| `BuddyReadTools` (new) | `getDayPlan(date)`, `getDefaultRoutine(type DAILY\|WEEKEND)`, `getReflection(date)` | none; never creates a row |
| `GoalProposalTool` (per turn) | `proposeGoal` | none (proposal only) |

Reflection note call: same client, no tools.

## Read tool results

JSON (Jackson-escaped), same fields as F021's page section:

- `getDayPlan` → `{date, isPast, tasks: [{id, name, start, durationMinutes, completed, color}]}` or `{date, isPast, noPlan: true}`.
- `getDefaultRoutine` → `{id, type, tasks: [{id, name, start, durationMinutes, color}]}` or `{type, missing: true}`.
- `getReflection` → `{date, exists: false}` or `{date, exists: true, tasks: [...], plannedTasks: [...]}`.
- Bad date / type → `Not done: <reason>.`

## `BuddyToolContext` (F021, extended)

| Member | Change |
|---|---|
| `USER_ID`, `of(UUID)`, `userId(ToolContext)` | unchanged (F021) |
| `TURN`, `of(BuddyTurn)` | new: map with `USER_ID` = `turn.userId()` and `TURN` = turn |
| `turn(ToolContext)` | new: `Optional<BuddyTurn>` |

## Per-tool rules (all 12 non-goal tools)

1. User from `BuddyToolContext.userId(ctx)`; missing → `Not done: no signed-in user.` (F021).
2. `turn.allowToolCall()` false (more than `app.ai.max-tool-calls`, default 8, in this message) → `Not done: too many steps in one message. Tell the user what you did so far and ask them to continue.`; nothing read or written.
3. Write tools only, after the service call returned: `turn.record(BuddyChange)`; scope `DAY` + date, `ROUTINE` + the routine's type, `REFLECTION` + date; summary e.g. `Added "Yoga" (18:00) to the plan for 2026-12-04`, `Removed "Gym" from the weekday routine`, `Changed "Run" in the reflection for 2026-12-02`. A refused or failed call records nothing.

## Fallback reply (`funcs/BuddyFallbackReply.text(changes)`)

```
I made these changes, but couldn't finish my reply:
- Added "Yoga" (18:00) to the plan for 2026-12-04
Ask me again if you need anything else.
```

Plain text, one line per change in order, no words from F021 `BuddyBaseRules.BLAME_WORDS`.

## Role text (`BuddyRolePrompt.forCall(BuddyCall.CHAT)`)

Replaces F021's four chat roles (`DEFAULT_ROUTINE_CHAT`, `DAILY_CHAT`, `REFLECTION_CHAT`, `PERSONAL_TARGET_CHAT` → one `CHAT`; `REFLECTION_FEEDBACK` stays). Content: you help with the plan, default routines, reflections and goals from any page; the page in view is the default target; when the target (day, routine, task) is unclear, ask one short question instead of guessing; for a day or routine not in view, read it first with the read tools and use their ids; the reflection is what really happened and is separate from the plan (on the Reflection page "I skipped X" changes the reflection); past days: no new tasks or time changes in the plan; goals are only proposed with `proposeGoal`; after changing anything, say briefly what changed and where; reflection tone rules (F007) when talking about the reflection. Reply length: `BuddyPage.replyKind()` (Today → day-to-day, else deep; F015).

## Mock (`MockBuddyAiService`, AI off)

- `add <name> at HH:mm` on a `TODAY` page → calls `addDailyTasks(page date, [{name, start, 30 min}], ctx)` and replies `Added <name> at HH:mm.`
- Anything else → `Mock Buddy (<page label>): <message>`.
- Note: unchanged deterministic text (from `MockReflectionAiService`).
