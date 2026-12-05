# Tasks

## 1. Build pure metrics and date handling

- [x] 1.1 Preserve a numeric note timestamp in the model/decoder and add pure date-range helpers; verify locale-independent filtering and inclusive boundaries with `make elm_test`.
- [x] 1.2 Implement pure apiary and queen-rearing metrics, including partial-note labeling and missing-value handling; verify each formula and empty-data case with `make elm_test`.
- [x] 1.3 Add deterministic metric fingerprinting and cache invalidation for data, tab, period, and language; verify recalculation and cache reuse with `make elm_test`.

## 2. Add performance navigation and views

- [x] 2.1 Add `PerformanceView`, tab/filter state, main-menu entry, and apiary/queen-rearing header entry points; verify correct initial tab, period, and selected apiary with `make e2e_test`.
- [x] 2.2 Build responsive Polish/English tables, CSS bars, empty/loading states, accessible labels, and light/dark styling; verify layout, metric legends, and language/theme changes with `make e2e_test`.
- [x] 2.3 Add CSV export for the active tab and filter through the shared export utility, hiding it when unavailable; verify exported columns and hidden state with `make e2e_test`.

## 3. Integrate and verify

- [x] 3.1 Confirm no Firestore reads, subscriptions, persistence, or analytics were added; inspect the implementation and verify the E2E fixtures run with `make e2e_test`.
- [x] 3.2 Run `make test_openspec` and update the main-navigation specification to include the always-visible authenticated performance entry before archiving; verify both capability specs pass `make test_openspec`.
