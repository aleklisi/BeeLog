# Design

## Context

The commercial apiary view (`frontend/src/Views/PasieczyskoTowarowe.elm`) currently has a placeholder "Zbor" tab (`CHSubViewZbor`) showing a "Funkcja w przygotowaniu" message. The recent `ustawienia-pasiek-i-trutowisk-zakladki` change added the tab structure (`CHSubViewSettings`, `CHSubViewZbor` in `Types/Core.elm`, tab bar in `PasieczyskoTowarowe.elm`, handlers in `Update/Varroa.elm`).

Harvest data exists as "Miodobranie" action notes in `hives/{hiveId}/notes` with marker `[BeeLog akcja ula]`, keys `[AKCJA] Miodobranie`, `[DATA]`, `[RAMEK]`, `[AUTOR]`. Parsing logic exists in `frontend/src/Update/HiveActions.elm` (`buildNoteText`).

Varroa monitoring chart (`frontend/src/Varroa/Chart.elm`) and pollen chart (`frontend/src/Pollen/Chart.elm`) provide patterns for apiary-level charts with hive series, legend filtering, date range selectors, and dark mode support. Pollen data is loaded via `jsLoadPollenCollections` port in `frontend/src/js/notes.mjs` which queries notes with `pollenCollection: true`.

## Goals / Non-Goals

**Goals:**
- Implement functional "Zbiór" tab with harvest chart reusing existing note data
- Follow existing chart patterns (Varroa/Pollen) for consistency
- Add JS port to load and parse "Miodobranie" notes per apiary
- Implement daily aggregation and cumulative calculation in Elm
- Toggle between bar chart (events) and line/area chart (cumulative)
- Default to cumulative mode; season = calendar year (Jan 1 – Dec 31)
- All hives shown with legend filtering; read-only view

**Non-Goals:**
- No new Firestore collections, fields, indexes, or security rules
- No data entry in the "Zbiór" tab (use existing hive detail "Miodobranie" action)
- No changes to hive detail view or note format
- No offline/PWA-specific changes
- No migration needed (existing notes work immediately)

## Decisions

### 1. Chart component: Extend Pollen.Chart or new Harvest.Chart?
**Decision:** Create new `frontend/src/Harvest/Chart.elm` modeled after `Pollen/Chart.elm` but with dual rendering (bars for events, line/area for cumulative).

**Rationale:** Pollen chart uses bars only. Varroa chart uses lines only. Harvest needs both modes with different visual semantics. A dedicated module keeps concerns separate and allows mode-specific rendering logic (bar stacking, area fill for cumulative).

**Alternatives considered:**
- Extend `Pollen.Chart` with mode parameter: rejected - different visual semantics, would complicate Pollen chart
- Extend `Varroa.Chart` with bar mode: rejected - Varroa has treatments, thresholds, method filtering not needed here
- Single chart with conditional rendering: chosen - new module with internal mode switch

### 2. Data loading: New JS port or reuse existing?
**Decision:** Add new port `jsLoadHarvestCollections` in `frontend/src/Ports.elm` with handler in `frontend/src/js/notes.mjs` mirroring `jsLoadPollenCollections` but filtering for `[BeeLog akcja ula]` + `[AKCJA] Miodobranie`.

**Rationale:** Pollen loader filters `pollenCollection: true` flag. Harvest notes don't have a flag - they're identified by marker + action type. Separate loader keeps logic clean and avoids polluting pollen loader with string parsing.

**Alternatives considered:**
- Reuse `jsLoadPollenCollections` with different query: rejected - different filter logic, would require query changes
- Load all notes client-side and filter in Elm: rejected - too many notes, Firestore reads cost

### 3. Data transformation: JS or Elm?
**Decision:** JS loader returns parsed `{ date, frames }` per hive (already aggregated per day). Elm does cumulative calculation and chart data shaping.

**Rationale:** JS can efficiently aggregate multiple notes per day per hive in the loop. Elm handles the cumulative running total which depends on chart date range and season start. Keeps JS simple, Elm pure.

