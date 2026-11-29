# Data model (F019)

No stored data changes; no server change.

Client-only shapes (existing, now shared by both charts):

- **TimedTask** `{ id, start, duration, overlay? }` — a task in minutes.
- **DragChange** `{ mode: 'move' | 'resize', taskId, originalStart, originalDuration, liveStart, liveDuration }` — one live drag. The Circle only sends `move`.
- **Position** `{ start, duration }` — where a task is shown or saved.
- **Push mode** — boolean held by the page; reset when the page is left.
