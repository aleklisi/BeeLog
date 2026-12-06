# Tasks

## 1. Data Model & Domain Logic

- [ ] 1.1 Add `notes: String` field to `RepeatingBatch` in `Types/QueenRearing.elm` with default `""`, update `batchDecoder` and `batchEncoder` - verify: decoder handles missing field, encoder includes field
- [ ] 1.2 Add `eligibleCombineTargets` function in `QueenRearing/Domain.elm` filtering by same graft date day, status InStarter/InFinisher, different ID - verify: unit tests cover all eligibility scenarios
- [ ] 1.3 Add `calculateCombinedGraftCount` function in `QueenRearing/Domain.elm` returning `max frame.larvaeCount (source.graftCount + target.graftCount)` - verify: unit tests for capacity exceeded, within capacity, multiple combines
- [ ] 1.4 Add `appendCombineNote` function in `QueenRearing/Domain.elm` appending "Skomosaowano z serią {number}" with newline separator - verify: unit tests for empty notes, existing notes, multiple appends
- [ ] 1.5 Add combine validation function checking source status, target eligibility, frame assignment - verify: unit tests for valid/invalid combinations

## 2. Firebase Port & Persistence

- [ ] 2.1 Add `jsCombineBatches` port in `Main.elm` accepting sourceBatchId, targetBatchId, newGraftCount, newNotes - verify: port compiles, types match
- [ ] 2.2 Implement Firebase combine handler in `src/firebase/queenRearing.js` (or equivalent) performing atomic update of both batches - verify: integration test with Firebase emulator
- [ ] 2.3 Update Firestore security rules to allow `notes` field on batch documents - verify: rules deploy, test with unauthenticated access denied

## 3. UI: Combine Button & Popup

- [ ] 3.1 Add `CombinePopup` variant to `ViewState` in `Main.elm` with sourceBatchId and eligible targets - verify: type compiles
- [ ] 3.2 Add `ShowCombinePopup` and `HideCombinePopup` messages in `Main.elm` - verify: message handling compiles
- [ ] 3.3 In `Views/QueenRearing.elm`, add "Skomasuj" button in batch detail header when `eligibleCombineTargets` non-empty and status is InStarter - verify: button appears only for eligible batches
- [ ] 3.4 Implement combine popup UI in `Views/QueenRearing.elm` showing target series list with numbers, status, graftCount - verify: popup opens, lists correct targets, closes on cancel
- [ ] 3.5 Add confirmation step showing calculated new graftCount before confirm - verify: confirmation displays correct calculation
- [ ] 3.6 Wire popup confirm to `CombineBatches` message with source/target IDs - verify: message sent with correct IDs

## 4. Main.elm Message Handling

- [ ] 4.1 Add `CombineBatches` message handler in `Main.elm` calling `jsCombineBatches` port - verify: port called with correct parameters
- [ ] 4.2 Handle port response: update both batches in model (source→Completed, target graftCount+notes) - verify: model updates correctly, UI reflects changes
- [ ] 4.3 Handle port error: show error message, keep popup open - verify: error displayed, state unchanged
- [ ] 4.4 Release source batch resources (starter/finisher) and increment starter completedSeries on combine success - verify: colonies available, counter incremented

## 5. Notes Field in Detail View

- [ ] 5.1 Add notes display in batch detail view in `Views/QueenRearing.elm` - verify: notes visible when present
- [ ] 5.2 Add editable notes textarea with save button in detail view - verify: user can edit, save persists to model
- [ ] 5.3 Wire notes save to update batch in model and Firebase - verify: notes persist after reload

## 6. Tests

- [ ] 6.1 Add unit tests in `QueenRearingTest.elm` for `eligibleCombineTargets`, `calculateCombinedGraftCount`, `appendCombineNote` - verify: `make elm_test` passes
- [ ] 6.2 Add integration test in `QueenRearingTest.elm` for combine flow (mock port) - verify: test covers button→popup→confirm→model update
- [ ] 6.3 Add E2E test in `e2e/queen-rearing.spec.js` for combine workflow - verify: `make e2e_test` passes

## 7. Verification & Polish

- [ ] 7.1 Run full test suite: `make all_test` - verify: all tests pass
- [ ] 7.2 Run lint/typecheck: `make lint` (or equivalent) - verify: no errors
- [ ] 7.3 Manual verification: create 2 same-day series in starter, combine, verify graftCount, notes, source status, resource release - verify: all spec scenarios work

## Workflow follow-up

- Archive the change after implementation and review are complete.
- Update CHANGELOG.md with feature summary.
- Review README.md for any needed updates (likely not needed for internal feature).