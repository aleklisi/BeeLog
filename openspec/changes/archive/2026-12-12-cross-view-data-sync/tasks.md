# Tasks

## 1. Canonical model and navigation

- [x] 1.1 Keep loaded child snapshots and field edits synchronized between the selected apiary and visible hive/mating-hive projections; verify with `make elm_test` and the cross-view E2E scenario.
- [x] 1.2 Clear or hydrate hive and mating-hive projections when navigation changes apiary or enters a detail view; verify with `make elm_test` and the cross-view E2E scenario.
- [x] 1.3 Recompute To-Do and invalidate Performance derived state after every accepted data update; verified by Elm tests and the full E2E suite.

## 2. Mutation and snapshot synchronization

- [x] 2.1 Route hive and mating-hive field, full-record, rename, order, create, delete, and move updates through the shared snapshot projection path; apply local state/frame counter deltas and verify Elm/E2E flows.
- [x] 2.2 Keep note create, update, delete, and note snapshot results synchronized with `notes` and `notesByHive`; verified by note-tagging and To-Do E2E coverage.
- [x] 2.3 Preserve active-view-only Firestore listeners and keep the detail-to-list E2E mutation adapter and Elm projection in sync; verify with `make e2e_test PLAYWRIGHT_ARGS="e2e/cross-view-data-sync.spec.js"`.
- [x] 2.4 After creating a commercial hive beyond the active page limit, expand and rebind the active query so the new hive appears immediately; verify with the pagination boundary E2E scenario.

## 3. Failure handling and user flows

- [x] 3.1 Ensure failed hive and mating-hive writes report a visible error and reload the active data scope; verify compilation and behavior through the active-view reload handlers.
- [x] 3.2 Cover detail-to-list return without reload plus note, move, delete, and To-Do flows in the E2E suite; verified with `make e2e_test`.

## 4. Documentation and integration

- [x] 4.1 Document the delivered cross-view synchronization behavior in README and CHANGELOG; verify the documentation matches the implemented behavior.
- [x] 4.2 Validate OpenSpec and run the required Elm, E2E, and OpenSpec checks through `make elm_test`, `make e2e_test`, and `make test_openspec`.

## Workflow follow-up

- Archive the change after review requirements are satisfied.
