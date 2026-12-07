# Tasks

## 1. Data Model & Domain Logic

- [x] 1.1 Keep `notes: String` for user notes and use structured `combinedFrom : List CombineRef` / `combinedInto : Maybe CombineRef` in `Types/QueenRearing.elm`, with defaults for existing documents - verify: decoder handles missing fields, encoder includes fields
- [x] 1.2 Add `eligibleCombineTargets` function in `QueenRearing/Domain.elm` filtering by same graft date day, status InStarter/InFinisher, different ID - verify: unit tests cover all eligibility scenarios
- [x] 1.3 Add `calculateCombinedAcceptedCount` in `QueenRearing/Domain.elm` returning `target.acceptedCount + source accepted count from the form` - verify: unit tests for starter target, finisher target, accumulation, and negative clamping
- [x] 1.4 Remove combine note appenders; combine records are written to `combinedFrom` / `combinedInto` instead of the user notes field - verify: no combine text is appended to `notes`
- [x] 1.5 Add combine validation checking source status, target eligibility, same day, and frame assignment - verify: unit tests for valid/invalid combinations

## 2. Firebase Port & Persistence

- [x] 2.1 Update `jsCombineBatches` port in `Main.elm` to accept `newGraftCount`, `newAcceptedCount`, `newCombinedFrom`, and `newCombinedInto` - verify: port compiles and types match
- [x] 2.2 Update the combine handler in `frontend/src/index.js` to atomically update source `{ status, combinedInto }` and target `{ graftCount, acceptedCount, combinedFrom }` - verify: E2E state reflects both documents
- [x] 2.3 Confirm Firestore rules do not need changes because the existing batch update path is reused - verify: no new collection or field-specific rule required

## 3. UI: Combine Button & Popup

- [x] 3.1 Add `CombinePopupState` with `sourceBatchId`, `selectedTargetId`, and `acceptedCountInput` in `Types/Core.elm` - verify: type compiles
- [x] 3.2 Add `ShowCombinePopup`, `HideCombinePopup`, `SelectCombineTarget`, and `SetCombineAcceptedCount` messages - verify: message handling compiles
- [x] 3.3 In `Views/QueenRearing.elm`, place the "Skomasuj" button next to "Przenieś do finishera" in the **W_STARTERZE** detail section - verify: button appears only for eligible batches and only in the starter controls
- [x] 3.4 Implement the combine popup with target list, accepted-cell input for the source series, and preview of the summed accepted count - verify: popup opens, lists correct targets, shows validation
- [x] 3.5 Add a preview of both audit records ("Skomasowano z serią …" and "Skomasowano do serii …") before confirmation - verify: preview shows both series numbers
- [x] 3.6 Wire popup confirm to `CombineBatches` with source/target IDs - verify: message sent with correct IDs

## 4. Main.elm Message Handling

- [x] 4.1 Update `CombineBatches` handler to parse the accepted count, validate it, and calculate the new accepted/graft counts - verify: invalid input shows an error and keeps the popup
- [x] 4.2 Build `newCombinedFrom` / `newCombinedInto` references and pass them to the port - verify: target accumulates references, source records the target
- [x] 4.3 Release source batch resources (starter/finisher) and increment starter `completedSeries` on combine success - verify: colonies available, counter incremented

## 5. Clickable Combine Records in Detail View

- [x] 5.1 Render `combinedFrom` entries as "Skomasowano z serią {link}" in the series detail view - verify: number is clickable and navigates to the source series
- [x] 5.2 Render `combinedInto` as "Skomasowano do serii {link}" in the series detail view - verify: number is clickable and navigates to the target series
- [x] 5.3 Keep the notes textarea and save button for user notes only - verify: combine operations do not modify the notes field

## 6. Tests

- [x] 6.1 Update unit tests in `QueenRearingTest.elm` for `eligibleCombineTargets`, `calculateCombinedAcceptedCount`, and `validAcceptedCount` - verify: `make elm_test` passes
- [x] 6.2 Update the E2E combine workflow test to enter accepted cells, verify the sum, and verify clickable links in both directions - verify: `make e2e_test` passes
- [x] 6.3 Update the test fixtures for `notes`, `combinedFrom`, and `combinedInto` - verify: all Elm tests compile

## 7. Verification & Polish

- [x] 7.1 Run `make elm_test` and `make build` - verify: tests pass and the production build compiles
- [x] 7.2 Run the full test suite `make all_test` - verify: all tests pass
- [x] 7.3 Manual verification: create two same-day starter series, combine with an accepted count, verify the summed accepted count, clickable links in both series, source status, and resource release (covered automatically by the E2E combine workflow test; manual check still recommended before release)

## Workflow follow-up

- Archive the change after implementation and review are complete.
- Update CHANGELOG.md with the feature summary.
- Review README.md for needed updates.
