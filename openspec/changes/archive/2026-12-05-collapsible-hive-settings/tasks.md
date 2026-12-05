# Tasks

## 1. Add session state and toggle behavior

- [x] 1.1 Add `expandedHiveSections` and a pure section-toggle update; reset it when entering hive or mating-hive details. Verify independent toggles and navigation reset with `make elm_test`.
- [x] 1.2 Add a reusable accessible collapsible-section component or view helper; verify native button semantics, `aria-expanded`, `aria-controls`, unique content ids, keyboard focus, and 44 px target in `make e2e_test`.

## 2. Group fields in both detail views

- [x] 2.1 Group basic data, queen, NFC, and advanced fields in `HiveDetailView`, leaving editor/work and notes visible; verify required field placement and empty-section omission with `make e2e_test`.
- [x] 2.2 Apply the same grouping to `UlikDetailView`, leaving state history outside; verify matching section order and independent state with `make e2e_test`.
- [x] 2.3 Keep save/cancel actions outside collapsible content and preserve footer clearance on small screens; verify actions remain visible and content is not obscured with `make e2e_test`.
- [x] 2.4 Confirm collapsing/reopening preserves text and checkbox edits and sends no save; verify with `make elm_test` and `make e2e_test`.

## 3. Verify accessibility and consistency

- [x] 3.1 Verify light/dark styling, focus visibility, labels, and touch sizing in both views with `make e2e_test`.
- [x] 3.2 Run `make elm_test`, `make e2e_test`, and `make test_openspec`; resolve all failures before marking the change complete.

## 4. Consolidate settings into one disclosure

- [x] 4.1 Replace the multiple settings toggles in both detail views with one “Ustawienia” toggle containing every configuration field, including mating-hive dates; keep operational controls outside and update unit/E2E coverage.
