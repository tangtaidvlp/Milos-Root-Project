# Data model: Task category

## V3__task_category.sql

```sql
create table task_category (
    id       uuid         not null primary key,
    user_id  uuid         not null references users (id),
    name     varchar(40)  not null,
    color    varchar(32)  not null,
    includes varchar(300),
    purpose  varchar(300)
);
create unique index ux_task_category_user_name on task_category (user_id, lower(name));

alter table routine_task_template add column category_id uuid references task_category (id) on delete set null;
alter table daily_task            add column category_id uuid references task_category (id) on delete set null;
```

No index on `category_id`: tasks are always read by routine/day, never by category. Delete scans are rare and small.

V3 also inserts the 5 defaults for every existing user.

## TaskCategory
| Field | Rule |
|---|---|
| id | uuid |
| userId | owner; never from the request body |
| name | required, trimmed, 1–40, unique per user ignoring case |
| color | palette id (e.g. `blue`); null on create → next palette colour by count; unknown → 400 |
| includes | optional, ≤300 |
| purpose | optional, ≤300 |

Max 30 per user. No state transitions.

## Changed
- `RoutineTaskTemplate.categoryId`, `DailyTask.categoryId`: nullable `UUID`, must be one of the owner's categories.
- `DayTaskRow(date, name, completed, routineItemId, durationMinutes, categoryId)`.

## Defaults (seeded at sign-up)
The 5 rows in spec User Story 2, text as written there.
