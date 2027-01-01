# Tasks: UI colour and layout polish

**Input**: [spec.md](spec.md), [plan.md](plan.md). `FE` = `ui-personal-routine-manager/`. One commit per task.

- [x] T001 [US1] FE `palette/utils/taskColor.ts` (+ test), `board/components/TaskBlock.module.css`, `radial-view/components/{ClockArcs,ClockMiddle,TaskLabels}`, `task-category/components/CategoryPills`: task colours (R1 to R3)
- [x] T002 [US2] FE `board/components/EditingBoard.module.css`: time indicator over tasks (R4)
- [x] T003 [US3] FE `radial-view/components/RadialBoard`, `TaskLabels.module.css`, `RadialDayChart.module.css`: one scroll, with an e2e in `radial-view.spec.ts` (R5)
- [x] T004 [US4] FE `todo/pages/TodoPage`, `todo/components/DoneTodos`: subtitle and Done card
- [x] T005 [US5] FE `task-category/components/CategorySection.module.css`: solid buttons
- [x] T006 [US6] FE `profile/pages/ProfilePage`: spacing, zoom, Sign out
- [x] T007 FE `CLAUDE.md` files (each in its task's commit) and `milos-design-rules.md`
- [x] T008 Lint, unit, build, full e2e, screenshots in both themes at 1600 and 390 px, review
- [x] T009 [US7] FE `lessons/components/LessonForm`: Enter saves on web, with the e2e in `lessons.spec.ts`
- [x] T010 FE `styles/{tokens,base}.css`: picked board view in the secondary colour (FR-011)
- [x] T011 FE `task-category/components/CategoryPills`: outlined when not picked (FR-012)
- [x] T012 FE `board/components/TimeField`, `TaskEditModal`, `todo/components/ScheduleDialog`: time picker (FR-013)
- [x] T013 FE `board/components/EditingBoard`, `settings/utils/settingsSchema`: double hour height, zoom up to 150% (FR-014)
- [x] T014 FE `components/layout/navEntries`, `daily/pages/DailyRoutinePage`, `todo/components/TodoPanel`: to-do labels and Manage (FR-015)
- [x] T015 FE `board/components/TaskBlock.module.css`: fainter finished tasks (FR-016)
- [x] T016 FE `board/components/{TimeField,TimePopupField}`, `components/ModalDialog`: floating picker with `@floating-ui/react-dom`, system picker on touch (FR-013)
- [x] T017 FE `board/utils/taskCard`, `radial-view/components/TaskLabels`: task time format (FR-017)
- [x] T018 FE `components/icons/brand`, `styles/tokens.css`: new Buddy face (FR-018)
- [x] T019 FE `todo/components/TodoPanel`: add field first, click opens, done in the menu (FR-019)
- [x] T020 BE `application.yml` `task-palette`, `TaskColorService`; FE `styles/tokens.css`: new palette (FR-020)
- [x] T021 FE `lessons/pages/LessonsPage`: order, hint, black dates, no highlight (FR-021)
- [x] T022 FE `daily/components/DateNav`: day/month/year title (FR-022)
- [x] T023 FE `daily` and `default-routine` pages, `CompareBoards`, `BoardToolbar`: view switch in the tools row (FR-023)
- [x] T024 BE `TodoDonePage.total`; FE `todo/components/DoneTodos`: Done as a heading with the total (FR-006)
- [x] T025 FE `todo`: done to-dos are read-only, count in tasks (FR-006)
- [x] T026 FE `analytics/utils/analyticsStory`: seven labelled days (FR-024)
- [x] T027 FE `todo/components/{TodoList,DoneRow}`: one list for the page and Today's panel (FR-019)
- [x] T028 FE every `::placeholder` weight; `radial-view/components/ClockMiddle` (FR-025, FR-026)
- [x] T029 FE `analytics`: 30 daily columns (FR-024)
- [x] T030 FE `components/layout/PageHeader`: "Need me?" beside a mirrored Buddy (FR-018)
- [x] T031 FE `utils/formatDayMonthYear`, `lessons`: dates as `01/01/27`, shared button for Write (FR-021)
- [x] T032 FE `components/Switch`, `profile`: smaller switches, more space (FR-008)
- [x] T033 FE `todo`: stronger light tints, "Mark as done" in the menu instead of the tick circle (FR-001, FR-019)
- [x] T034 FE `radial-view/components/ClockMiddle`: "10 daily tasks"; `components/layout/Sidebar`: "Beta version" (FR-026, FR-027)
- [x] T035 FE `auth/pages/AuthPage`: two-colour name, phone bar, centred form (FR-028)
- [x] T036 FE `components/layout/TabBar`, `lessons/pages/LessonsPage`, `styles/base.css`: solid current tab, black Write (FR-029)
