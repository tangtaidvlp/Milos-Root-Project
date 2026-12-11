# Changed endpoints

## Daily task `completed` becomes nullable

Affects every daily task body (`DailyTaskView`, `PUT /api/routine-manager/daily-routine/tasks`, create, task-changes).

- Response: `completed` is `true`, `false` or `null` (untouched).
- `PUT /daily-routine/tasks`: full replace, `completed: null` resets to untouched.
- Create: omitted or `null` → untouched.
- `task-changes` update: `completed` omitted/`null` = unchanged (as today).

FE `DailyTask.completed: boolean | null`.

## Removed from Personal target

`BuddyNoticedSection` no longer mounted on `/personal-target`; mounted on `/analytics`. Noticed-items API unchanged.

## Nav

Analytics entry loses its `'Soon'` badge.
