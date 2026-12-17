# Research: Self Lessons

## R1 Pattern
- Decision: Copy F013 Personal Goals CRUD (controller → service → repository, `funcs/*Rules`, user-row lock on create).
- Rationale: Proven, tested, consistent.
- Alternatives: Generic "notes" module — rejected (YAGNI).

## R2 Cap configuration
- Decision: `@ConfigurationProperties("app.lessons")` record `LessonProperties(int maxPerUser)`, default 100 in `application.yml`; env `APP_LESSONS_MAX_PER_USER` overrides. GET returns `limit` so FE never hard-codes it.
- Alternatives: per-user setting — rejected in clarification.

## R3 Concurrency at cap
- Decision: create counts under `userRepository.findLockedById` (as goals). Two tabs can't exceed the cap.

## R4 Ordering
- Decision: newest first, `created_at desc, id desc`.

## R5 Buddy isolation
- Decision: no change to `BuddyContextService`; lessons are only read by `LessonService`.

## R6 Icon
- Decision: add `LightbulbIcon` to `Icons.tsx` (same SVG style); no icon library.
