# Proposal

## Why

Beekeepers often establish multiple queen-rearing series (batches) on the same grafting day, each using a separate breeding frame with limited capacity (e.g., 5-10 queen cells per frame). When these series progress to the starter stage, the beekeeper may want to consolidate queen cells from multiple frames into fewer frames to optimize space in the starter and finisher. Currently, this requires manual tracking outside the system. This feature adds a native "Combine" (Skomasuj) workflow that merges queen cells from same-day series while preserving auditability through notes.

## What Changes

- Add a "Skomasuj" (Combine) button on series in **W_STARTERZE** status when another series from the same graft day exists in **W_STARTERZE** or **W_FINISHERZE**
- Open a popup to select the target series for combining
- The combined series receives `max(frame_capacity, sum_of_queen_cells_from_both_series)` queen cells (graftCount)
- The source series transitions to a terminal state equivalent to **ZAKONCZONA** (as if queens had already emerged)
- Add a "Notatka" (Note) field to series; append "Skomosaowano z serią {NumerSerii}" on each combine operation
- Support multiple combine operations (e.g., 4 frames × 5 cells → 1 frame of 20 cells, where frame capacity is 24)

## Capabilities

### Modified Capabilities

- `queen-rearing`: Extend the batch workflow with a combine action that merges graft counts from same-day series, transitions the source batch to completed, and maintains an audit trail in the new notes field.

### New Capabilities

- `queen-rearing/combining`: Queen cell combining (komasowanie) workflow for same-day series in starter/finisher stages. Covers the combine action, validation rules, state transitions, graft count calculation, and note audit trail.

## Impact

- **Types/QueenRearing.elm**: Add `notes` field to `RepeatingBatch`; update encoder/decoder
- **QueenRearing/Domain.elm**: Add combine validation logic, graft count calculation, state transition rules
- **Views/QueenRearing.elm**: Add "Skomasuj" button for eligible batches, combine popup UI, notes display/edit
- **Main.elm**: Add `CombineBatches` message and handler with Firebase persistence
- **Firestore**: Update batch documents with new `notes` field and modified `graftCount`/`status`
- **Tests**: Add unit tests for combine logic, integration tests for UI flow