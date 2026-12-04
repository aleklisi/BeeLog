# Tasks

## 1. Availability domain calculations

- [ ] 1.1 Add pure domain helpers for the 30-day default range, 120-day maximum, local date iteration, line grouping, `(N)`/`(UNC)` fallbacks, and count precedence; verify boundary dates and fallback cases with `make elm_test`.
- [ ] 1.2 Group by the existing `breed ++ " " ++ line` label and retain unassigned planned series under `(brak linii)`; verify renamed-label behavior and missing-resource cases with `make elm_test`.
- [ ] 1.3 Exclude completed series and past dates as specified and keep range/filter/expansion state session-only; verify the calculation helpers do not write to Firestore.

## 2. Availability view and navigation

- [ ] 2.1 Add `QueenAvailabilityView` as a queen-rearing subview with multi-select line filters, grouped daily rows, expandable series details, range controls, and neutral empty/date states; verify view state and transitions with `make elm_test`.
- [ ] 2.2 Add the entry action from the queen-rearing header, PL/EN labels, light/dark styling, keyboard/touch interactions, and mobile layout without adding a main-menu item; verify the user flow with `make e2e_test`.
- [ ] 2.3 Keep CSV hidden until `queen-rearing-csv-export` is implemented and its shared generator can be reused; verify the availability view remains fully usable without export support.

## 3. Integration verification

- [ ] 3.1 Add an E2E scenario that opens availability, changes range and line filters, expands a series, and returns to the series list; verify it passes with `make e2e_test`.
- [ ] 3.2 Run `make test_openspec`, `make elm_test`, and `make e2e_test`; verify specified date/count boundaries, translations, and navigation pass.
