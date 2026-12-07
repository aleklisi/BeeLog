# Tasks

## 1. Add the item model and pure rules

- [x] 1.1 Define `TodoItem`, severity, and target types with stable source-derived IDs; verify the types support every spec field and do not depend on display text or list position.
- [x] 1.2 Implement pure rules for commercial hives, mating hives, and queen-rearing batches using existing helpers and indexed joins; add fixtures for each rule and verify them with `make elm_test`.
- [x] 1.3 Implement deduplication, severity/date/title sorting, grouping, and the fixed 200-item cap; test ordering, missing dates, duplicate IDs, cap messaging, and badge counts with `make elm_test`.

## 2. Add To-Do view and data states

- [x] 2.1 Load any missing source collections when entering To-Do and recalculate after relevant updates; verify loading, loaded-empty, and populated states with focused tests.
- [x] 2.2 Render grouped items, severity labels, due dates, and action labels with complete PL/EN text and light/dark styling; verify keyboard focus and narrow-screen layout in E2E coverage via `make e2e_test`.
- [x] 2.3 Render distinct empty, loading, and unavailable-data states; verify that an empty collection never appears as a loading error or an unsupported “no issues” claim.

## 3. Add menu count and navigation

- [x] 3.1 Add the authenticated menu entry and urgent-item badge, including hidden-at-zero and `99+` behavior; verify count, accessible label, and visibility when optional modules are disabled.
- [x] 3.2 Route each item to the matching hive, mating-hive, apiary, or batch view and preserve the return-to-To-Do marker; verify each destination and return path in E2E tests via `make e2e_test`.
- [x] 3.3 Clear stale return state on unrelated navigation and preserve existing direct-entry back behavior; verify detail views opened outside To-Do do not return to To-Do.

## 4. Verify integration

- [x] 4.1 Run `make elm_test` and `make e2e_test`; confirm all new rule, menu, navigation, empty-state, and accessibility scenarios pass.
- [x] 4.2 Review the final change against the spec and confirm no Firestore task persistence or changes to shared attention/next-action thresholds were introduced.