**Alternatives considered:**
- Full cumulative in JS: rejected - season start logic belongs in Elm (configurable, testable)
- All raw notes to Elm: rejected - bandwidth, parsing duplication

### 4. Model state for harvest chart
**Decision:** Add to `Types/Core.elm` Model:
```elm
harvestSelectedHiveId : Maybe String
harvestChartDateFrom : String
harvestChartDateTo : String
harvestCollections : List { hiveId : String, hiveName : String, entries : List { date : String, frames : Int } }
harvestLoading : Bool
harvestError : Maybe String
harvestLoadedApiaryId : Maybe String
harvestChartMode : HarvestChartMode  -- Events | Cumulative
```

**Rationale:** Mirrors pollen/varroa pattern. `harvestChartMode` defaults to `Cumulative`. Date range defaults to season (Jan 1 – today for cumulative, Jan 1 – Dec 31 for events).

### 5. Season calculation
**Decision:** Season = calendar year of `model.currentDate`. `harvestSeasonRange : String -> (String, String)` returns `(year ++ "-01-01", year ++ "-12-31")` for events mode; for cumulative mode, chart dateTo = `model.currentDate` (today), dateFrom = Jan 1.

**Rationale:** Simple, predictable, matches user's "calendar year" answer. No per-apiary config needed.

### 6. Chart visual design
- **Events mode**: Vertical bars, one per day with data. X-axis: days with harvest. Y-axis: frames (integer). Hive series: grouped bars or stacked? **Grouped bars** (side-by-side) for hive comparison.
- **Cumulative mode**: Line chart with area fill under each hive's line. X-axis: continuous Jan 1 – today. Y-axis: cumulative frames. Legend click toggles series visibility (like varroa).
- Colors: reuse `palette` from Pollen/Varroa charts.
- Tooltip on hover: date, hive name, frames (events) or cumulative total (cumulative).

### 7. i18n additions
Add to `I18n/CommercialHives.elm`:
- `zbior` label: "Zbiór" / "Harvest" (replaces `zbor`)
- `zbiorEvents`: "Wydarzenia" / "Events"
- `zbiorCumulative`: "Skumulowane" / "Cumulative"
- `zbiorInfoText`: explanation text
- Chart axis labels, tooltips

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Multiple "Miodobranie" notes per day per hive - aggregation logic bugs | Unit tests for daily aggregation in Elm (`Harvest.Chart` or `Harvest.Aggregation` module) |
| Large apiaries (50+ hives) - chart performance | Virtualize SVG rendering, limit points per series, test with 50 hives |
| Notes with malformed [RAMEK] - parsing errors | Robust parser in JS with ignored count (like varroa/pollen), show warning if >0 |
| Season boundary at year change - cumulative reset | Explicit test for Dec 31 → Jan 1 transition |
| Dark mode contrast for area fills | Use semi-transparent fills with distinct borders, test in both modes |
| Merge conflicts with `refactor-model-by-views` (Types/Core.elm, Model) | Implement after refactor or coordinate; design uses additive fields only |
| JS loader reads all hive notes subcollections - read cost | Same pattern as pollen/varroa; acceptable for typical apiary sizes (<100 hives) |
| No data state - empty chart UX | Show "Brak danych o zbiorach" message with link to hive detail actions |

## Migration Plan

1. Create new modules: `Harvest/Chart.elm`, `Harvest/Aggregation.elm` (pure functions)
2. Add ports: `jsLoadHarvestCollections`, `harvestCollectionsReceived`
3. Add JS handler in `notes.mjs`
4. Extend Model in `Types/Core.elm` with harvest fields
5. Add update handlers in new `Update/Harvest.elm` or `Update/Varroa.elm`
6. Replace `zborPlaceholderView` with `harvestView` in `PasieczyskoTowarowe.elm`
7. Update i18n in `CommercialHives.elm`
8. Add Elm tests for aggregation, cumulative calculation
9. Add E2E tests for chart rendering, mode toggle, hive filtering
10. Run `make all_test`

Rollback: Revert to placeholder view by switching `CHSubViewZbor` case back to `zborPlaceholderView`.