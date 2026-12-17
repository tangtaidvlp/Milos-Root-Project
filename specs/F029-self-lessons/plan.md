# Implementation Plan: Self Lessons

**Branch**: `feat/F029-self-lessons` | **Date**: 2026-12-18 | **Spec**: [spec.md](spec.md)

## Summary

New "Lessons" sidebar page: per-user CRUD of free-text lessons, capped by an app setting (default 100). Copies the Personal Goals (F013) CRUD pattern without Buddy review or AI access.

## Technical Context

**Language/Version**: BE Java 25 / Spring Boot 4.1; FE TypeScript, React 19, Vite 8

**Primary Dependencies**: Existing only (Spring Web/JPA, Flyway; React Router). No new dependency.

**Storage**: PostgreSQL, new table `lesson` (Flyway `V4__lesson.sql`)

**Testing**: BE JUnit unit + component (`BaseComponentTest`); FE Vitest unit + one Playwright journey

**Target Platform**: EC2 (BE), GitHub Pages (FE)

**Project Type**: Web application (BE + FE submodules)

**Performance Goals**: Standard; list ≤ cap rows

**Constraints**: Cap via `app.lessons.max-per-user` (default 100); text ≤ 1000 chars

**Scale/Scope**: 1 page, 4 endpoints, 1 table

## Constitution Check

| Principle | Status |
|---|---|
| I Clean Code | Pass: `Lesson*` names mirror `PersonalGoal*` pattern |
| II Clean Architecture | Pass: DTOs at API, rules in `funcs/LessonRules`, entity never crosses API |
| III YAGNI | Pass: no new deps/layers; no search, tags, paging |
| IV Security | New user data: `CurrentUserGuard` + owner-scoped lookups, server-side validation, plain-text render, not in Buddy context |
| V Performance | One indexed query `(user_id, created_at)`, bounded by cap; no pagination |
| Constraints | `ApiError` errors, FE/BE shapes in same feature, new Flyway `V4` |

Post-design re-check: Pass.

## Project Structure

### Documentation (this feature)

```text
specs/F029-self-lessons/
├── plan.md  research.md  data-model.md  quickstart.md
├── contracts/lessons-api.md
└── tasks.md
```

### Source Code

```text
ms-personal-routine-manager/src/main/
├── resources/db/migration/V4__lesson.sql
├── resources/application.yml                 # app.lessons.max-per-user: 100
└── java/.../routinemanager/
    ├── api/LessonController.java
    ├── config/LessonProperties.java
    ├── dto/LessonRequest.java, LessonView.java, LessonListView.java
    ├── funcs/LessonRules.java
    ├── model/Lesson.java
    ├── repository/LessonRepository.java
    └── service/LessonService.java
ms-personal-routine-manager/src/test/java/.../
├── unit/LessonRulesTest.java
└── component/LessonComponentTest.java

ui-personal-routine-manager/
├── src/components/layout/navEntries.ts       # + Lessons entry
├── src/components/icons/Icons.tsx            # + LightbulbIcon
├── src/app/App.tsx                           # + /lessons route
├── src/features/lessons/
│   ├── CLAUDE.md
│   ├── api/lessons.ts
│   ├── types/lesson.ts
│   ├── utils/lessonRules.ts (+ .test.ts)
│   ├── components/LessonForm.tsx
│   └── pages/LessonsPage.tsx
└── e2e/lessons.spec.ts
```

**Structure Decision**: Existing BE package layout and FE feature-folder layout.

## Complexity Tracking

None.
