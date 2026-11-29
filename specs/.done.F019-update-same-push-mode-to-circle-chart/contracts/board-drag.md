# Contract: shared board drag (F019)

## `board/utils/dragSession.ts` (pure, unit-tested)

```ts
toTimedTasks(tasks: BoardTask[]): TimedTask[]
breaksCap(timed: TimedTask[], positions: Map<Id, Position>): boolean          // only tasks the drag changed
ranOutOfRoom(drag: DragChange, shown: Position | undefined): boolean          // Push mode hit 24:00 (move down or grow)
dropUpdates(tasks: BoardTask[], positions: Map<Id, Position>): BoardTask[]   // dragged + pushed tasks, save shape
```

## `board/hooks/useTaskDrag.ts`

```ts
useTaskDrag({ tasks, pushMode?, onTogglePushMode?, onPersistTaskChange?, onPersistError? }): {
  pushMode: boolean; togglePushMode: () => void
  drag: DragChange | null
  move(drag: DragChange): void        // live; Push mode "no room" → notice
  drop(drag: DragChange): Promise<void> // unchanged → nothing; cap broken → refuse + notice; else one save, lock until settled
  cancel(): void
  positionOf(task): Position          // Normal-mode Overlay-off task follows the pointer; else preview, pending, stored
  blocked: boolean; pending: boolean
  notice: string | null; dismissNotice(): void
}
```

Messages (unchanged): `No space left to push. The day ends at 24:00.`, `A time slot can hold at most 3 tasks.`, 4xx `ApiError` message, else `Something went wrong. Your change wasn't saved.`

## `BoardProps` / `BoardToolbar`

- `BoardProps`: add `onTogglePushMode?: () => void` (with `pushMode`, the page owns the state).
- `BoardToolbar`: `boardTools` → `showZoom` (default `true`); Push mode always shows.

## `RadialDayChart` props

- Remove `onMoveTask`. Add `positionOf?(task)`, `onDragMove?(task, minutes)`, `onDrop?(task, minutes)`, `onDragCancel?()`, `dragDisabled?` (saving), `blockedId?`.
