# Tasks: Self Lessons

**Input**: [plan.md](plan.md), [spec.md](spec.md), [data-model.md](data-model.md), [contracts/lessons-api.md](contracts/lessons-api.md)

**Tests**: Requested (user asked for e2e; constitution requires unit + component tests).

Paths: `BE` = `ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager`, `BT` = `ms-personal-routine-manager/src/test/java/com/tom/payment/routinemanager`, `FE` = `ui-personal-routine-manager`.

## Phase 1: Setup

- [x] T001 Create branch `feat/F029-self-lessons` in both submodules (`ms-personal-routine-manager`, `ui-personal-routine-manager`) from `origin/main`

## Phase 2: Foundational (BE storage + rules)

- [x] T002 [P] Add Flyway migration `ms-personal-routine-manager/src/main/resources/db/migration/V4__lesson.sql`: table `lesson` (`id uuid pk`, `user_id uuid not null` FK `fk_lesson_user` → `users(id)`, `lesson_text varchar(1000) not null`, `created_at`/`updated_at timestamp(6) with time zone not null`), index `idx_lesson_user (user_id, created_at)`
- [x] T003 [P] Add entity `BE/model/Lesson.java` mirroring `PersonalGoal.java` (field `text` → column `lesson_text`, length 1000)
- [x] T004 [P] Add `BE/repository/LessonRepository.java`: `findByUserIdOrderByCreatedAtDescIdDesc`, `findByIdAndUserId`, `countByUserId`
- [x] T005 [P] Add `BE/funcs/LessonRules.java`: `TEXT_MAX = 1000`, `normalize(text)` trims; blank → "Lesson is required."; >1000 → "Lesson must be 1000 characters or fewer."; `limitReached(cap)` → "You can have up to {cap} lessons."
- [x] T006 [P] Add `BE/config/LessonProperties.java` `@ConfigurationProperties("app.lessons")` record `maxPerUser` (default 100) and `app.lessons.max-per-user: 100` in `application.yml`
- [x] T007 [P] Unit test `BT/unit/LessonRulesTest.java` (trim, blank, null, exactly 1000, 1001, limit message)

## Phase 3: US1 Keep my lessons (P1) 🎯 MVP

**Independent test**: CRUD via API and page; data survives reload.

- [x] T008 [US1] Add DTOs `BE/dto/LessonRequest.java` (`text`), `LessonView.java` (`id,text,createdAt,updatedAt`, `of(Lesson)`), `LessonListView.java` (`lessons`, `limit`)
- [x] T009 [US1] Add `BE/service/LessonService.java`: list newest first, create (count under `userRepository.findLockedById`, 409 at cap), update, delete; 400 from rules, 404 "Lesson not found" when not owner's
- [x] T010 [US1] Add `BE/api/LessonController.java` at `/api/v1/users/{userId}/lessons` per contract; `CurrentUserGuard` on every route
- [x] T011 [US1] Component test `BT/component/LessonComponentTest.java`: create 201, list newest first + limit, update 200, delete 204, 400 blank, 404 other user's lesson, 403 other user's path
- [x] T012 [P] [US1] FE types + API `FE/src/features/lessons/types/lesson.ts`, `FE/src/features/lessons/api/lessons.ts` via `apiRequest`
- [x] T013 [P] [US1] FE rules `FE/src/features/lessons/utils/lessonRules.ts` (`LESSON_TEXT_MAX = 1000`, `validateLessonText`) + `lessonRules.test.ts`
- [x] T014 [US1] FE `FE/src/features/lessons/components/LessonForm.tsx` (labelled textarea, char counter, Save/Cancel) and `FE/src/features/lessons/pages/LessonsPage.tsx` (PageHeader, empty state, list newest first with created date, edit, delete with confirm, plain-text render)
- [x] T015 [US1] Wire nav: `LightbulbIcon` in `FE/src/components/icons/Icons.tsx` (+ export in `index.ts`), entry `{ id: 'lessons', label: 'Lessons', path: '/lessons' }` after Personal Setting in `FE/src/components/layout/navEntries.ts`, route in `FE/src/app/App.tsx`

## Phase 4: US2 Lesson limit (P1)

**Independent test**: with cap 2, 3rd add refused (409) and "Add lesson" disabled.

- [x] T016 [US2] Component test: at cap → 409 with cap message (set cap via `LessonProperties` bean value used by the test, or create `limit` lessons)
- [x] T017 [US2] FE page: counter "n / limit", "Add lesson" disabled at cap with message "You can have up to {limit} lessons."; 409 message shown if hit anyway

## Phase 5: Polish

- [x] T018 E2E journey `FE/e2e/lessons.spec.ts`: open from sidebar, add, edit, delete, reload persists
- [x] T019 [P] Docs: `FE/src/features/lessons/CLAUDE.md`, `FE/src/components/layout/CLAUDE.md` (Lessons nav entry), BE `.claude/rules` or `CLAUDE.md` note if a rules file lists endpoints
- [x] T020 Verify: BE `./gradlew test`; FE `pnpm lint && pnpm test && pnpm build && pnpm test:e2e e2e/lessons.spec.ts`

## Dependencies

- T002–T007 → T008–T011 (BE US1) → T016
- FE T012–T013 parallel with BE; T014 → T015 → T017 → T018
- US2 builds on US1 (same service/page).

## Parallel examples

- BE: T002, T003, T004, T005, T006 together.
- FE: T012 + T013 while BE service is built.

## Implementation strategy

MVP = US1; US2 is small and ships in the same PR. One PR per submodule, then root bumps both pointers.
