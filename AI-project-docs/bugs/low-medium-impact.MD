# Low/medium-impact issues

> Parked for later; don't work on them unless asked. When one is fixed, set its Status to `Done (<date>, <PR>)`.
> `—` = no ticket yet; file one (`/speckit-feature-init defect <name>`) when we decide to fix it.

| Ticket | Bug | Description | Status |
|---|---|---|---|
| — | **Medium**: JWT signing key generated at startup | `AuthenticationService.java:47` builds a new HS256 key on every start, so each deploy/restart signs out every user; breaks the BE rule "JWT key must come from a secret". Fix: read it from an env var (e.g. `JWT_SECRET` in `/opt/app/.env`). Not fixed yet: only one user (the owner), and a forced sign-in after deploy is acceptable for now. | Open |
| — | Alloy `netdev` shows the container network | `prometheus.exporter.unix` reads `/proc/net/dev` from inside the Alloy container, so `node_network_*` is Alloy's own veth, not the EC2 NIC (T008). Drop `"netdev"` from `config.alloy` or ignore those series. | Open |
| B013 | Timeline board ignores its `label` | Screen readers always hear "Timeline board" instead of "Day plan" / "Plan" / "Reality". See `B013.MD`. | Open |
| — | Settings kept after the session expires | When the 401 refresh fails (B014), the user is signed out but their settings stay in memory until the next sign-in reloads them (`useAuthSession.ts`). | Open |
| — | `console.log` in onboarding submit | `completeOnboarding.ts:13` logs the user ID and default routine to the browser console. | Open |
| — | 3 lint warnings | Redundant `Boolean()` in `EditingBoard.tsx:207`; missing hook dependencies in `useReflectionMode.ts:67` and `useDailyPlan.ts:42`. | Open |
| — | Decide: keep or remove Push mode "push up" | Push mode can also push the tasks above when a task is dragged up (T002). It is turned off for now by the front-end toggle `PUSH_UP_ENABLED = false` in `ui-personal-routine-manager/src/config/featureFlags.ts`; with it off, dragging a task up still brings the tasks below along, but the tasks above stay (an Overlay-off task stops at the end of the one above). Keep: set it to `true`. Remove: delete the toggle and the `pushUp` part of the filter in `board/utils/dragPreview.ts` (plus its "Push-up on" tests). | Open |
| — | Decide: keep or remove overnight tasks | Tasks that cross midnight (F011, e.g. Sleep 22:00 + 8h) are turned off for now by the front-end toggle `OVERNIGHT_TASKS_ENABLED = false` in `ui-personal-routine-manager/src/config/featureFlags.ts`: dragging, resizing, Push mode, the circle view and the task dialog keep a task within 24:00. Tasks that already cross midnight are left as they are, and Buddy and the API can still create them. Keep: set it to `true`. Remove: also block them in the backend and decide what happens to existing ones. | Open |
| — | Buddy can't clear a task's category | Buddy update tools treat empty category as "keep" (B019); user must clear it in the task dialog. | Open |
| — | Reflection task lines have no category | `ReflectionAiTools` passes `category: null` (B019); Buddy can't see categories when reading a reflection day. | Open |
| — | Analytics bar radius is a raw 4px | `Analytics.module.css` `.stack` uses `4px` (F027); smallest radius token is `--radius-sm` 8px. Add a small token if more spots need it. | Open |
| — | Categories loaded twice per Buddy prompt | `BuddyContextService`: `data()` lists categories and `pageText` calls `namesById` again (B019); one extra small query per Today/Default routine prompt. | Open |
| — | Day overview hour text contrast | White hours inside `DayCategoryBar` segments are under 4.5:1 on the neutral (Uncategorised) segment: 4.13 light, 2.96 dark; light palette accents may be lower. Same data is in the hover title and aria-label (F027). | Open |
| — | Instance log policy wider than needed | `AllowPushLogsToCloudWatch` on `EC2-SSM-Milos` allows `CreateLogGroup` and writes to any log group in ap-southeast-1 (T006 needs only `CreateLogStream`/`PutLogEvents` on `/routinemanager/*`). A compromised box could write junk logs (cost), not read or delete. Narrow the resource if more workloads share the account. | Open |
