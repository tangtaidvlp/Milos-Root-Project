# Milos design rules

Source: the "Milos theme sketches" canvas. Web 1, Web 5 and Phone 1, 2, 3, 7 and 8 are the reference. Where another screen differs, follow these rules.
Values are for the light theme unless marked dark.

## 1. Principles

1. **Friendly.** Opening the app should feel good.
2. **Not distracting.** The current task is the strongest thing on the screen. Everything else is quieter.
3. **Light and simple.** Light background, white panels, no decoration without a job.
4. **Organised.** Related buttons sit in one group. No scattered buttons.
5. **Leave empty space empty.** Don't stretch or move things to fill a gap.
6. **Quiet by default.** Light text, few styles, no outlines without a reason. Only what the user entered or picked is bold.

## 2. Colour

### Roles

| Role | Colour | Rule |
|---|---|---|
| Primary | Blue `#2A5FB8` | What you can press, what is selected |
| Secondary | Orange `#D2420C` | The current time, Buddy, switches (in a pale or lighter shade, F046) and the links under the sign-in forms. Small spots only |
| Background | `#EBF2FC` | A faded version of the primary, never grey or cream |

### App colours

| Name | Value | Used for |
|---|---|---|
| Blue | `#2A5FB8` | Selected buttons, the user's messages |
| Dark blue | `#1B4186` | Text on pale blue, the current page's name and icon |
| Pale blue | `#DFEAFB` | The current page in the sidebar and tab bar (F046); soft fills, such as Save while it can't be used |
| Light blue | `#E6F0FF` | To-dos without a priority |
| Orange | `#D2420C` | Time indicator |
| Hot orange | `#F94E10` | Heart |
| Bright orange | `#FF8B48` | Logo |
| Pale orange | `#FFE4D3` | Buddy's messages, the picked part of a switch (F046) |
| Page | `#EBF2FC` | Page background |
| Panel | `#FFFFFF` | Sidebar, middle panel, Buddy panel, cards |
| Quiet fill | `#F1F5FB` | Free time in the usage bar |
| Border | `#D8E1EE` | Around controls and input fields |
| Line | `#E7EDF6` | Hour lines, dividers |
| Ink | `#1C2740` | Main text |
| Grey | `#566074` | Secondary text, icons, finished tasks |
| Mid grey | `#7C8798` | Disabled icons, hints in empty fields, labels inside a field (Starts, Ends) |
| Red | `#A32A1C` | "Reset day" only |
| Green | `#2FA66A` | "Buddy is active" dot only |

### Task palette

Tasks take these colours in order (round robin). After slate, start again at green.

| # | id | Light accent | Light bg | Dark accent | Dark bg |
|---|---|---|---|---|---|
| 1 | green | `#0D9465` | `#E7F6F0` | `#36D399` | `#183635` |
| 2 | teal | `#0D8A9C` | `#E6F5F7` | `#38C6D9` | `#193440` |
| 3 | blue | `#1D6FE2` | `#E9F1FD` | `#60A5FA` | `#1F3046` |
| 4 | purple | `#7652D8` | `#F1EEFC` | `#A48BF5` | `#292C45` |
| 5 | pink | `#D6456B` | `#FCECEF` | `#F47294` | `#362936` |
| 6 | orange | `#D46622` | `#FDF0E7` | `#F5954E` | `#362E2C` |
| 7 | slate | `#5D6B82` | `#EFF2F6` | `#94A3B8` | `#27303C` |

- A task is filled with 15% of its `accent` (22% in dark theme), has a 3.75px bar of the accent on the left, and has black text (the normal light text in dark theme) (F046).

### Categories

The usage bar uses accents from the task palette. Never add a colour from outside it, apart from the deeper picked shades below.

| Category | Usage bar | Button: border and text, or fill when picked |
|---|---|---|
| Health & Fitness | `#0D9465` | `#0C855B` |
| Meals & Nutrition | `#D46622` | `#B8591E` |
| Work & Study | `#1D6FE2` | `#1D6FE2` |
| Rest & Leisure | `#7652D8` | `#7652D8` |
| Life Caring | `#5D6B82` | `#5D6B82` |
| No category | `#AAB3BF` | `#566074` |

- Every category keeps its own colour everywhere, also in forms. Never turn them all the same colour.
- Picked buttons use a deeper shade so white text is easy to read. Buttons that aren't picked are white, with a 1px border and text in that same shade (F046). In dark theme they are the panel colour, with a light shade.
- On Personal setting every category button uses the picked shade with bold white text (F046).

### Colour rules

