# Implementation Plan: Toggle off Reflection

**Branch**: `feat/F024-toggle-off-reflection` | **Date**: 2026-12-01 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/F024-toggle-off-reflection/spec.md`

## Summary

A new backend property, `app.reflection.enabled`, is off by default. The frontend reads it from a new `GET /api/v1/app-config` endpoint. While it is off:

- **Today page**: the Plan/Reflection switch and the "Reflection is for past days" hint are not shown. The page never enters Reflection mode, so it never loads a reflection.
- **Reflection endpoints**: all reflection endpoints answer `404` with an `ApiError` body.
- **Buddy tools**: Buddy gets no reflection tools. `getReflection` moves into `ReflectionAiTools`, so all four reflection tools are left out together.
- **Buddy context**: no reflection notes are included, and the chat role text drops its reflection rules and says reflections are off.
- **Buddy page**: a `REFLECTION` page sent by the client is treated as `TODAY` for the same date.

No schema change. Stored reflections are not touched.

## Technical Context

**Language/Version**: Java 25 (Spring Boot 4.1, Spring AI 2.0), TypeScript 5 (React 19, Vite 8)

**Primary Dependencies**: existing only; nothing new

**Storage**: PostgreSQL; no change (reflection tables are kept as-is)

**Testing**: JUnit 5 + Testcontainers (Postgres) component tests, pure unit tests; Vitest + Testing Library; Playwright e2e

**Target Platform**: EC2 backend, GitHub Pages SPA

**Project Type**: web application (backend `ms-personal-routine-manager/`, frontend `ui-personal-routine-manager/`)

**Performance Goals**: no change; `app-config` is one small read per app load

**Constraints**: switch changes take effect on restart (configuration); no per-user state

**Scale/Scope**: about 10 backend files, about 4 frontend files, plus tests

## Constitution Check

| Principle | Status | Notes |
|---|---|---|
| I. Contract-first | ✅ | `contracts/app-config-api.md` defines the new endpoint and the reflection endpoints' 404 while off. DTO is a record. Errors use `ApiError`. Old frontends only lose Reflection while it is off, which is the intended behaviour; frontend and backend release together. |
| II. Testing | ✅ | Pure unit tests for page parsing and role text. Component tests (Postgres) for 404s and `app-config`. A fake-model test checks the tool list. Vitest for the hook and page. e2e for the off state. |
| III. Data changes | ✅ | No schema change. Reads stay side-effect free. |
| IV. Security | ✅ | `app-config` needs sign-in like every other `/api/v1` endpoint and returns no user data. Reflection endpoints keep their ownership checks when on. |
| V. Constrained AI agency | ✅ | Least agency improves: reflection tools aren't registered while off. The switch is configuration, not code. |
| VI. Frontend | ✅ | Feature-sliced hook in `features/app-config`. No new UI controls, so nothing new for accessibility to check. |
| IX. Simplicity | ✅ | One property, one endpoint, one hook. No admin screen and no per-user flag. |

Re-checked after Phase 1 design: still passes. Complexity Tracking is not needed.

## Project Structure

### Documentation (this feature)

```text
specs/F024-toggle-off-reflection/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/app-config-api.md
└── tasks.md            # /speckit-tasks
```

### Source Code

```text
ms-personal-routine-manager/src/main/java/com/tom/payment/routinemanager/
├── config/ReflectionProperties.java            # NEW  app.reflection.enabled (default false)
├── dto/AppConfigView.java                      # NEW  { reflectionEnabled }
├── api/AppConfigController.java                # NEW  GET /api/v1/app-config
├── api/DailyReflectionController.java          # 404 on every endpoint while off
├── funcs/BuddyPageRules.java                   # REFLECTION → TODAY while off
├── funcs/BuddyRolePrompt.java                  # chat text without reflection rules while off
├── service/BuddyContextService.java            # no reflection notes while off
├── service/GeminiBuddyAiService.java           # register ReflectionAiTools only while on
├── service/aitools/BuddyReadTools.java         # getReflection moves out ...
└── service/aitools/ReflectionAiTools.java      # ... into here
ms-personal-routine-manager/src/main/resources/application.yml       # app.reflection.enabled: false
ms-personal-routine-manager/src/test/resources/application-test.yml  # enabled: true (existing tests)

ui-personal-routine-manager/src/
├── features/app-config/api/appConfig.ts        # NEW  fetchAppConfig()
├── features/app-config/hooks/useAppConfig.ts   # NEW  cached; false until loaded or on error
├── features/reflection/hooks/useReflectionMode.ts   # disabled → never in Reflection
└── features/daily/pages/DailyRoutinePage.tsx   # no switch/hint while off
ui-personal-routine-manager/e2e/reflection.spec.ts       # runs only when on
ui-personal-routine-manager/e2e/reflection-off.spec.ts   # NEW, runs only when off
```

**Structure Decision**: the existing two subprojects, with no new modules.
