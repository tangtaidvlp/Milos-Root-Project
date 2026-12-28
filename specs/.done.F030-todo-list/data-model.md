# Data Model: To-do List

Flyway `V5__todo.sql`.

## `todo`

| Column | Type | Rule |
|---|---|---|
| `id` | uuid pk | |
| `user_id` | uuid not null, FK `users` | owner |
| `title` | varchar(255) not null | trimmed, required |
| `notes` | varchar(1000) | blank → null |
| `due_date` | date | |
| `priority` | varchar(10) | `HIGH`, `MEDIUM`, `LOW` |
| `duration_minutes` | integer | 1–1440 |
| `category_id` | uuid, FK `task_category` on delete set null | must be the owner's; cleared by `TaskCategoryService.delete` |
| `completed_at` | timestamptz | null = open |
| `created_at` | timestamptz not null | |

Index `(user_id, completed_at)`.

## `todo_step` (element collection)

`todo_id` (FK, on delete cascade), `position` (pk with `todo_id`), `step_text` varchar(255) not null, `done` boolean not null. At most 50.

## `daily_task` (changed)

`todo_id` uuid null, FK `todo` on delete set null, unique. Read-only in the API. Non-null → `completed` is never null.

## Rules

- At most `app.todos.max-open` (500) open to-dos, checked under the user-row lock on create and reopen → 409.
- Schedule:
  - done to-do → 409; past day → 400; future day without a plan → 409;
  - existing block today or later → deleted; existing past block → unlinked, stays `completed = false`;
  - new block: title, category, duration (default 30), `completed = false`.
- Done, either side: `todo.completed_at` and the linked block's `completed` change in one transaction.
- Delete a to-do: its block is unlinked and keeps `completed`.
