# Token contract

`src/styles/tokens.css`. Names stay where the role is the same, so existing CSS follows. Light / dark.

| Token | Light | Dark | Role |
|---|---|---|---|
| `--color-bg-app` | `#EBF2FC` | `#0D131D` | Page |
| `--color-bg-surface`, `--color-bg-sidebar` | `#FFFFFF` | `#151D2A` | Panels, fields |
| `--color-bg-subtle`, `--color-bg-muted` | `#F1F5FB` | `#1E2838` | Quiet fill |
| `--color-bg-overlay` | black 32% | black 60% | Behind dialogs |
| `--color-border` | `#D8E1EE` | `#33405A` | Controls, fields |
| `--color-border-strong` | `#B3BECD` | `#5A6880` | Empty circles, off switches |
| `--color-line` (new) | `#E7EDF6` | `#222D3F` | Hour lines, dividers |
| `--color-text-primary` | `#1C2740` | `#E6ECF5` | Ink |
| `--color-text-secondary`, `--color-text-muted` | `#566074` | `#A7B3C6` | Grey |
| `--color-text-placeholder` | `#7C8798` | `#7F8CA1` | Hints, disabled icons, Starts/Ends |
| `--color-accent` | `#2A5FB8` | `#3A6FCB` | Blue, solid |
| `--color-accent-hover` | `#1B4186` | `#2F61BA` | |
| `--color-accent-soft` | `#DFEAFB` | `#22344F` | Current page |
| `--color-accent-text` | `#1B4186` | `#A9C8F8` | Text on pale blue, blue text and icons |
| `--color-accent-subtle` | `#F3F8FF` | `#1A2536` | To-do blocks |
| `--color-danger` | `#A32A1C` | `#F2907F` | Reset day, delete, overdue, errors |
| `--color-now` (new) | `#D2420C` | `#D2420C` | Time label and typing dots |
| `--color-now-line` | `#D2420C` | `#F26A35` | Time line |
| `--color-buddy-bg` (new) | `#FFE4D3` | `#47301F` | Buddy's messages |
| `--color-active` (new) | `#2FA66A` | `#2FA66A` | "Active now" dot |
| `--color-priority-high-bg` (new) | `#FCEAEE` | `#392935` | High-priority to-do |
| `--color-priority-high` (new) | `#D94A6A` | `#EE6F8C` | Its flag |

Tokens not listed (`highlight`, `success`, `task-current`, `ai-*`, clock, illustration, `accent-bright`) stay as they are until the feature that restyles their screen; that feature deletes them.

**Type**: `--font-size-xs` 12, `-sm` 13, `-base` (new) 14, `-md` 15, `-lg` 17, `-xl` 24, `-2xs` 11.
**Radius**: `--radius-xs` (new) 8 picked part, `--radius-sm` 11 buttons and switches, `--radius-md` 12 fields, `--radius-task` (new) 14, `--radius-lg` 18, `--radius-xl` 24, `--radius-card` (new) 30.
**Control height**: `--control-height` (new) 36px; 40px at ≤ 760px.

`src/components/icons/brand.tsx`: `MilosLogo`, `BuddyFace` (`isAsleep`), `DefaultAvatar`. Artwork colours are `--color-art-*` tokens, the same in both themes.
`src/utils/formatDuration.ts`: `formatDuration(minutes)`.
