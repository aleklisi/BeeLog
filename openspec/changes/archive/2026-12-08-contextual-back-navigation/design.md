# Design

## Context

`Model.viewState` is a single Elm union value that already carries all routing context (apiary, hive, ulik, batch, resource IDs). Navigation currently assigns it directly in several places and uses three ad-hoc mechanisms for back targets:

- `todoReturnView`, set only when navigating from `TodoView` to a detail target.
- `performanceReturnView`, set when opening Performance.
- Hardcoded parents such as `ApiariesView`, `UlikListView`, `HiveListView`, or `QueenRearingView` in each view.

This produces inconsistent behavior. The same mating-hive detail returns to different places depending on which entry point set the last ad-hoc field, and a projection list entered from Todo or from a primary section always falls back to Apiaries.

## Goals / Non-Goals

**Goals:**

- One consistent, in-memory navigation history for authenticated views.
- Back returns to the previously displayed view, not a hardcoded parent.
- Context fallbacks remain available for NFC and deep-link entries with empty history.
- Redirects after moving or deleting an object do not leave a stale detail as the back target.
- Minimal UI change: only the destination of existing back controls changes.

**Non-Goals:**

- Browser Back/Forward integration, URL-per-view routing, or persisted history.
- Adding back controls to primary views.
- Replacing the existing `previousPrimaryView` logic used when a module is disabled while Settings is open.

## Decisions

### 1. History is a LIFO list on `Model`

Add `viewHistory : List ViewState`, most recent first. Forward navigation prepends `model.viewState`; back navigation pops the head. The list is capped at 20 entries with `List.take`. It is never persisted; a full page reload starts empty.

### 2. Only authenticated app views are recorded

`LoginView`, `PublicLandingView`, `PublicProfileView`, and `PublicDirectoryView` are excluded. All other view states are recorded, including primary sections, projections, detail views, To-Do, Settings, and Performance. Navigating to the currently displayed view does not add a duplicate entry.

### 3. Back never records

`NavigateBack fallback` pops the head and applies navigation without recording the current view. When history is empty it navigates to the context fallback supplied by the view. Back therefore walks the real chain instead of cycling between the last two views.

### 4. Context fallbacks preserve current behavior

| Current view | Fallback when history is empty |
| --- | --- |
| `UlikDetailView { apiaryId, ulikId, ulikName }` | `UlikListView` for the ulik's current apiary |
| `HiveDetailView { apiaryId, hiveId, hiveName }` | `HiveListView` for the hive's current apiary |
| `UlikListView` / `HiveListView` | `ApiariesView` |
| `TodoView` | `ApiariesView` |
| `SettingsView` | `ApiariesView` |
| `PerformanceView` | `ApiariesView` |
| `QueenRearingBatchView` | `QueenRearingView` |
| `QueenRearingResourcesView` | `QueenRearingView` |
| `QueenResourceDetailView` | `QueenRearingResourcesView` |

The detail fallbacks must use the object's actual apiary, not the apiary from the original deep link, so a moved hive or ulik still returns to the projection where it currently lives.

### 5. Redirects replace the current entry

Move and delete actions that redirect from a detail drop one history entry instead of pushing the detail:

- Moving a mating hive from its detail redirects to the source `UlikListView`; the detail and the source list are collapsed into the list.
- Deleting an open rearing batch redirects to `QueenRearingView` and drops the deleted detail.
- Deleting an open queen-rearing resource redirects to `QueenRearingResourcesView` and drops the deleted detail.

### 6. History is cleared when the session context resets

Sign-in and sign-out clear the history. Disabling a module also clears it so back cannot land in a hidden module; re-enabling a module does not restore old entries.

### 7. Implementation shape

`Main.elm` extracts the existing `NavigateTo` body into a helper with an explicit history mode (`RecordView`, `KeepHistory`, `ReplaceCurrent`). `NavigateTo` uses `RecordView`, `NavigateBack` uses `KeepHistory` after popping, and move/delete redirects use `ReplaceCurrent`. `OpenPerformance` records the current view before switching to `PerformanceView`.

### 8. Accessibility and mobile behavior

The visible back controls and their labels (`← Powrót`, `← Back`, `← Lista serii`, `← Zasoby`) do not change. Touch targets and dark-mode styling remain untouched because the buttons are the same components. Only their `onClick` message changes.
