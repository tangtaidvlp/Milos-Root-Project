# Quickstart: Task category

Prereqs: BE on `localhost:8080` (`./gradlew bootRun`), FE on `localhost:5173` (`pnpm dev`).

1. Register a new user → Personal Setting shows the 5 default categories (US2-1).
2. Add "Spiritual", rename it, add "spiritual" again → 409 message; delete it (US2).
3. Weekday routine: add "Coding" with Work & Study → it shows after reload; open tomorrow → its task has Work & Study (US1-1, 2).
4. Change today's "Coding" to Rest & Leisure → routine item keeps Work & Study; undo → back to Work & Study (US1-3, FR-007).
5. Delete Work & Study → those tasks show no category (FR-011).
6. Ask Buddy "add review code at 14:00 today" → task has Work & Study (US3, manual; LLM).
7. Seed finished days (BE test fixtures) → Analytics shows per-day and total hours per category; a not-done task isn't counted (US4).

Checks: `./gradlew test` (BE), `pnpm lint && pnpm test && pnpm build` (FE).
