# Lessons API

Base: `/api/v1/users/{userId}/lessons`. All routes: JWT; `CurrentUserGuard` (404 unknown user, 403 other user). Errors use `ApiError`.

| Method | Path | Body | Success | Errors |
|---|---|---|---|---|
| GET | `/` | — | 200 `{ "lessons": Lesson[], "limit": 100 }` newest first | — |
| POST | `/` | `{ "text": string }` | 201 `Lesson` | 400 blank/too long, 409 at cap |
| PUT | `/{lessonId}` | `{ "text": string }` | 200 `Lesson` | 400, 404 not owner's/missing |
| DELETE | `/{lessonId}` | — | 204 | 404 |

`Lesson`: `{ "id": uuid, "text": string, "createdAt": ISO, "updatedAt": ISO }`

## UI
- Sidebar entry "Lessons" (`/lessons`, id `lessons`), after "Personal Setting".
- Page: header "Lessons", counter "n / limit", "Add lesson" (disabled at cap with cap message), list of cards (text, created date, Edit, Delete with confirm), empty state text.
