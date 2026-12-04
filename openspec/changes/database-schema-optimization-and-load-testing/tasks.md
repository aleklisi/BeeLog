# Tasks

## 1. Baseline and load-test tooling

- [ ] 1.1 Add a deterministic, idempotent Firestore emulator seed generator for the two exact profiles in the spec; verify generated counts and rerun idempotency with `make load_test`.
- [ ] 1.2 Add the opt-in `make load_test` target using emulator-only execution and refuse non-emulator project configuration; verify the target aborts safely outside the emulator and succeeds inside it.
- [ ] 1.3 Measure and commit a baseline report with FCP, list render, view switch, write latency, read/write counts, seed, app revision, and Chromium/4× CPU/4G environment; verify all required fields are present.

## 2. Firestore schema and compatibility

- [ ] 2.1 Update summary fields and denormalized ownership fields for apiary children while preserving `userId` ownership on queen-rearing collections; verify decoder tests cover legacy documents with `make elm_test`.
- [ ] 2.2 Keep complete notes in their existing subcollection and implement a bounded recent-history summary plus full history storage; choose the buffer size from baseline measurements and verify legacy/history boundary cases with `make elm_test`.
- [ ] 2.3 Add transactional `hiveCount`/`ulikCount` maintenance and a recompute path without exposing counters in UI; verify create/delete consistency and repair behavior with `make e2e_test`.
- [ ] 2.4 Add required composite and collection-group indexes in `firestore.indexes.json`; verify optimized emulator queries run and the index definitions match them.
- [ ] 2.5 Update Firestore rules to validate child ownership and immutable parent keys without per-row `get()` on common list reads; verify allowed/denied access with `make rules_test`.

## 3. Query and subscription scaling

- [ ] 3.1 Paginate large hive/ulik/note lists using stable cursors and a configurable 50–100 item page; verify pages contain no duplicates or omissions with `make e2e_test`.
- [ ] 3.2 Limit realtime listeners to the visible view and required data range, with cleanup on navigation, sign-out, and account deletion; verify subscriptions are not duplicated and are released with `make e2e_test`.
- [ ] 3.3 Add tests for list rendering and query behavior at both specified load profiles; verify the UI does not fetch complete histories or collections when opening a list.

## 4. Compare and document performance

- [ ] 4.1 Repeat baseline measurements on the same deterministic seed and environment after optimization; verify the report compares all required metrics and records any threshold exception.
- [ ] 4.2 Document the schema, benchmark method, emulator limitations, and safe migration `--dry-run` workflow; verify documented commands match the Make targets and no production migration is invoked.
- [ ] 4.3 Run `make test_openspec`, `make elm_test`, `make rules_test`, `make e2e_test`, and `make load_test`; verify all pass and no default `all_test` target runs the load suite.
