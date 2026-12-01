# Data Model: Toggle off Reflection

No database change. Stored reflections (`daily_reflection`, `reflection_task`) are kept unchanged whether the switch is on or off (FR-007).

## Reflection switch (configuration)

| Field | Type | Default | Source |
|---|---|---|---|
| `app.reflection.enabled` | boolean | `false` | `application.yml`, overridable with the env var `APP_REFLECTION_ENABLED` |

- App-wide. It is not per user and not stored in the database.
- Read at startup. A change takes effect after a restart.

## AppConfigView (response DTO)

| Field | Type | Meaning |
|---|---|---|
| `reflectionEnabled` | boolean | The switch's current value |
