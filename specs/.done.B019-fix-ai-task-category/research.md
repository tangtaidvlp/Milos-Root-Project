# Research: B019

**R1: Where does Buddy learn tool capabilities?**
- Decision: Fix `@Tool` descriptions.
- Rationale: The update descriptions list "name, time, duration or color"; the model follows that list. The `category` param hint alone is weaker.
- Alternative: System-prompt text only (rejected: `DATA_INTRO` already says it; didn't work).

**R2: How to show a task's category?**
- Decision: Category *name* in task lines, resolved from one `list(userId)` call.
- Rationale: Tools take names, not ids; one bounded query, no N+1.
- Alternative: `categoryId` (rejected: model would need to map ids to names).
