# E003 – Handover

Read this first to continue. Updated with every merge and before long steps.

## Now

- **Feature**: F031 theme-foundation, worktree `/Users/tommtang2106/Projects.worktrees/F031-theme-foundation`, branch `feat/F031-theme-foundation` (root and FE)
- **Step**: code

## Progress

| Feature | Spec | Code | Test | Review | Merged |
|---|---|---|---|---|---|
| F031 theme-foundation | ✓ | – | – | – | – |
| F032 app-shell | – | – | – | – | – |
| F033 today-header-tools | – | – | – | – | – |
| F034 timeline-tasks | – | – | – | – | – |
| F035 task-form | – | – | – | – | – |
| F036 buddy-chat | – | – | – | – | – |
| F037 todo | – | – | – | – | – |
| F038 setting-lessons | – | – | – | – | – |
| F039 circle | – | – | – | – | – |
| F040 analytics | – | – | – | – | – |
| F041 remaining-pages | – | – | – | – | – |

## How each feature runs

1. New worktree from `main`: `git worktree add ../Projects.worktrees/<F0NN-name> -b feat/<F0NN-name> main`, init the FE submodule, same branch name there, `pnpm install`.
2. `specs/F0NN-name/`: spec → plan → tasks → `/speckit-analyze`.
3. Sonnet codes in small commits; Opus reviews the diff; loop until clean.
4. FE PR, merge with `[skip ci]`; then root PR (spec + submodule bump), merge.
5. Update this file.

## Good to know

- Design files, saved locally and not in git: `/Users/tommtang2106/Projects.worktrees/_milos-design/*.dc.html` (inline styles are the exact values). If missing, read them again from the canvas link in the epic.
- Ports 8080 and 5173 are the owner's running servers: don't stop them. Use 8081 (backend, `fast` profile) and 5174 (frontend).
- The backend checkout is on `chore/ai-trace-logging`; E003 doesn't touch the backend.
