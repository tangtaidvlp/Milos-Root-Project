# E002 token usage notes

How tokens were spent running the full Spec Kit cycle for F020–F023 with subagents (2026-11-30), and what to change next time. The 5-hour usage limit was hit twice.

## Where tokens went

Numbers are each agent's context size when it finished (good for comparing steps, not exact cost). The orchestrating session's usage is not reported.

| Step | Model | Runs | Tokens per run | Main driver |
|---|---|---|---|---|
| Backend implementation | Sonnet | 4 | ~210k–290k (avg ~250k) | 40–80 tool calls; full Gradle + Testcontainers build output |
| Planning (plan, tasks, analyze) | Opus | 4 | ~200k–265k (avg ~230k) | Re-reading skill files, constitution, 3 `CLAUDE.md`s each time |
| Review | Opus | 4 + re-reviews | ~130k–195k (avg ~160k) | Full build (often twice) + full Playwright suite |
| Frontend implementation | Sonnet | 4 | ~80k–235k (avg ~130k) | F022 panel was the large one |
| Orchestrator session | Opus | 1 | not reported | Long-lived: carried the whole day's review, artifacts and agent reports |

Opus counts more against the limit than Sonnet, so planning + review on Opus is the main limit cost.

## Do next time (biggest saving first)

1. **Quiet test commands** in each subproject `CLAUDE.md`: Gradle prints only failures (e.g. `./gradlew build -q … 2>&1 | tail -60`); frontend unit tests and Playwright use short reporters. Targeted tests while coding, full suite once at the end; only the reviewer runs it twice.
2. **One short agent brief (~100 lines)**: constitution must-follow rules, test commands, local Docker/Colima env vars, known gotchas (H2 reserved words like `day`, open-in-view off in prod, `ToolContext` first parameter). Agents read it instead of the full documents.
3. **Fresh orchestrator per epic phase**, started from a short handoff note (worktrees, branches, PR numbers), instead of one session for the whole day.
4. **Opus for planning and backend review; Sonnet for frontend review.** Opus reviews caught the real bugs (prod lazy loading, unbounded tool loop, order-dependent test), so keep it where the risk is.
5. **Resume the same agent for its review fixes** (SendMessage), not a new one — it already has the code in context.
