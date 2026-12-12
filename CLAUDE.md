# CLAUDE.md

## Project structure

Workspace for **Personal Routine Manager**: a CRUD calendar UI plus an AI chat assistant ("Buddy").
Backend & Frontend has its own Git SVC
Note: My word meaning "be"=Backend, "fe"=Frontend, "root"=This folder

| Path | What | Stack | Deploy |
|---|---|---|---|
| `ms-personal-routine-manager/` (submodule) | Backend REST API | Spring Boot 4.1, Java 25, Gradle, PostgreSQL | AWS ECR → EC2 |
| `ui-personal-routine-manager/` (submodule) | Frontend SPA | React 19, TypeScript, Vite 8, React Router 7 | GitHub Pages |
| `AI-project-docs/` | Roadmap, AWS architecture notes, bugs (`bugs/`) | Markdown | — |
| `specs/` | Feature/bugfix specs, `specs/<ID>-<slug>/` | Markdown | — |

- Each subproject has its own `CLAUDE.md`; read it before working there.
- Closed items: `specs/.done.<dir>/` and `.done.` bugs. Ignore unless named.
- Dev: BE on `localhost:8080`, FE on `localhost:5173` via `VITE_API_BASE_URL`. FE `src/lib/api.ts` ↔ BE `com.tom.payment.routinemanager.api`: keep shapes aligned.

## Model orchestration

| Work | Model | Rule |
|---|---|---|
| Trivial (≤2 known files) | Opus (lead) | Do it directly, no subagents |
| Discovery (files/callers unknown) | 2–3 parallel Haiku, read-only | Facts only (`file:line`, signatures); no judgment or summaries |
| Verify, plan, spec | Opus | Read the files Haiku found before planning or editing; never delegated |
| Implement, bug fix, test/lint loops | Sonnet subagent | Prompt gives file paths, acceptance criteria, verification command |
| Review | Opus | Review `git diff` vs spec/plan/constitution; send findings to the same Sonnet agent; loop until no critical/high/medium findings |

- Subagent tasks: one module or file group, done in under 2–3 minutes, prompt self-contained.
- Nothing is done until a test, typecheck or build passes.
- Low-impact findings: note them in the project, don't fix.
- A change to behaviour that a `CLAUDE.md` or `.claude/rules/*.md` describes updates that file in the same commit. Reviews check it.
