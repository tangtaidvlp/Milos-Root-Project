# Contract: App config and Reflection while off (F024)

## GET /api/v1/app-config

App-wide settings the frontend needs. These are not user data.

- **Auth**: signed-in user (Bearer token), the same as other `/api/v1` endpoints.
- **Request**: no body, no parameters.
- **200 OK**

```json
{ "reflectionEnabled": false }
```

| Status | When | Body |
|---|---|---|
| 200 | Always, when signed in | `AppConfigView` |
| 401 | No or invalid token | `ApiError` |

The frontend calls it once per app load. While the call is in flight or after it fails, the frontend treats `reflectionEnabled` as `false`.

## Reflection endpoints while off

Every endpoint under `/api/routine-manager/daily-reflection/{userId}/{date}`:

- `GET`
- `POST`
- `POST /tasks`
- `PUT /tasks`
- `DELETE /tasks`
- `POST /feedback`

While `reflectionEnabled` is `false`, each of these answers:

| Status | Body |
|---|---|
| 404 | `ApiError` `{ "status": 404, "error": "Not Found", "message": "Reflection is not available", "timestamp": "…" }` |

- The 404 is returned before the ownership check and before the date or body is parsed.
- Nothing is stored or changed.

While `true`, the endpoints behave as before, with no change.

## Buddy chat while off

`POST /api/v1/users/{userId}/buddy/messages`:
- The request and response shapes don't change.
- A `page` of `{ "kind": "REFLECTION", "date": D }` is accepted and treated as `{ "kind": "TODAY", "date": D }`.
- `changes` never contains `REFLECTION` scope items.
