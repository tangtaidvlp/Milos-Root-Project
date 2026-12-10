# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Workspace overview

This is the monorepo workspace for **Personal Routine Manager** — an agentic scheduling app that combines a traditional CRUD calendar UI with an AI chat assistant ("Buddy"). It has a decoupled three-tier architecture deployed on AWS.

### Projects

| Directory | What | Stack | Deploy target |
|-----------|------|-------|---------------|
| `ms-personal-routine-manager/` | Backend REST API | Spring Boot 4.1, Java 25, Gradle, PostgreSQL | AWS ECR → EC2 |
| `ui-personal-routine-manager/` | Frontend SPA | React 19, TypeScript, Vite 8, React Router 7 | GitHub Pages (`milos.github.io`) |
| `milos.github.io/` | Local copy of the GitHub Pages output repo (receives `dist/` from the frontend deploy workflow) | Generated HTML/JS/CSS | — |
| `AI-project-docs/` | Requirements (`software-requirement/`) and AWS architecture notes (`AWS-Architect.MD`) | Markdown | — |
| `specs/` | Feature and bugfix specs | Markdown | — |
| `nginx.conf` | Nginx config for EC2 deployment | — | AWS EC2 |

Do not hand-edit `milos.github.io/`; it is overwritten by the frontend deploy. Make changes in `ui-personal-routine-manager/` instead.

Each subproject has its own `CLAUDE.md` with detailed architecture docs, commands, and conventions. Read the relevant one when working inside that directory.

### How the pieces fit together

- Dev: backend on `localhost:8080`; the frontend (`localhost:5173`) calls it directly via `VITE_API_BASE_URL` in `.env.development`, and the backend's CORS config allows that origin.
- Production (EC2): Nginx (`nginx.conf`) serves the frontend static files and reverse-proxies `/api/*` to the backend on the same instance.
- Auth, profiles, and CI/CD details live in each subproject's `CLAUDE.md`.

### Working across both projects

1. Start the backend: `cd ms-personal-routine-manager && docker compose up -d database && ./gradlew bootRun` (or `SPRING_PROFILES_ACTIVE=fast ./gradlew bootRun` to skip the DB).
2. Start the frontend: `cd ui-personal-routine-manager && pnpm dev`.
3. API contract: the frontend's `src/lib/api.ts` is the fetch wrapper; backend controllers are under `com.tom.payment.routinemanager.api`. Keep request/response shapes aligned between the two.

### Requirements docs and feature workflow

- `AI-project-docs/software-requirement/` holds feature specs written as AI collaboration notes. These are living documents the AI may update during discussion. The folder is currently empty.
- Feature and bugfix specs live in `specs/<ID>-<slug>/`.
- Bug fix steps: reproduce → root cause → failing regression test → fix → verify.


### Parallel work (worktrees)
- One work item = one git worktree = one branch = one Claude session, under `../Projects.worktrees/<ID>-<slug>/`.
- The user decides which items run in parallel. Never switch branches to jump to another work item; work only inside the current worktree, and never read or edit files in another worktree.

### Closed specs
- A folder `specs/.done.<dir>/` is a closed (finished) feature or bugfix. Ignore it: do not list, search or read it unless the user names it or a CLAUDE.md pointer sends you there for a specific detail.

### Bug fix workflow
Bugs are defined in AI-project-docs/bugs folder
Whenever solve a bug, rename it from bugxxx -> .done.bugxxx
During working, ignore bugs with done. postfix
### Engineering standards
- Engineering rules live in each subproject's `CLAUDE.md` (based on OWASP ASVS, the OWASP Top 10 for LLM Applications and WCAG 2.2 AA). Errors use the project's one `ApiError` body, not RFC 9457.