- White text on solid blue, on the time indicator and in the usage bar.
- Colour must explain itself. If people have to ask "why is this green?", make it neutral.
- Don't use a colour for a second meaning. Red never decorates, and orange marks what is picked only in switches (F046).
- Aim for a text contrast of at least 4.5:1. Known exception: white hours on the green (3.2:1) and orange (3.0:1) parts of the usage bar.

## 3. Type

- **Font:** `-apple-system, BlinkMacSystemFont, Inter, system-ui, sans-serif`
- **Weights:** 700 for titles, 600 for task names and selected items, 500 for normal text, 400 for small labels.
- **Panels and forms are lighter:** 400 for everything, 600 only for what the user entered, what is picked, and the main button. See section 12.
- **Numbers:** use `font-variant-numeric: tabular-nums` for times and hours.

| Text | Size | Weight |
|---|---|---|
| Date title | 24px on web, 20px on phone | 700 |
| Page title, such as More (phone) | 26px | 700 |
| App name, Buddy, To-do panel title | 17px | 700 |
| Menu rows, message field (phone) | 16px | 500 |
| Normal text, task names | 15px | 500, task names 600 |
| Buttons, switches | 14px | 500 to 600 |
| Task time | 13px | 500 |
| Tab names (phone) | 12px, 11px on the narrowest phones | 500, current tab 600 |
| Category names | 12px | 400 |
| Hours in the usage bar | 10px | 600 |

## 4. Shape and spacing

| Item | Value |
|---|---|
| Main panels, web | radius 24px |
| Main panels, phone | no radius, edge to edge |
| Floating cards on phone ("…" menu, Buddy) | radius 30px, 16px from the edges |
| To-do panel | radius 12px |
| Tasks | radius 14px |
| Buttons and switches | radius 11px |
| Pages and account in the sidebar | radius 10px (F046) |
| Form fields, quick picks and form buttons | radius 12px |
| Category buttons | fully rounded in forms, radius 12px on Personal setting (F046) |
| Dialogs on web | radius 24px, 24px padding, 460px wide |
| Gap between panels | 12px on web, none on phone |
| Side padding | 28px in the middle panel on web, 16px on phone |
| Space above the timeline and To-do panel | 20px |

- On web, everything has rounded corners, including the sidebar. On phone, pages fill the screen and only what sits on them is rounded.
- Buttons are flat. No shadows, except on open menus and the small heart badge.
- Keep spacing even by eye. Measure to what people see (the text), not only to the box. A large tap area, such as around an X, must not push things apart.
- Things that belong together sit 8px apart. Separate groups sit 24px apart. Use only these two gaps inside a panel.
- Everything in a panel shares the same left and right edge.

## 5. Buttons and switches

- **Off:** white, thin `#D8E1EE` border, grey text.
- **On:** a single button turns solid blue with white text, filled to the edge.
- **Switches (pick one of several):** one style everywhere. A white box with a thin `#D8E1EE` border. The picked part is pale orange `#FFE4D3` with deep orange `#B83809` text (dark `#47301F`, `#F5954E`, F046), radius 8px, and 3px of white around it. The rest is grey text or icons, with no lines between them. It also applies to the lengths in "Add a task" and priority in to-dos.
- In the priority switch, the picked part takes the priority's colour with white text. In Timeline/Circle the icon that isn't picked is orange too (F046). The To-do button on Today is a switch of one part: white box, pale orange inside while the panel is open (F046).
- **Size:** 36px high on web, 40px on phone.
- **Write on Lessons:** black with white text in both themes (F046).
- **On/off switches:** 34×20px, lighter orange `#D46622` when on, the same one everywhere (F046).
- **Tools:** undo, redo, zoom, Push mode and "…" share one bordered box, split by thin lines. They are always visible on web. The phone has a shorter set, see section 7.
- **"…" menu:** holds rare or risky actions, such as Reset day.

## 6. Web layout

Three white panels on the page background: sidebar, middle, Buddy.

**Sidebar**
- 228px wide. Collapses to 72px, icons only.
- "Beta version" in small grey text under the app name; hidden while the sidebar is folded (F046).
- Theme switch at the bottom, always visible, icons only.

**Middle panel, top to bottom**
1. Date with previous and next arrows.
2. Usage bar with category names below it.
3. A dividing line.
4. To-do button at the left; Timeline/Circle (icons only) and the tools box side by side at the right (F046). No line under this row.
5. To-do panel (when open) beside the timeline.

**Don't add:** an Add task button, a visible scroll bar, or a Now/Next footer.

## 7. Phone layout

The app fills the whole screen, with no margin and no blue frame. On real phones, leave room for the status bar and the home bar.

