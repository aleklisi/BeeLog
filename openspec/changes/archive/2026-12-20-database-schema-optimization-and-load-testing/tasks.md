# Tasks

## 1. Baseline and load-test tooling

- [ ] 1.1 Add a deterministic, idempotent Firestore emulator seed generator for the two exact profiles in the spec; verify generated counts and rerun idempotency with `make load_test`.
- [ ] 1.2 Add the opt-in `make load_test` target using emulator-only execution and refuse non-emulator project configuration; verify the target aborts safely outside the emulator and succeeds inside it.
- [ ] 1.3 Measure and commit a baseline report with FCP, list render, view switch, write latency, read/write counts, seed, app revision, and Chromium/4× CPU/4G environment; verify all required fields are present.

## 2. Firestore schema and compatibility

- [ ] 2.1 Update summary fields and denormalized ownership fields for apiary children while preserving `userId` ownership on queen-rearing collections; verify decoder tests cover legacy documents with `make elm_test`.
- [ ] 2.2 Keep complete notes in their existing subcollection and keep only a bounded recent-history buffer in the ulik document (no `hives/{id}/history` writes); choose the buffer size from baseline measurements and verify legacy/history boundary cases with `make elm_test`.
- [ ] 2.3 Add transactional `hiveCount`/`ulikCount` maintenance and a recompute path without exposing counters in UI; verify create/delete consistency and repair behavior with `make e2e_test`.
- [ ] 2.4 Add required composite and collection-group indexes in `firestore.indexes.json`; verify optimized emulator queries run and the index definitions match them.
- [ ] 2.5 Update Firestore rules to validate child ownership and immutable parent keys without per-row `get()` on common list reads; verify allowed/denied access with `make rules_test`.
- [ ] 2.6 Remove `fetchChildrenForApiary` and `persistSummary` from the `jsLoadApiaries` read path, add a page limit, and keep summary backfill only in the migration script; verify the list renders with one read per apiary and zero writes.
- [ ] 2.7 Move the legacy queen-collection migration into the `--dry-run` script path, leaving at most a bounded fallback in the app; verify no full scan runs on first view entry.

## 3. Query and subscription scaling

- [ ] 3.1 Paginate large hive/ulik/note lists with a configurable 50–100 item page: first page as `onSnapshot + limit(pageSize)`, later pages through `getDocs(startAfter(lastDoc))`, and `orderBy('timestamp', 'desc')` for notes; verify pages contain no duplicates or omissions, no prefix refetch, and legacy mode still overrides for baseline (`make e2e_test`).
- [ ] 3.2 Limit realtime listeners to the visible view and required data range, register queen-rearing subscriptions under `queen:<collection>` keys, with cleanup on navigation, sign-out, and account deletion; verify subscriptions are not duplicated and are released with `make e2e_test`.
- [ ] 3.3 Add tests for list rendering and query behavior at both specified load profiles; verify the UI does not fetch complete histories or collections when opening a list.
- [ ] 3.4 Replace per-emit `getCountFromServer` calls with `hiveCount`/`ulikCount` or `snapshot.size === pageSize` (Q4, Q6); verify a list emit performs zero aggregation reads.
- [ ] 3.5 Update order persistence to write only documents whose `order` actually changed (Q7); verify a 200-item reorder performs 1–3 writes instead of 200.
- [ ] 3.6 Replace the unbounded `jsLoadApiariesDetails`/`fetchChildrenForApiary` read in Todo and Performance views with aggregations or one page per view (Q2); verify the chosen exception path is recorded in the performance report.

## 4. Compare and document performance

- [ ] 4.1 Repeat baseline measurements on the same deterministic seed and environment after optimization; verify the report compares all required metrics and records any threshold exception.
- [ ] 4.2 Document the schema, benchmark method, emulator limitations, and safe migration `--dry-run` workflow; verify documented commands match the Make targets and no production migration is invoked.
- [ ] 4.3 Run `make test_openspec`, `make elm_test`, `make rules_test`, `make e2e_test`, and `make load_test`; verify all pass and no default `all_test` target runs the load suite.
