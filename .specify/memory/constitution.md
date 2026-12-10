<!--
Sync Impact Report
- Version change: 2.0.0 (removed 2026-12-10, bd9c250) → 3.0.0
  MAJOR: full rewrite into a short constitution; old principles removed or merged.
- Principles:
  I.   (new) Clean Code
  II.  Contract-First API + Feature-Sliced Frontend → Clean Architecture
  III. Simplicity → Simplicity (YAGNI, Not Over-Engineered)
  IV.  Secure by Default + Constrained AI Agency → Security Notice
  V.   (new) Performance Notice
- Added sections: Project Constraints; Docs & Communication
- Removed: Component-First Testing, Data Changes (expand/contract), Accessible Frontend,
  Supply-Chain, Observability, Technology & Deployment Constraints. Still-true rules kept
  in Project Constraints; detail lives in subproject CLAUDE.md files.
- Templates: none modified (read this file at runtime)
- Deferred TODOs: none
-->

# Personal Routine Manager Constitution

## Core Principles

### I. Clean Code

- Code MUST read without explanation: clear names, small functions, one job per unit.
- Comments only explain *why*, never *what*.
- No dead code, commented-out code or duplicate logic; replaced code is deleted in the same
  change.
- Edits are surgical: fix the root cause once, in the shared place; untouched code is not
  refactored unless asked.

### II. Clean Architecture

- Backend layers: controller → service → repository. Business rules live in services;
  controllers only map HTTP; repositories only query.
- API bodies are DTOs; JPA entities MUST NOT cross the API boundary.
- Frontend code is grouped by feature (`src/features/<name>/`); all HTTP goes through
  `src/lib/api.ts`.
- Follow the structure and conventions already in the codebase; new layers need a reason.

### III. Simplicity (YAGNI, Not Over-Engineered)

- Build the smallest design that satisfies the spec. No speculative abstraction, option,
  config or "for later" code.
- Prefer, in order: existing code → platform/standard library → installed dependency → new
  code. A new dependency, layer or infrastructure piece MUST be justified in the plan's
  Complexity Tracking table.
- No tests for impossible states; no handling for cases the spec excludes.

### IV. Security Notice

Every spec, plan and review touching auth, input, user data, secrets or Buddy MUST state its
security impact in one or two lines. Non-negotiable rules:

- Secrets never in code, logs, error bodies or the client bundle (`VITE_*` is public).
- All input validated server-side; AI tool arguments are validated like user input.
- Deny by default: every user-scoped lookup is scoped by the authenticated owner; user id is
  never taken from request body or model output.
- Error bodies never leak stack traces, SQL or class names.
- Model output is untrusted and rendered as plain text or sanitised markdown.

### V. Performance Notice

Every spec, plan and review touching queries, lists, AI calls or page load MUST state its
performance impact in one or two lines. Rules:

- No N+1 queries; lists are bounded or paginated; new query patterns get an index if needed.
- External and AI calls have timeouts; failures degrade gracefully.
- Heavy frontend routes are code-split.
- Measure before optimising; no speculative tuning.

## Project Constraints

- One error body, `ApiError` (`status`, `error`, `message`, `timestamp`), for every error.
- FE `src/lib/api.ts` and BE API shapes change together, in the same feature.
- Flyway owns the schema: each change is a new `V<n>` migration. Dev phase: no backfill or
  compatibility code for existing rows.
- A bug fix starts with a failing test at the level where the bug lives.
- Tests are deterministic and offline; no test calls a live LLM.
- Nothing is done until its build, typecheck or tests pass.

## Docs & Communication

- Specs, plans, reviews and answers are short and precise: state the issue and the decision,
  nothing else. No restating, no background essays.
- Fix only critical, high and medium findings; note low-impact ones in the project, don't fix
  them.
- Unclear requirement → ask, don't guess.

## Governance

- This constitution overrides other practice docs; subproject `CLAUDE.md` files hold detail
  and MUST NOT contradict it.
- Amend via `/speckit-constitution` with a Sync Impact Report.
- Versioning: MAJOR removes or redefines a principle; MINOR adds one or expands guidance;
  PATCH is wording.
- `/speckit-plan` (Constitution Check) and `/speckit-analyze` verify compliance; deviations
  are justified in the plan's Complexity Tracking table.

**Version**: 3.0.0 | **Ratified**: 2026-11-22 | **Last Amended**: 2026-12-11
