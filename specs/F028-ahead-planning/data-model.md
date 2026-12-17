# Data Model: Ahead Planning

No schema change.

- **DailyRoutine** (existing, unique per user+date): may now be created for today+1..today+N.
- **`app.ahead-planning.days`** (config, int, default 7): N. Rule: a new day is refused when `date > userToday + N`. Existing days are never affected.
