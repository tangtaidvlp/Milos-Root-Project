# Contract: Undo UI and module API (F018)

## Where

| Screen | Undo/Redo | Notes |
|---|---|---|
| Today (single board, plan shown) | Buttons + shortcuts | Hidden/off while reflection mode is on (FR-013), including Compare |
| Default routine page (Weekday/Weekend) | Buttons + shortcuts | Acts on the tab shown |
| Onboarding setup | Buttons + shortcuts | Same editor as the Default routine page |

The buttons sit at the left end of the board toolbar, after the clock on Today (`BoardProps.toolbarStart`). They never fold into "More", and "More" keeps its place on the right. They appear in both the Timeline and Circle views and at every width.

## Buttons (`UndoRedoButtons`)

- Two `ui-icon-btn` buttons (32×32) in a `role="group"` named "Undo and redo".
- Accessible names "Undo" and "Redo". The `title` shows what they act on, e.g. `Undo: Move "Gym"`.
- Disabled when there is nothing to undo/redo, while an undo/redo runs, or while another change is saving.

## Shortcuts (`useUndoShortcuts`)

| Keys | Action |
|---|---|
| Cmd+Z / Ctrl+Z | Undo |
| Cmd+Shift+Z / Ctrl+Shift+Z, Cmd+Y / Ctrl+Y | Redo |

Ignored when focus is in a text-entry field, when a dialog (`[aria-modal="true"]`) is open, when the event is already handled, or with Alt. A handled shortcut prevents the browser default.

## Messages (`UndoNotices`, bottom `BoardNotice`, 5 s)

| Case | Text | Role |
|---|---|---|
| Undo ok | `Undone: <label>` | status |
| Redo ok | `Redone: <label>` | status |
| Undo fails, 4xx | `Couldn't undo: <server message>` | alert |
| Undo fails, other | `Couldn't undo. Try again.` | alert |
| Redo fails | Same texts with "redo" | alert |

Labels:
- `Add "X"`, `Delete "X"`, `Move "X"`, `Resize "X"`, `Mark "X" done`, `Mark "X" not done`, `Edit "X"`;
- `Move N tasks` (time-only, several), `Change N tasks`;
- explicit: `Clean up`, `Reset day`, `Copy Weekday to Weekend`, `Buddy's changes`.

## Module API (`features/undo`)

```ts
// utils/undoHistory.ts (pure)
undoKey(userId: string, scope: 'daily' | 'default', routine: string): string
toSnapshot(task: BoardTask): TaskSnapshot | null         // null when the task has no id
diffTasks(before: TaskSnapshot[], after: TaskSnapshot[]): TaskChange[]
describeChanges(changes: TaskChange[]): string
withStep(history: RoutineHistory, step: UndoStep): RoutineHistory      // cap 10, clears redo
undoRequest(step: UndoStep): TaskChanges
redoRequest(step: UndoStep): TaskChanges
afterUndo(history: RoutineHistory, step: UndoStep, createdIds: string[]): RoutineHistory
afterRedo(history: RoutineHistory, step: UndoStep, createdIds: string[]): RoutineHistory

// hooks/useUndoRedo.ts (store + hook)
recordUndoStep(key: string | null, before: { id?: string; tasks?: BoardTask[] } | null,
               after: { id?: string; tasks?: BoardTask[] }, label?: string): void
clearUndoHistory(): void
useUndoRedo(key: string | null, options: {
  apply: (changes: TaskChanges) => Promise<string[]>   // created ids, request order
  reload: () => Promise<unknown>
  blocked: boolean                                     // a change of this routine is saving
}): UndoRedoControls  // canUndo, canRedo, undoLabel, redoLabel, busy, blocked, undo, redo,
                      // notice, error, dismissNotice, dismissError

// hooks/useUndoShortcuts.ts
useUndoShortcuts(controls: Pick<UndoRedoControls, 'undo' | 'redo'>, enabled: boolean): void
```

`recordUndoStep` does nothing when `key` is null, when `before` has no `id` (no saved plan, research R6), or when the diff is empty.
