# Design

## Context

The queen-rearing module uses an Elm frontend with a Firebase backend. Series (batches) are stored as `RepeatingBatch` records with statuses: `Planned`, `InStarter`, `InFinisher`, `InIncubator`, `Completed`. Each batch has a `graftedAt` timestamp, `graftCount`, `acceptedCount`, `breedingFrameId`, colony assignments, free-text `notes`, and the structured combine references `combinedFrom` / `combinedInto`. The UI displays batches in `Views/QueenRearing.elm` with detail views and action buttons.

## Goals / Non-Goals

**Goals:**
- Add a combine (komasowanie) action for same-day series in starter/finisher stages
- Ask for the source series' accepted cell count in the combine popup
- Sum the target's recorded accepted cells with the source count from the form
- Transition the source series to Completed, release resources, and record `combinedInto`
- Record each combine in structured `combinedFrom` / `combinedInto` fields and render clickable series links
- Keep the user notes field independent from combine audit entries
- Support multiple sequential combine operations
- Persist all changes to Firebase atomically

**Non-Goals:**
- Combine across different graft dates
- Combine series in incubator or completed status
- Automatic combine suggestions
- Bulk combine of more than 2 series at once (sequential only)

## Decisions

### 1. Data Model Changes
**Decision**: Keep the existing `notes: String` field for user-authored notes. Use `CombineRef` records (`batchId`, `batchNumber`) in `combinedFrom : List CombineRef` on the target series and `combinedInto : Maybe CombineRef` on the source series.

**Rationale**: Structured references make the series number clickable and avoid duplicating combine records in free-text notes. The fields are already present in `Types/QueenRearing.elm` and are backward compatible (decoder defaults `combinedFrom` to `[]` and `combinedInto` to `Nothing`).

**Alternative**: Append plain text to `notes` and parse it in the UI - rejected because parsing free text is brittle and duplicates user notes.

### 2. Combine Eligibility Logic
**Decision**: Implement `eligibleCombineTargets` in `QueenRearing/Domain.elm` filtering batches by the same `graftedAt` day (first 10 characters), status `InStarter` or `InFinisher`, and a different batch ID.

**Rationale**: Centralizes business logic in the Domain module and reuses it for button visibility and validation.

### 3. Accepted Cell Count Calculation
**Decision**: Implement `calculateCombinedAcceptedCount : { a | acceptedCount : Maybe Int } -> Int -> Int` returning `Maybe.withDefault 0 target.acceptedCount + max 0 sourceAcceptedFromForm`. Set the target `acceptedCount` to this value and set `graftCount = max target.graftCount newAcceptedCount`.

**Rationale**: The user wants the accepted cell counts to be summed, not the frame capacity to be used as the result. Raising `graftCount` only when necessary preserves the existing invariant that `acceptedCount <= graftCount` and keeps later starter → finisher transitions valid.

### 4. State Transition
**Decision**: Source batch status → `Completed`, with `combinedInto` set to the target series reference. The target batch status stays unchanged; its `acceptedCount`, `graftCount`, and `combinedFrom` are updated.

**Rationale**: Matches the requirement that the source transitions as if its queens had emerged, while the target continues its workflow.

### 5. Resource Release
**Decision**: Reuse the existing colony release logic. When the source batch completes via combine, release its starter/finisher assignments and increment the starter `completedSeries` counter.

**Rationale**: Avoids duplicating occupancy and conflict logic and keeps the combined operation atomic.

### 6. UI: Combine Button and Popup
**Decision**: Place the "Skomasuj" button next to "Przenieś do finishera" in the **W_STARTERZE** transition controls. The popup lists eligible targets and asks for the source series' accepted cell count. The preview shows the resulting accepted count plus both audit records. The confirm button is available only when a target is selected, a breeding frame is assigned, and the accepted count is within `0..source.graftCount`.

**Rationale**: Matches the requested placement and gives the user enough information before confirming.

### 7. Firebase Persistence
**Decision**: A single transaction updates the source document (`status`, `combinedInto`) and the target document (`graftCount`, `acceptedCount`, `combinedFrom`). The `jsCombineBatches` port carries the new accepted count and both references.

**Rationale**: Atomic updates prevent partial state. The port payload contains only computed values, keeping persistence logic in `index.js`.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Concurrent combines on the same target could lose updates | Firebase transaction reads and writes both batches atomically |
| `acceptedCount` can exceed the physical frame capacity after combining | The user confirms the calculated count; the app intentionally allows combining more cells than one frame's nominal larvae capacity because physical cells from both frames are merged |
| User enters an invalid accepted count | Popup validation restricts the value to `0..source.graftCount` and disables confirm |
| User combines the wrong series | Popup shows source and target numbers and a preview of both audit records |
| Starter/finisher release timing | Reuse the existing release logic from the normal completion path |

## Migration Plan

1. Deploy Elm code that reads `combinedFrom` / `combinedInto` with defaults for existing batches.
2. Deploy the updated `jsCombineBatches` handler.
3. No data migration is needed: existing batches decode with an empty combine history.
4. Rollback: revert the Elm and `index.js` changes; older code ignores the new fields.

## Open Questions

None blocking. The source must be in **W_STARTERZE**; the target may be **W_STARTERZE** or **W_FINISHERZE**. The target does not need to share the source's breeding frame - combining across frames is the point.
