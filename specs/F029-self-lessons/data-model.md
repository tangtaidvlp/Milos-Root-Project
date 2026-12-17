# Data Model: Self Lessons

## Lesson (`lesson`)

| Field | Type | Rules |
|---|---|---|
| id | uuid PK | generated |
| user_id | uuid, FK `users(id)` | owner; never from body |
| lesson_text | varchar(1000) not null | trimmed, 1..1000 chars |
| created_at | timestamptz not null | set on create |
| updated_at | timestamptz not null | set on create/update |

Index: `idx_lesson_user (user_id, created_at)`.

## Rules (`LessonRules`, mirrored by FE `lessonRules.ts`)
- `TEXT_MAX = 1000`
- blank → "Lesson is required."
- too long → "Lesson must be 1000 characters or fewer."
- at cap → "You can have up to {cap} lessons." (409)