**Today page, top to bottom**
1. Date with previous and next arrows. Nothing else in this row.
2. Usage bar with category names below it.
3. A dividing line.
4. Timeline. It scrolls; everything else stays in place.
5. Tools: Timeline/Circle at the left (icons only), Push mode and "…" in one box at the right. No line above this row.
6. A dividing line.
7. Tab bar.

**Tab bar**
- Today, To-do List, Buddy, Lessons, More.
- Buddy sits in the centre as a 40px face with no visible label. Keep the name "Buddy" for screen readers.
- The space above and below the tabs is equal.
- The current tab is pale blue with a dark blue icon and name, like the sidebar's current page (F046).

**Floating cards ("…" menu and Buddy)**
- 16px from the edges, radius 30px, with a dark layer over the page (about 32% black).
- Tap the dark area to close.
- The "…" menu holds Undo, Redo and Reset day. A line separates Reset day. Undo and Redo turn grey when there is nothing to undo or redo.

**Buddy card**
- Buddy has no page of its own. Tapping the face opens the chat over the current page, so the day stays in view.
- The card reaches up to 60% of the screen height, measured from the bottom. A down arrow also closes it.
- With the keyboard open, the card moves up and sits 16px above it.

**More page**
- Full-width white groups, split by 8px bands of the page colour.
- Holds the account, Daily Routine, Analytics, Personal Settings, the theme switch and Replay tour.

**Don't add:** a + button, zoom buttons (people pinch the timeline to zoom), or a visible scroll bar.

## 8. Timeline and tasks

- One hour is 144px high on web and 128px on phone at 100% zoom. Zoom goes from 50% to 150% (F046).
- Tasks cover the hour lines, but not the time indicator. The lines start a little further left, so they stay visible.
- Tasks show a name and a time. No icons.
- **Coming up:** tint, bar and black text, a white rounded square (22px, radius 6px, no border) at the right.
- **Now:** solid in its own colour, in the picked shade of section 2, with white text and the time left (F046).
- **Done:** a much paler tint (6%, 9% in dark theme) and a faded bar, with grey text and a white tick in a green rounded square.
- **Time indicator:** orange label with white text, and an orange line over the tasks.

## 9. Usage bar

- 18px high with rounded ends.
- Hours go inside the bar, never outside it.
- Category names sit below the bar in full: one line on web, two equal columns on phone.
- Free time comes last, in the quiet fill with grey text.

## 10. To-do panel

- Very pale orange panel (`#FFF5EE`, dark `#211F26`) without a border, and a white add field (F046), radius 12px and 16px padding.
- A small "Manage" button, grey text without a border, on the title's row opens the To-do list page (F046).
- Each to-do is a rounded block, 8px apart, radius 12px: light blue `#E6F0FF`, or with a flag by priority: high pink `#FFD0DB`, medium orange `#FFE9CC`, low blue `#D9EAFF` (F046; high is the strongest tint; dark theme keeps its dark tints). Names are black (the normal light text in dark theme, F046). There is no tick circle: "Mark as done" is in the "…" menu (F046). High priority comes first, finished ones last, without a background.
- The add field and the to-dos look and work as on the To-do list page: title, flag, "…" menu (F046). No "3 left" counter.
- A to-do just finished stays, grey and crossed out, with "Undo".
- "Add a to-do" field sits under the title, above the list (F046).

## 11. Buddy

- Buddy should feel like a friend in a chat app, not an AI tool.
- Buddy's face is an orange ball (`#FF9A14` to `#FF5408`) with a blue glow (`#376EC5`) from the bottom left, looking right; at night the eyes are closed (F046). The same face everywhere: chat, messages, tab bar.
- Messenger-style chat: face, name, "Active now", grouped bubbles, typing dots, heart.
- Buddy's messages are pale orange on the left. The user's are blue on the right.
- Short, casual messages. The thumbs-up becomes a send button when the user types.
- On web, Buddy is a side panel that can be hidden. While hidden, its face sits at the top right, mirrored to look at the label "Need me?" on its left, in orange (`#B83809`, a deeper shade of the secondary colour so it reads), both in one pale orange box (F046). On phone, it is a floating card.

## 12. Panels and forms

"Add a task" (Web 5, Phone 7 and 8) is the example for every form.

**Layout, top to bottom**
1. Small title at the left, X at the right.
2. Name, then Starts and Ends side by side, then quick picks. These three rows are one group, 8px apart.
3. Category, as round pills as wide as their name, 8px apart, wrapping to the next row (F046).
4. Colour, as one row of dots with a + for the user's own colour.
5. "Can overlap other tasks" switch.
6. Save task. On web, Cancel sits next to it. On phone, Save fills the width and the X closes.

No notes field.

**Text**

