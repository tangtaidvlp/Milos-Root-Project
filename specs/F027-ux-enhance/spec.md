# Feature Specification: UX Enhance (Circle overview bar, Analytics polish, Settings layout, Done badge)

**Feature Branch**: `feat/F027-ux-enhance`

**Created**: 2026-12-12

**Status**: Draft

**Input**: User description: "UX Enhance. 1) Task categories overview for a day with a Percentage Bar in the Radial Chart view, styled like the macOS storage bar (image 1). 2) Analytics screen: add Day/Month date, more vertical spacing in 'Where your time went' and 'Day by day', relabel to 'How your time went' and 'How tasks going', slightly rounded bar corners. 3) Personal Setting content does not use the full width and the page has extra scroll space below. 4) Radial chart task label Done badge: green background, white text."

Reference images: macOS storage bar (style for story 1); current Analytics screen (story 2).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Day category overview bar on the Circle view (Priority: P1)

In the Circle view, the user sees one horizontal bar that splits the 24-hour day by task category, so they know at a glance how the day is shared out.

Style (from reference image 1): a rounded card with a title on the left and a summary on the right (e.g. "Day overview" · "14.5 h of 24 h planned"). Below it, one rounded bar: a coloured segment per category, sized by its share of 24 h, with thin gaps between segments. The unplanned rest is a neutral grey segment showing its hours in the middle (e.g. "9.5 h free"). A legend row below has a coloured dot and the name of each category.

**Why this priority**: The only new capability; the other stories are polish.

**Independent Test**: Open Today in Circle view with tasks in 2+ categories and check the bar segments, the summary and the legend against the task durations.

**Acceptance Scenarios**:

1. **Given** a day with Work 8 h, Health 1 h and 2 h without a category, **When** the Circle view shows, **Then** the bar shows Work 33%, Health 4%, Uncategorised 8% and a grey free part of 13 h (54%), and the summary reads "11 h of 24 h planned".
2. **Given** a category with a colour, **When** the bar shows, **Then** its segment and legend dot use that category's colour, the same as on Analytics, in light and dark theme.
3. **Given** the user hovers a segment, **Then** it shows the category name, hours and percent; screen readers hear all shares from the bar.
4. **Given** the user moves, adds, edits or deletes a task, **When** the change is saved, **Then** the bar updates without a page reload.
5. **Given** a day with no tasks, **Then** the bar is all grey "24 h free" and the legend is empty.

---

### User Story 2 - Clearer Analytics charts (Priority: P2)

The user reads the Analytics charts more easily: each bar shows its date, the chart parts have room between them, the titles read naturally and the bars look softer.

**Why this priority**: The user finds the current screen hard to read. The data stays the same; only the display changes.

**Independent Test**: Open Analytics at 7 days and at 30 days and compare with the requirements below.

**Acceptance Scenarios**:

1. **Given** the 7-day range, **Then** each bar label shows the weekday and, below it, the day/month (e.g. "Sat" / "6/12").
2. **Given** the 30-day range, **Then** the labels that are shown use day/month, and labels never overlap.
3. **Given** either chart, **Then** there is clear vertical space between the title and the bars, and between the bars and the date labels below.
4. **Given** the charts, **Then** the titles read "How your time went" (was "Where your time went") and "How tasks going" (was "Day by day").
5. **Given** a bar, **Then** its top corners are slightly rounded. Stacked segments inside a bar keep straight joins.

---

### User Story 3 - Personal Setting layout fix (Priority: P3)

The Personal Setting content uses the page's full available width, and the page ends at its last section with no empty scroll space below.

**Independent Test**: Open Personal Setting on desktop and mobile widths, then scroll to the bottom.

**Acceptance Scenarios**:

1. **Given** a desktop width, **Then** the sections fill the content width like the other pages do (e.g. Analytics).
2. **Given** any width, **When** the user scrolls to the bottom, **Then** scrolling stops at the last section plus the normal page padding.

---

### User Story 4 - Green Done badge in the Circle view (Priority: P3)

A done task's "Done" badge on the Circle view label has a green background and white text, so finished tasks stand out.

