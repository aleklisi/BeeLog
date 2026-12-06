# Tasks

## 1. Trutowsk View - Collapsible Zapotrzebowanie Section

- [ ] 1.1 Add collapsible "Zapotrzebowanie" section to trutowsk view component, reusing the existing collapsible section pattern from collapsible-hive-settings (green header style, chevron, aria-expanded, session state). Verify: section renders and toggles correctly in browser.
- [ ] 1.2 Add three input fields inside the collapsible content: number input for "liczba matek" (required), text input for "linia matek" (optional), checkbox for "grupuj po trutowiskach" (optional). Verify: all inputs render, accept input, and show validation for required field.
- [ ] 1.3 Add search button that triggers demand calculation with current input values. Verify: button is clickable and calls calculation function.

## 2. Demand Calculation Logic

- [ ] 2.1 Create pure Elm module `TrutowskZapotrzebowanie` with function `calculateDemand : Int -> Maybe String -> Bool -> List UlikWeselny -> DemandResult` implementing the demand calculation. Verify: unit tests cover all input combinations and edge cases.
- [ ] 2.2 Implement filtering by queen line (exact match on `liniaMatki` field when provided). Verify: unit test with mixed queen lines returns only matching.
- [ ] 2.3 Implement grouping by trutowisko when checkbox is checked. Verify: unit test returns grouped results with per-group totals.
- [ ] 2.4 Define `DemandResult` type and ensure it contains all data needed for display (flat list or grouped structure). Verify: type compiles and tests pass.

## 3. Uliki Weselne Sorting

- [ ] 3.1 Modify trutowsk view model to sort `ulikiWeselne` list by `queenEmergenceDate` ascending (oldest first) before rendering. Verify: list displays in correct order in browser with test data.
- [ ] 3.2 Handle missing `queenEmergenceDate` by placing those nuclei at the end of the list. Verify: unit test confirms nuclei without dates appear after dated ones.
- [ ] 3.3 Ensure stable sort for nuclei with same emergence date (e.g., by ID as tiebreaker). Verify: unit test confirms stable ordering.

## 4. Integration & Display

- [ ] 4.1 Wire demand calculation into trutowsk view: on search, call `calculateDemand` with current inputs and uliki weselne data, store result in model. Verify: search produces result in model.
- [ ] 4.2 Render demand results inside the expanded "Zapotrzebowanie" section (flat list or grouped by trutowisko with totals). Verify: results display correctly for both grouped and ungrouped modes.
- [ ] 4.3 Add validation error display when "liczba matek" is empty or non-positive. Verify: error message shows and search is blocked until valid.

## 5. Tests

- [ ] 5.1 Add elm-test unit tests for `TrutowskZapotrzebowanie.calculateDemand` covering: valid inputs, queen line filter, grouping, edge cases (empty list, all filtered out). Verify: `make elm_test` passes.
- [ ] 5.2 Add elm-test unit tests for uliki weselne sorting logic (with dates, without dates, same dates). Verify: `make elm_test` passes.
- [ ] 5.3 Add integration test (or manual verification steps) for the full trutowsk view: collapsible toggle, input validation, search, results display, sorting. Verify: feature works end-to-end in browser.

## 6. Accessibility & Polish

- [ ] 6.1 Ensure collapsible header has proper `aria-expanded`, keyboard focus, and 44px touch target (matching collapsible-hive-settings). Verify: axe-core or manual a11y check passes.
- [ ] 6.2 Apply consistent spacing and dark mode support for new inputs and results (matching existing trutowsk view style). Verify: visual review in light and dark themes.
- [ ] 6.3 Ensure no Firestore writes or localStorage persistence for collapsible state (session only). Verify: code review confirms no persistence calls.

## Workflow follow-up

- Run `make all_test` to verify full test suite passes
- Review README.md for any user-visible changes needing documentation
- Archive the change after implementation and review are complete