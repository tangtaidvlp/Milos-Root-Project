# Quickstart: validate Undo and redo (F018)

## Run

```bash
cd ms-personal-routine-manager && SPRING_PROFILES_ACTIVE=fast ./gradlew bootRun     # mock AI: add SPRING_AI_ACTIVE=false
cd ui-personal-routine-manager && pnpm dev                                         # http://localhost:5173
```

## Automated checks

```bash
cd ms-personal-routine-manager && ./gradlew test --tests '*TaskChangesComponentTest' --tests '*TaskChangeRulesTest' && ./gradlew test
cd ui-personal-routine-manager && pnpm lint && pnpm test && pnpm build
cd ui-personal-routine-manager && pnpm test:e2e e2e/undo.spec.ts                   # backend + pnpm dev running
```

## Manual scenarios (expected results)

1. **Own edits (US1)**: On Today, move a task, then press Cmd+Z. It goes back, and "Undone: Move "…"" shows at the bottom. Press Cmd+Shift+Z (or Cmd+Y): it moves again. Reload: Undo is disabled (history gone) and the board shows the last saved state.
2. **Delete + restore**: delete a done task, then tap Undo. It comes back with the same name, time, duration, colour, Overlay and done check.
3. **10-step cap**: make 12 changes and undo repeatedly. After 10 undos the button is disabled.
4. **Redo cleared**: undo once, then make a new change. Redo is disabled.
5. **Text fields**: type in Buddy's input and press Cmd+Z. Only the text changes. With the task dialog open, Cmd+Z doesn't touch the board.
6. **Buddy (US2, real AI)**: ask "add a 30 min walk at 18:00 and move my gym to 7". One undo reverts both; one redo re-applies both. A reply that changes nothing adds no step.
7. **Bulk (US3)**: Clean up a day with done tasks, then undo: all are back, done states included. Reset day, then undo: the old plan is back. On Default routine, run Copy Weekday to Weekend, switch to the Weekend tab and undo: the old Weekend tasks are back.
8. **Per routine**: change day A, switch to day B (Undo disabled if B has no changes), go back to A: A's undo works. Weekday and Weekend have separate histories.
9. **Reflection**: turn Reflection on. The Undo/Redo buttons are gone and Cmd+Z does nothing to the plan.
10. **Failure**: stop the backend and tap Undo. "Couldn't undo. Try again." shows and the step stays. Start the backend again and Undo works.
11. **Views and widths**: the Circle view shows the buttons, and dragging an arc then undoing works. At 320px the toolbar has no horizontal scroll and both buttons can be tapped.
12. **Onboarding**: on the setup screen add a task, then Undo: it's gone.
13. **Sign-out**: make a change, sign out, sign in again. Undo is disabled.
