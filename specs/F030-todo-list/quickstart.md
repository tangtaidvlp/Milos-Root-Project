# Quickstart: To-do List

```bash
cd ms-personal-routine-manager && SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false ./gradlew bootRun
cd ui-personal-routine-manager && pnpm dev
```

1. To-do page: add three by title only, tick one, edit one, delete one, reload.
2. Today: open the panel, drag a to-do to a free time. The block has the to-do mark; the panel shows its time.
3. Tick the block → the to-do is under Done. Untick → open again.
4. Undo the drop → unscheduled. Redo → scheduled.
5. Delete the block → the to-do stays, unscheduled.
6. "Schedule" by keyboard only, in Circle view and at 320 px width.
7. With a Gemini key: ask Buddy to add, list, schedule, tick and delete to-dos. Deleting shows a confirm card.

Automated: `./gradlew test`, `./gradlew test -PtestDb=postgres`, `pnpm lint && pnpm test && pnpm build`, `pnpm test:e2e`.
