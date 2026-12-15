# Quickstart: Ahead Planning

Prereq: BE `localhost:8080`, FE `localhost:5173` (see subproject CLAUDE.md).

## Automated
- BE: `cd ms-personal-routine-manager && ./gradlew test`
- FE: `cd ui-personal-routine-manager && pnpm lint && pnpm build && pnpm test`

## Manual
1. Sign in, go to tomorrow (no plan): blank board, centred "Plan this day". Same in Circle view. No Add task / Reset day / FAB.
2. Press it: tasks from the default routine appear; reload keeps them.
3. Go to today+8: blank board with the limit message, no button.
4. `curl -X POST .../daily-routine/{userId}?date=<today+8>` with token → 400; no row created.
5. Set `APP_AHEAD_PLANNING_DAYS=3`, restart: today+4 shows the limit message; a day planned earlier at today+5 still shows and is editable.
