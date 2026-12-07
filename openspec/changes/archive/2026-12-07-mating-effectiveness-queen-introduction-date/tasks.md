# Tasks

## 1. Data Model & Decoders

- [x] 1.1 Add `queenIntroducedAt : Maybe String` field to `UlikWeselny` type in `frontend/src/Types/Core.elm` and verify Elm compiles
- [ ] 1.2 Add `queenIntroducedAt : Maybe String` field to `UlikQueen` type in `frontend/src/Types/Core.elm` and verify Elm compiles (omitted per `design.md` Decision 1: field belongs on `UlikWeselny`, not `UlikQueen`)
- [x] 1.3 Update `decodeUliki` decoder in `frontend/src/Types/Decoders.elm` to handle new field with `Decode.maybe` and verify existing documents decode
- [x] 1.4 Update `encodeUlikFields` in `frontend/src/Main.elm` to include new field in Firestore writes and verify encoding works

## 2. Performance Metrics Calculation

- [x] 2.1 Add `inseminationMetrics` function in `frontend/src/Performance.elm` that calculates time-based insemination success rates by introduction date buckets and verify with unit tests
- [x] 2.2 Add `apiaryInseminationMetrics` function in `frontend/src/Performance.elm` for per-apiary time-based metrics and verify with unit tests
- [x] 2.3 Add helper functions: `daysSinceIntroduction`, `bucketForDays`, `filterByIntroductionDate` in `frontend/src/Performance.elm` and verify with unit tests
- [x] 2.4 Update `seriesMetrics`/`apiaryMetrics` types if needed to include new metrics or keep separate and verify type safety

## 3. Performance View UI

- [x] 3.1 Add new tab section "Analiza czasu unasienniania" in `frontend/src/Views/Performance.elm` for mating apiaries tab and verify rendering
- [x] 3.2 Implement time-based success rate table/chart component showing buckets (0-7, 7-14, 14-21, 21-30, 30+) and verify with test data
- [x] 3.3 Implement average time to insemination display and verify calculation
- [x] 3.4 Implement insemination distribution visualization (bar chart or table) and verify rendering
- [x] 3.5 Add data completeness indicator for hives without introduction date and verify display

## 4. Ulik Detail View - Introduction Date Field

- [x] 4.1 Add queen introduction date input field in `frontend/src/Views/UlikDetail.elm` with date picker and verify UI
- [x] 4.2 Add validation: date not in future, not before hive creation (if known) and verify validation messages
- [x] 4.3 Add "Ustaw na dzisiaj" quick-set button and verify functionality
- [x] 4.4 Integrate with state transition to M: prompt for introduction date when transitioning to Z matecznikiem and verify flow
- [x] 4.5 Add field to history log when introduction date is set/changed and verify history entry

## 5. CSV Export Enhancement

- [x] 5.1 Extend `exportApiaries` in `frontend/src/Performance.elm` to include introduction date columns and verify CSV output
- [x] 5.2 Add summary rows with time-based success rates in CSV export and verify CSV structure
- [x] 5.3 Ensure new columns are appended at end (non-breaking) and verify existing consumers unaffected

## 6. Main Message Handlers

- [x] 6.1 Add `UpdateUlikQueenIntroducedAt` message in `frontend/src/Types/Core.elm` and handler in `frontend/src/Main.elm` and verify state update
- [x] 6.2 Ensure handler updates Firestore via existing port mechanism and verify persistence

## 7. Tests

- [x] 7.1 Add unit tests for new Performance functions in `frontend/tests/PerformanceTest.elm` and verify `make elm_test` passes
- [x] 7.2 Add decoder tests for new field in `frontend/tests/DecoderTest.elm` (or similar) and verify `make elm_test` passes
- [x] 7.3 Add E2E test for introduction date workflow in mating hive detail and verify `make e2e_test` passes
- [x] 7.4 Add E2E test for Performance view time-based analysis and verify `make e2e_test` passes

## 8. Integration Verification

- [x] 8.1 Run full test suite (`make all_test`) and verify all pass
- [x] 8.2 Verify manual workflow: create mating hive, set introduction date, transition through states, check Performance view
- [x] 8.3 Verify CSV export opens correctly in spreadsheet application
- [x] 8.4 Verify backward compatibility: existing mating hives without introduction date work correctly

## Workflow follow-up

- Archive the change after implementation and review are complete.
- Update CHANGELOG.md with summary of changes.
- Review README.md for any needed updates.