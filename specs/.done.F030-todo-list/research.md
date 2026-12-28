# Research: To-do List

| # | Decision | Why | Rejected |
|---|---|---|---|
| R1 | The link is one nullable, unique `daily_task.todo_id` | Removing a block by any path (delete, Reset day, undo, Buddy) unschedules the to-do with no extra code; the unique index enforces one block per to-do | A `scheduled_*` copy on the to-do (two sources of truth); a link table |
| R2 | A linked block stores `completed = false`, never null | `TaskDoneRules` treats only null as done once passed (F025), so FR-014 needs no change to board, history or analytics | A "linked" flag in every done rule |
| R3 | `TodoLinkService` owns done-state sync. `DailyRoutineService` calls it; `TodoService` uses it | One place for FR-013; no circular dependency | Sync in each controller; JPA listeners |
| R4 | Steps are an ordered `@ElementCollection`, replaced with the to-do on PUT | Add, edit, tick, reorder and delete are one request | A step entity with its own endpoints |
| R5 | One GET returns all open to-dos (≤ 500); views, search and sort run in the browser. Done is paged | Instant view switches; no query options | Server-side filters |
| R6 | Panel → Timeline uses native HTML5 drag and drop | No dependency; browser auto-scroll; touch uses "Schedule" (FR-011) | A drag library; extending the pointer-based board drag |
| R7 | Buddy never deletes: it proposes, a card confirms, and the app calls the normal DELETE | Same pattern as goal proposals (F013); the model can't get around it | Counting deletions per message |
| R8 | Undo carries `todoId` in the task snapshot; create relinks only when the to-do is the user's and unlinked, else makes an ordinary task | Undo never fails because of a stale link | Refusing the whole undo step |
