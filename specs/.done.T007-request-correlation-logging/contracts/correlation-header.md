# Contract: `X-Correlation-Id`

Applies to every backend HTTP endpoint.

**Request header** (optional): `X-Correlation-Id: <id>`
- Accepted if it matches `^[A-Za-z0-9_-]{1,64}$`.
- Missing or invalid: the backend generates a UUID. The request is never rejected because of this header.
- The FE sends a new UUID per `apiRequest` call and reuses it on the 401 refresh retry.

**Response header** (always, success and error): `X-Correlation-Id: <id used>`
- Exposed to the browser via CORS `Access-Control-Expose-Headers`.

**Log line** (BE, every line during the request):
`... [<correlationId>] [<userId or empty>] <logger> : <message>`

**Summary line** (BE, INFO, one per request):
`<METHOD> <path> -> <status> in <ms> ms (<Controller.method or ->)`

**Scheduled jobs**: each run logs with `job-<uuid>`, no user id.
