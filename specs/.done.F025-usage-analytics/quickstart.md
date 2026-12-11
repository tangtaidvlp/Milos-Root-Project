# Quickstart: validate F025

## Automated

```bash
cd ms-personal-routine-manager && ./gradlew test
cd ui-personal-routine-manager && npm test && npm run lint && npm run build
```

Must cover:
- `AnalyticsRules`: seeded 30 days → every figure (SC-001); weekday hidden rule; empty range; no-plan excluded.
- `TaskDoneRules` + `DayOutcomeRules`: untouched = done, `false` = dropped.
- `HabitSummaryRules`: open-time bucket, `lowUse`.
- `NoticedPatternRules`: 3 undos in 7 days → `BUDDY_UNDONE`.
- `BuddyContextPrompt.fit`: cut order notes → days → habits → noticed.
- Events endpoint (component): each kind stored once; second `APP_OPENED` within 30 min skipped; unknown kind 400; other user 403.
- FE: `shownDone` and toggle values; Analytics page renders figures, empty state, low-use note; noticed section only on Analytics; undo of a Buddy step posts `BUDDY_UNDONE`.

## Manual (BE :8080, FE :5173)

1. Leave a passed task untouched → it shows ticked. Untick it → next day's Analytics counts it dropped.
2. Open Analytics → figures match the day bars; switch 7 ↔ 30.
3. Reload the app twice within 30 min → one `APP_OPENED` row in `app_event`.
4. Undo 3 Buddy changes, the next day run `POST /api/support/cron/noticed-check` → noticed item "I'll ask before changing your plan."
5. Ask Buddy "when do I usually use the app?" → answer matches the seeded open times (SC-005).