**Independent Test**: Mark a task done and view the Circle view in light and dark theme.

**Acceptance Scenarios**:

1. **Given** a done task, **Then** its label's "Done" badge uses an existing app green as background with white text, readable (contrast ≥ 4.5:1) in light and dark theme.
2. **Given** the "Now" badge or tasks not done, **Then** nothing changes.

---

### Edge Cases

- Overlapping tasks (Overlay mode) make planned time over 24 h: the bar scales to the total planned time, shows no free segment, and the summary still shows the real total (e.g. "26 h planned").
- A task that crosses midnight counts its full duration in the day it belongs to.
- Very small shares (< 1%) still show as a thin visible segment; the legend still lists them.
- Many categories: the legend wraps to more lines and never overflows the card.
- Categories not yet loaded or failed to load: tasks count as Uncategorised; the bar still shows.
- A deleted category's tasks count as Uncategorised.
- Narrow screens: the card fits the width; the free-hours text is hidden when its segment is too narrow.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Both board views (Circle and Timeline) MUST show the day category overview above the board everywhere they appear (Today, Default routine, Reflection compare, Onboarding Timeline).
- **FR-002**: The bar MUST give each category one segment whose width is its total task minutes ÷ 24 h. Tasks without a category form one "Uncategorised" segment in a neutral colour.
- **FR-003**: Unplanned time MUST show as a grey "free" segment with its hours as text. When planned time ≥ 24 h, there is no free segment and segments scale to the planned total.
- **FR-004**: The overview MUST show the bar and a legend with a colour dot and name per category, in bar order (largest first, Uncategorised last). No card, title or summary (user feedback).
- **FR-005**: Segment and dot colours MUST match the category's colour as used on Analytics, in both themes.
- **FR-006**: Each segment MUST show name, hours and percent on hover; the bar MUST give screen readers all shares and the free time.
- **FR-007**: The bar MUST follow the current task data (updates after any task change, no reload).
- **FR-008**: Analytics bar labels MUST include the date as day/month: weekday + day/month at 7 days; day/month on the shown labels at 30 days.
- **FR-009**: Analytics charts MUST add vertical space between title and bars, and between bars and date labels.
- **FR-010**: Analytics chart titles MUST read "How your time went" and "How tasks going".
- **FR-011**: Analytics bars MUST have slightly rounded top corners.
- **FR-012**: Personal Setting content MUST fill the available content width, and the page MUST NOT scroll past its last section plus normal padding.
- **FR-013**: The Circle view "Done" badge MUST use an existing app green as background with white text, at ≥ 4.5:1 contrast in both themes.

### Key Entities

- **Day category share** (derived, not stored): category (or Uncategorised), total minutes, percent of 24 h, colour. Comes from the day's tasks and the user's categories that the board already has.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: For any test day, the bar's segment percents and free hours match the task durations within 1 percentage point / 0.1 h.
- **SC-002**: A user can name the day's largest category within 3 seconds of opening the Circle view.
- **SC-003**: All Analytics date labels show day/month and none overlap at 320 px, 768 px and 1440 px widths, in both ranges.
- **SC-004**: Personal Setting has 0 px of scroll past its last section, and its content width equals the other pages' content width.
- **SC-005**: The Done badge text reaches ≥ 4.5:1 contrast in light and dark theme.
- **SC-006**: Changes are display-only: no data, account or server behaviour changes.

## Assumptions

- The bar measures **planned** time (all tasks of the day, done or not), not done time; Analytics already covers done time.
- The bar sits above the board in both Circle and Timeline views (user feedback).
- Percentages and hours round to whole percent and one decimal hour (e.g. "14.5 h"), like Analytics.
- "Day/Month" uses the app's current date locale (en-GB): numeric "6/12" on bars.
- "How tasks going" is used exactly as written.
- Rounded corners: small radius (about 4 px) on the top of each bar; the overview bar itself is fully rounded at both ends like the reference.
- "Milky green": an existing app green, no new colour. The main success green gives white text only ~3.3:1, so the badge uses an existing darker green that passes 4.5:1 in both themes.
- Frontend only; no backend or API change (the board already has task durations and categories).
