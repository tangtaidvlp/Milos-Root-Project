# Quickstart: Self Lessons

1. BE: `cd ms-personal-routine-manager && ./gradlew test` (LessonRulesTest, LessonComponentTest green).
2. FE: `cd ui-personal-routine-manager && pnpm lint && pnpm test && pnpm build`.
3. E2E: BE `SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false ./gradlew bootRun`, `pnpm dev`, `pnpm test:e2e e2e/lessons.spec.ts`.
4. Manual: sidebar → Lessons; add/edit/delete; reload keeps data; with `APP_LESSONS_MAX_PER_USER=2` the 3rd add is refused and "Add lesson" is disabled.
