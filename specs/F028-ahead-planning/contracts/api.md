# API Contract: Ahead Planning

## GET /api/v1/app-config (changed)
200 `{ "reflectionEnabled": false, "aheadPlanDays": 7 }`

## POST /api/routine-manager/daily-routine/{userId}?date=yyyy-MM-dd (existing, new rule)
- Day exists → 200 existing `DailyRoutineView` (no limit check).
- Missing, `date <= userToday + aheadPlanDays` → 200 new day copied from the template.
- Missing, `date > userToday + aheadPlanDays` → 400 `ApiError`, message `Days more than 7 days ahead can't be planned`. Nothing saved.

## POST /api/routine-manager/daily-routine/{userId}/{date}/reset (existing, new rule)
- Missing day beyond the limit → same 400. Existing day → unchanged behaviour.

## GET /api/routine-manager/daily-routine/{userId}?date= (unchanged)
- Missing future day → 200 `{ id: null, date, tasks: [] }` (FE "unplanned").
