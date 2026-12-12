# Task categories API

Base: `/api/v1/users/{userId}/task-categories`. Owner only (`CurrentUserGuard`). Errors use `ApiError`.

| Method | Path | Body | Response |
|---|---|---|---|
| GET | `` | — | `200 TaskCategoryView[]`, ordered by name |
| POST | `` | `TaskCategoryRequest` | `201 TaskCategoryView` |
| PUT | `/{categoryId}` | `TaskCategoryRequest` | `200 TaskCategoryView` |
| DELETE | `/{categoryId}` | — | `204`; tasks in it become uncategorised |

```json
// TaskCategoryRequest
{ "name": "Work & Study", "color": "blue", "includes": "Job tasks, coding", "purpose": "Career progress" }
// TaskCategoryView
{ "id": "uuid", "name": "Work & Study", "color": "blue", "includes": "Job tasks, coding", "purpose": "Career progress" }
```

Errors: `400` blank/too-long name, field over 300, 31st category, unknown colour id; `404` unknown or another user's id; `409` duplicate name (case-insensitive).
