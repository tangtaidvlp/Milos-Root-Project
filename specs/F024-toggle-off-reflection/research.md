# Research: Toggle off Reflection

## R1. Where the switch lives

- **Decision**: a backend property, `app.reflection.enabled` (env `APP_REFLECTION_ENABLED`), default `false`. The frontend reads it from `GET /api/v1/app-config`.
- **Rationale**: FR-009 says frontend and backend must always agree. One source of truth on the server makes that true by design. Changing it takes a restart, which the spec allows.
- **Alternatives**:
  - A frontend build flag in `config/featureFlags.ts`. Rejected: two flags can drift apart, and the backend would still serve reflections and Buddy tools.
  - A field on the user settings response. Rejected: it's not a user setting.

## R2. How Buddy loses reflection tools

- **Decision**: move `getReflection` from `BuddyReadTools` into `ReflectionAiTools`. `GeminiBuddyAiService` registers `ReflectionAiTools` only while the switch is on.
- **Rationale**: Spring AI registers tools per object. Grouping all reflection tools in one object lets one condition remove them all (FR-005), with no per-method checks. Least agency (constitution V).
- **Alternatives**: keep `getReflection` in the read tools and have it refuse while off. Rejected: the model would still see a reflection tool and could keep offering it.

## R3. A `REFLECTION` page sent while off

- **Decision**: `BuddyPageRules.parse` maps `REFLECTION` to `TODAY` for the same date while off.
- **Rationale**: this is the spec's edge case (a stale tab). It doesn't error, and Buddy gets the day's plan as context.

## R4. What the reflection endpoints return while off

- **Decision**: `404` with `ApiError` message "Reflection is not available", for every endpoint under `/api/routine-manager/daily-reflection/...`, checked before ownership and parsing.
- **Rationale**: the constitution maps "missing" to 404. A disabled feature is missing to the client. It changes nothing (FR-004).

## R5. Buddy's role text while off

- **Decision**: `BuddyRolePrompt.forCall(call, reflectionEnabled)`. The `CHAT` text while off:
  - leaves out the reflection sentences and `getReflection` from the read-tool list;
  - adds: "Reflections are turned off. If the user tells you what really happened, don't try to record it: say reflections aren't available and offer to change the plan instead."
- **Rationale**: without the tools, the model would otherwise improvise (US2 scenario 1). `REFLECTION_FEEDBACK` can't be reached while off, because its endpoint is a 404.

## R6. Tests and the default-off switch

- **Decision**:
  - `application-test.yml` sets `enabled: true`, so all existing reflection tests keep working.
  - New off-state tests override it with `@TestPropertySource(properties = "app.reflection.enabled=false")`.
  - e2e reads `/api/v1/app-config`. `reflection.spec.ts` skips when off, and a new `reflection-off.spec.ts` skips when on.
- **Rationale**: both states stay covered, and the local default (off) matches what users get.
