# Proposal

## Why

Back navigation in BeeLog is inconsistent. Each back control computes its destination independently: some use the ad-hoc `todoReturnView`, some use `performanceReturnView`, and the rest use a hardcoded parent. A mating hive opened from a trutowisko returns to that trutowisko, but the same detail opened from the To-Do list or after a section switch can send the user to the Apiaries list instead of the view they actually came from. Users lose orientation and must re-open the projection they were inspecting.

## What Changes

- Keep an in-memory navigation history for authenticated views (the 20 most recent entries).
- Record the view being left on every successful forward navigation between authenticated views.
- Make every in-app back control pop the history instead of using a fixed parent.
- Preserve today's context defaults when the history is empty, for example a mating hive or hive opened from an NFC tag returns to the projection where the object currently lives.
- Replace the current history entry after action redirects (moving a mating hive, deleting a series or a queen-rearing resource) so back never re-opens a stale detail.
- Keep back-button placement unchanged: no new back buttons on primary views.
- Keep browser history and URLs unchanged; this change covers in-app controls only.

## Decisions

1. **All authenticated views are recorded.** Menu switches, projection drill-downs, To-Do targets, Settings, Performance, and queen-rearing views all participate in one history. A confirmed decision on 2026-12-07 selects this over drill-down-only history.
2. **Redirects replace the current entry.** Moving a mating hive or deleting a series/resource does not push the detail into history. Back returns to the view before the redirect subject. Confirmed on 2026-12-07.
3. **Back-button placement stays as-is.** Only the destination changes. No back control is added to Apiaries, Mating Apiaries, Commercial Apiaries, or Queen Rearing primary views. Confirmed on 2026-12-07.
4. **In-app only.** Browser Back and URL routing are out of scope for this change. Confirmed on 2026-12-07.

## Capabilities

### Modified Capabilities

- `main-navigation`: Add a per-session navigation history and context-aware back behavior across projections, detail views, To-Do, Settings, Performance, and queen-rearing views.

## Impact

- `frontend/src/Types/Core.elm`: add `viewHistory` to `Model` and a `NavigateBack` message.
- `frontend/src/Main.elm`: extract navigation application, record/pop history, reset on auth changes and module disabling, replace history on redirects.
- `frontend/src/Views/{Trutowisko,PasieczyskoTowarowe,HiveDetail,UlikDetail,Todo,Performance,Settings,QueenRearing,QueenRearingResources}.elm`: send `NavigateBack` with the existing context fallback.
- `frontend/tests`: unit tests for recording, popping, fallbacks, and resets.
- `e2e`: coverage for returning from a projection to the previous section and from Settings/Performance back to the projection.
