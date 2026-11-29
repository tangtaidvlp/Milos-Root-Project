# Quickstart: check F019 by hand

Run the backend and `pnpm dev`, sign in, open Today, pick **Circle** in the header.

1. **Push mode button**: the Circle toolbar has Push mode; turning it on shows "Push mode is on…". Switch to Timeline and back: still on.
2. **Push**: tasks 09:00 (1h) and 10:00. Push mode on, drag 09:00 to 09:30 → 10:00 moves to 10:30 live, both saved.
3. **No room**: tasks 22:00 and 23:00 (30 min each). Push mode on, drag 22:00 two hours later → 23:00–23:30 and 23:30–24:00; "No space left to push…" in the middle of the screen.
4. **Same result**: repeat 2 on the Timeline → identical times.
5. **Swap (Push mode off)**: two Overlay-off tasks next to each other; drag the first past half of the second → they swap.
6. **3-task limit**: three Overlay-on tasks at 12:00; drag a 4th onto 12:00 → refused, "A time slot can hold at most 3 tasks."
7. **Midnight**: drag a 00:30 task backwards past midnight → it stops at 00:00 (no jump to the end of the day).
8. **Click**: a short click on an arc opens the task dialog.
9. **Undo**: after scenario 2, Cmd+Z → both tasks go back in one step.
10. **Default routine page**: Circle view, scenarios 2 and 5 work the same.
11. **Compare (≥ 1280px, Reflection on)**: Push mode in the shared toolbar acts on the plan Circle.

Automated: `pnpm test` (dragSession, dragPreview, overlapCap), `pnpm test:e2e e2e/radial-view.spec.ts`.
