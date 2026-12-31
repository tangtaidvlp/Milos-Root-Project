# E003 – Handover

Read this first to continue. Updated with every merge and before long steps.

## Now

All 12 features are built, tested, reviewed and merged (2026-12-31). Nothing was deployed. Next: the owner answers [APPROVALS.md](APPROVALS.md); each "yes" becomes a new small feature. A5 and A8 are done. **Email verification** (F043, `specs/.done.F043-email-verification/`) and the double sign-in fix are merged too.

## Progress

| Feature | Spec | Code | Test | Review | Merged |
|---|---|---|---|---|---|
| F031 theme-foundation | ✓ | ✓ | ✓ | ✓ | ✓ |
| F032 app-shell | ✓ | ✓ | ✓ | ✓ | ✓ |
| F033 today-header-tools | ✓ | ✓ | ✓ | ✓ | ✓ |
| F034 timeline-tasks | ✓ | ✓ | ✓ | ✓ | ✓ |
| F035 task-form | ✓ | ✓ | ✓ | ✓ | ✓ |
| F036 buddy-chat | ✓ | ✓ | ✓ | ✓ | ✓ |
| F037 todo | ✓ | ✓ | ✓ | ✓ | ✓ |
| F038 setting-lessons | ✓ | ✓ | ✓ | ✓ | ✓ |
| F039 circle | ✓ | ✓ | ✓ | ✓ | ✓ |
| F040 analytics | ✓ | ✓ | ✓ | ✓ | ✓ |
| F041 sign-in-onboarding | ✓ | ✓ | ✓ | ✓ | ✓ |
| F042 remaining-pages | ✓ | ✓ | ✓ | ✓ | ✓ |

## How each feature runs

1. New worktree from `main`: `git worktree add ../Projects.worktrees/<F0NN-name> -b feat/<F0NN-name> main`, init the FE submodule, same branch name there, `pnpm install`.
2. `specs/F0NN-name/` (closed ones: `specs/.done.F0NN-name/`): spec → plan → tasks → `/speckit-analyze` (run on F031 only; skipped for F032 to F042).
3. Sonnet codes in small commits; Opus reviews the diff; loop until clean.
4. FE PR, merge with `[skip ci]`; then root PR (spec + submodule bump), merge.
5. Update this file.

## Good to know

- Design files, saved locally and not in git: `~/Projects.worktrees/_milos-design/*.dc.html` (inline styles are the exact values). If missing, read them again from the canvas link in the epic. `boards/*.png` are pictures of each.
- Ports 8080 and 5173 are the owner's running servers: don't stop them. Use 8081 (backend, `fast` profile) and 5174 (frontend).
- The backend checkout is on `chore/ai-trace-logging`, which has backend `main` merged in since `558cfd8` (APPROVALS A5). E003 doesn't touch the backend; test against `~/Projects.worktrees/_e2e-backend` (update it to the pinned backend first; since F043 it also needs Mailpit: `docker compose up -d mailpit`):
  `APP_CORS_ALLOWED_ORIGINS=http://localhost:5174,http://localhost:5175 SPRING_PROFILES_ACTIVE=fast SPRING_AI_ACTIVE=false SERVER_PORT=8081 java -jar build/libs/routinemanager-1.0.0-beta.jar`
- Scripts, next to the design files: `check.sh <F0NN-name> [filter]` builds, serves on 5174, runs all e2e and takes a screenshot of every page; `land.sh <F0NN-name> "<title>"` gates and merges both PRs; `render.mjs` draws the boards into `boards/*.png`.
- Safari: `pnpm exec playwright install webkit` is done. The refresh cookie is `Secure`, so WebKit needs https or a proxy that drops the flag; the focus tests and the pinch test are Chromium only.
