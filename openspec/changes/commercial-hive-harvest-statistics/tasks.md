# Tasks

## 1. Setup and Model

- [ ] 1.1 Create `frontend/src/Harvest` directory with `Chart.elm` and `Aggregation.elm` modules; verify `elm make` compiles
- [ ] 1.2 Add harvest chart state fields to `Types/Core.elm` Model (`harvestSelectedHiveId`, `harvestChartDateFrom`, `harvestChartDateTo`, `harvestCollections`, `harvestLoading`, `harvestError`, `harvestLoadedApiaryId`, `harvestChartMode`); verify `make elm_test` compiles
- [ ] 1.3 Add `HarvestChartMode` type (`Events | Cumulative`) to `Types/Core.elm`; verify compilation
- [ ] 1.4 Add `jsLoadHarvestCollections` port and `harvestCollectionsReceived` subscription to `Ports.elm`; verify compilation

## 2. JS Data Loader

- [ ] 2.1 Add `jsLoadHarvestCollections` handler in `frontend/src/js/notes.mjs` mirroring `jsLoadPollenCollections` but filtering for `[BeeLog akcja ula]` + `[AKCJA] Miodobranie`; verify no syntax errors with `node --check`
- [ ] 2.2 Implement daily aggregation in JS loader: group notes by hive and date, sum `[RAMEK]` values; return `{ hiveId, hiveName, entries: [{ date, frames }] }`; verify with test data
- [ ] 2.3 Add `parseHarvestNoteText` function in `notes.mjs` to extract date and frames from note text; handle malformed notes with ignored count; verify parsing logic
- [ ] 2.4 Register port subscription in `notes.mjs` `register` function; verify port wiring

## 3. Elm Data Processing

- [ ] 3.1 Implement `Aggregation.elm` with pure functions: `dailyAggregate`, `cumulativeSum`, `seasonRange` (Jan 1 – Dec 31 for events, Jan 1 – today for cumulative); add Elm unit tests in `frontend/tests/HarvestAggregationTest.elm`
- [ ] 3.2 Add `Update/Harvest.elm` with messages: `HarvestLoadCollections`, `HarvestCollectionsReceived`, `SelectHarvestHive`, `SetHarvestChartMode`, `UpdateHarvestDateFrom`, `UpdateHarvestDateTo`, `ClearHarvestDateRange`, `HarvestWholeSeason`; verify compilation
- [ ] 3.3 Wire `Update.Harvest.updateHarvest` into `Main.elm` update function; verify compilation

## 4. Chart Component

- [ ] 4.1 Implement `Harvest.Chart.elm` with `chartView` function accepting model similar to `Pollen.Chart` but with `mode : HarvestChartMode`; render grouped bars for Events, line+area for Cumulative
- [ ] 4.2 Add legend with click-to-toggle hive series (reuse Varroa pattern); verify interaction
- [ ] 4.3 Add date range selectors (from/to inputs, whole season button) like pollen/varroa charts; verify
- [ ] 4.4 Add info icon with tooltip explaining data source; verify in PL/EN
- [ ] 4.5 Ensure dark mode support and responsive layout (375px); verify visually

## 5. View Integration

- [ ] 5.1 Update `I18n/CommercialHives.elm`: change `zbor` label to "Zbiór"/"Harvest"; add `zbiorEvents`, `zbiorCumulative`, `zbiorInfoText`, chart axis labels; verify translations
- [ ] 5.2 Replace `zborPlaceholderView` with `harvestView` in `PasieczyskoTowarowe.elm`; add tab toggle buttons for Events/Cumulative; verify tab renders
- [ ] 5.3 Add `harvestView` function in `PasieczyskoTowarowe.elm` that loads data on first open (like `varroaView`/`pollenView`); verify loading state
- [ ] 5.4 Ensure `CHSubViewZbor` handler in `Update/Varroa.elm` (or new `Update/Harvest.elm`) initializes date range to season and loads collections; verify

## 6. Tests

- [ ] 6.1 Add Elm tests in `frontend/tests/HarvestAggregationTest.elm`: daily aggregation, cumulative calculation, season range, empty data, malformed notes; verify `make elm_test` passes
- [ ] 6.2 Add Elm tests for chart model helpers (dateInRange, xAxisRange) in `frontend/tests/HarvestChartTest.elm`; verify
- [ ] 6.3 Add E2E tests in `e2e/views/commercial/harvest.spec.js`: chart renders in both modes, toggle switches mode, legend filters hives, date range works, empty state shows message, no writes on tab switch; verify `make e2e_test` passes
- [ ] 6.4 Verify existing tests still pass: `make elm_test`, `make e2e_test`, `make test_openspec`

## 7. Documentation and Finalization

- [ ] 7.1 Update `CHANGELOG.md` with entry for this feature
- [ ] 7.2 Update `README.md` if needed (move from "Planowane" to "Dostępne")
- [ ] 7.3 Update `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (local queue) with new entry, dependencies, and recommended phase
- [ ] 7.4 Run full test suite: `make all_test` and verify all pass

## Workflow follow-up

- Run `openspec validate --all --strict` to validate specs
- Archive the change after implementation and review: `openspec archive "commercial-hive-harvest-statistics"`
- Sync delta specs to main specs if needed: `openspec sync --change "commercial-hive-harvest-statistics"`