| Text | Size | Weight | Colour |
|---|---|---|---|
| Panel title | 14px | 400 | Grey |
| Labels above a group | 13px | 400 | Grey |
| Starts, Ends | 14px | 400 | Mid grey |
| What the user entered (name, times) | 15px | 600 | Ink |
| Quick picks | 14px | 400, picked 600 | Grey, picked white |
| Categories | 14px | 500, also when picked | Their own colour, picked white |
| Main button | 14px on web, 15px on phone | 600 | White |

**Fields**
- **Every input field in the app** is white with a thin 1px `#D8E1EE` border and a light grey hint (`#7C8798`) in the same size and weight as the typed text (F046). This includes "Add a to-do" and Buddy's message field, which keep their own rounding.
- The border stays the same while typing: a blue cursor shows the active field.
- Quick picks are a switch, not a field (section 5). Their text is centred and grey, so they don't look like something to type in.
- Name and time fields are 48px high. Quick picks are 40px. Categories are 32px, 36px on phones.
- Names always show in full. Never cut one off with "…".

**Colour**
- Solid blue is for the picked time and the main button. The quick picks are a switch, so pale orange when picked (F046). Quick picks that aren't picked have grey text.
- Orange is not used for times in a form.

**Times**
- On a computer, Starts and Ends open a small floating panel with an hour and a minute column, without scroll bars (F046). The picked hour and minute are solid blue. Picking a minute closes it.
- On a phone or tablet they open the system's own time picker.
- Ends offers no time before Starts.

**Length**
- The lengths are a switch (section 5). The tap area stays the full 40px.
- Quick picks: 15m, 30m, 45m, 1h. Then a separate **Custom** button on the same line, white with the same thin border.
- Custom takes minutes and then shows the result, such as "1h 30m", in pale orange like the quick picks (F046). Ends updates while typing.
- Any length outside the quick picks shows on Custom, so something is always selected.

**When something is wrong**
- If the time runs into another task, a short line says which one and what to do. Save stays pale until it is fixed.

**With the phone keyboard open**
- The card moves up and sits 16px above the keyboard. The X and Save always stay visible; the middle scrolls.
- The card ends cleanly between two groups. Never cut a label in half or leave one without its content.
- Lengths open a number keyboard. Starts and Ends need no keyboard.
- The first tap outside closes only the keyboard, so nothing typed is lost.
- iPhones zoom in on fields with text under 16px. Prevent that zoom when building.

**With a computer keyboard:** Enter saves, Esc closes.

## 13. Time format

- Lengths: `15m`, `1h`, `1h 30m`. No space between the number and its unit, and never "15 min" or "1 h".
- Clock times: 24-hour, `16:05`.
- Days under a chart: `Thu 03/12`, also for empty days (F046).
- Date title on Today: weekday, then day/month/year, `Friday, 01/01/27` (F046). The narrowest phones shorten the weekday. Lessons show `01/01/27`.
- When a task is, on the Timeline and the Circle: `12:30-14:00 (1h30m)`, here without a space in the length (F046). A one-line card on a phone shows only the length.

## 14. Check before showing a screen

Each of these went wrong once. Go through the list every time.

1. **Is every colour clear without an explanation?** The name field was green because of the colour picked below it, and nobody could tell.
2. **Did an existing colour get lost?** The categories had their own colours in the app and were turned plain by mistake. Keep what the app already has, unless asked to change it.
3. **Is only the important text bold?** Everything was semi-bold at first, and it felt loud.
4. **Is the text bigger than it needs to be?** Start at 15px or smaller. A panel title is a label, not a headline.
5. **Are the gaps only 8px or 24px?** Uneven gaps are the main reason a panel looks messy.
6. **Do the edges line up?** Use equal columns, not buttons of different widths that wrap.
7. **Do things that do the same job look the same?** All input fields are white with a light grey border.
8. **Is there an outline, dot, arrow or icon that nobody would miss?** Remove it.
9. **Does the main button stand out?** It shouldn't compete with several other solid blue shapes.
10. **Does it still work with the keyboard open?** Draw that screen too, not only the closed one.
11. **Is there a way to enter something the quick picks don't cover?**
12. **Web and phone?** Make every change on both.

## 15. Still to decide

Design questions only. How the app behaves is the product owner's decision, not part of this file.

- **Task colour or category colour?** Tasks take turns, but the usage bar goes by category, so the two don't match.
- **Grey and peach tasks** are almost white and look faint. Grey can look disabled.
- **Dark theme:** only the task palette has dark values.
- **Older colours on some screens:** Web 2 to 4 and Phone 4 and 5 still use the earlier task and usage bar colours. The colour guide doesn't show the task palette yet.
- **Not designed yet:** Circle view, editing a task, the To-do and Lessons pages, and the pages behind the sidebar and More.
