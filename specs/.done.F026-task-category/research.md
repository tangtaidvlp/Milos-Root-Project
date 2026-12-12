# Research: Task category

## R1 Link by id, not by copied name
- Decision: `category_id uuid` on `routine_task_template` and `daily_task`, FK to `task_category` `on delete set null`. JPA field is plain `UUID categoryId`.
- Rationale: A rename shows everywhere with no task writes; the DB applies the delete rule. A plain id matches `routineItemId` and avoids lazy loading in Buddy tools (bug-0005).
- Alternatives: copy the name onto tasks (a rename rewrites every task, or past tasks keep the old name); `@ManyToOne` (lazy-loading risk, no gain).

## R2 Update semantics on the REST task-changes API
- Decision: `categoryId` always replaces; null = uncategorised. Buddy tools: null keeps the stored category.
- Rationale: The FE always sends full tasks and undo must restore null. Buddy updates are partial.
- Alternatives: null keeps plus a clear flag (extra field for no gain).

## R3 Defaults
- Decision: constant list in `TaskCategoryService`, inserted at sign-up; V3 inserts the same 5 for existing users (user decision 2026-12-12).
- Rationale: Fixed text; no config needed (YAGNI). Dev-phase rule.
- Alternatives: `application.yml` list (config nobody changes); lazily seed on first list (re-adds after "delete all", against the spec).

## R4 Analytics computation
- Decision: extend `DayTaskRow` with `durationMinutes` and `categoryId`; sum in `AnalyticsRules`; names from one categories query.
- Rationale: Reuses the existing indexed day-task query and the done rule; pure and unit-testable.
- Alternatives: SQL `group by` per category (a second query that repeats the done rule in SQL).

## R5 How Buddy knows the categories
- Decision: context section with each category's name + includes; tools take a category name.
- Rationale: Categories are per user, so they can't go in the static tool descriptions. Names are unique per user.
- Alternatives: pass ids (the model would have to copy UUIDs).

## R6 Limits and errors
- Decision: name 1–40 (trimmed), includes/purpose ≤300, ≤30 categories per user. Duplicate name → 409; other invalid input → 400 (`ApiError`).
- Rationale: Bounded list (constitution V); the context section stays small.

## R7 Rename
- Decision: user-visible text and route only (`/personal-setting`); code folder `personal-target` kept.
- Rationale: Spec asks for the visible name; renaming the folder is churn.
