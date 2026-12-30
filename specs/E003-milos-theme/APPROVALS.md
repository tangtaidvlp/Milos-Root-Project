# E003 – Waiting for your approval

Nothing here blocks the work: each has a default already in place.

| # | Question | Default used | Status |
|---|---|---|---|
| A1 | Hearts from Buddy in the chat need a reaction field from the backend. Build it? | Left out | Open |
| A2 | Analytics: "Move to 08:00", "Save as a lesson" and "a week after a change" need new backend data and rules. Build it as its own feature? | Left out; the page uses today's figures | Open |
| A3 | Task colour or category colour (rules §15)? Tasks take turns, the usage bar goes by category | Kept as is | Open |
| A4 | Dark theme values are mine (only task colours were given). Please look at them once | Derived from the light roles | Open |
| A5 | Root `main` (`cece090`) pins the backend to `chore/ai-trace-logging` (`d54f297`), which doesn't have F028, F029 and F030: the To-do and Lessons pages fail with it. Merge backend `main` into that branch, or pin back to `cb04192`? | Not touched. E003 is tested against backend `main` (`cb04192`) | **Done 2026-12-31**: backend `main` merged into `chore/ai-trace-logging` (`558cfd8`), pin updated |
| A6 | Some canvas colours are stronger than the rules file: to-do blocks (`#DBE8FF`, `#FFD0DB`) and category buttons (`#BEEFDA`…). Use the canvas ones? | The rules file, because it is newer by minutes and says it wins | Open |
| A7 | Should Buddy read the user's lessons? The Lessons board says so | Not claimed on the page; no backend change | Open |
| A8 | "Forgot Password?" and the Google, Facebook and Apple buttons on sign-in do nothing (they never did). Build them, or hide them until they work? | Left as they are | **Done 2026-12-31**: hidden until they work |
| A9 | Please try on a real iPhone: the task form and Buddy with the keyboard open, pinch zoom, and hold-to-drag. I could only test in desktop Chromium with touch emulation | Built to the rules; not proven on a device | Open |
| A10 | "Starts" and "Ends" in the task form are grey, not the mid grey of rules §12: mid grey is 3.6:1 and fails the accessibility check. Keep? | Grey | Open |
