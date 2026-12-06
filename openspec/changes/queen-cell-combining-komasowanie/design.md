# Design

## Context

The queen-rearing module uses Elm frontend with Firebase backend. Series (batches) are stored as `RepeatingBatch` records with statuses: `Planned`, `InStarter`, `InFinisher`, `InIncubator`, `Completed`. Each batch has a `graftedAt` timestamp, `graftCount`, `breedingFrameId` (referencing a `BreedingFrame` with `larvaeCount`), and colony assignments. The UI displays batches in `Views/QueenRearing.elm` with detail views and action buttons.

## Goals / Non-Goals

**Goals:**
- Add combine (komasowanie) action for same-day series in starter/finisher
- Calculate new graftCount as max(frame capacity, sum of both series)
- Transition source series to Completed, release resources
- Append audit note to target series notes field
- Support multiple sequential combine operations
- Persist all changes to Firebase

**Non-Goals:**
- Combine across different graft dates
- Combine series in incubator or completed status
- Automatic combine suggestions
- Bulk combine of more than 2 series at once (sequential only)

## Decisions

### 1. Data Model Changes
**Decision**: Add `notes: String` field to `RepeatingBatch` type in `Types/QueenRearing.elm`, default empty string.

**Rationale**: Notes are a simple string append-only log. No need for structured audit entries since the requirement is specifically "append text on each combine."

**Alternative**: Separate `CombineLog` collection - rejected as overkill for single-field append requirement.

### 2. Combine Eligibility Logic
**Decision**: Implement `eligibleCombineTargets : String -> List RepeatingBatch -> List RepeatingBatch` in `QueenRearing/Domain.elm` that filters batches by:
- Same `graftedAt` day (first 10 chars)
- Status `InStarter` or `InFinisher`
- Different batch ID

**Rationale**: Centralizes business logic in Domain, reusable for UI button visibility and validation.

### 3. Graft Count Calculation
**Decision**: Implement `calculateCombinedGraftCount : RepeatingBatch -> RepeatingBatch -> BreedingFrame -> Int` returning `max frame.larvaeCount (source.graftCount + target.graftCount)`.

**Rationale**: Frame capacity is the hard limit; sum of cells is what we're combining. Max ensures we don't exceed frame capacity while preserving all cells when possible.

### 4. State Transition
**Decision**: Source batch status → `Completed` directly. Target batch status unchanged, only `graftCount` and `notes` updated.

**Rationale**: Matches spec requirement "source transitions to state as if queens emerged." No intermediate state needed.

### 5. Resource Release
**Decision**: Reuse existing colony release logic from batch completion. When source batch completes via combine, call same release functions as normal completion.

**Rationale**: Avoids duplicating occupancy/conflict logic. Starter `completedSeries` counter increments naturally.

### 6. UI: Combine Popup
**Decision**: Add `CombinePopup` state in `Views/QueenRearing.elm` model with target batch list. Show as modal overlay on detail view.

**Rationale**: Consistent with existing detail view pattern. Popup returns selected target batch ID to `Main.elm` for processing.

### 7. Firebase Persistence
**Decision**: Single transaction updating both batches: source (status, completedSeries increment) and target (graftCount, notes). Use existing `jsStartRearingBatch`/`jsAssignRearingBatchResources` ports or add new `jsCombineBatches` port.

**Rationale**: Atomic update prevents partial state. New port keeps concerns separate.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Concurrent combines on same target could lose graftCount updates | Use Firebase transaction for target batch update |
| Notes field grows unbounded | Add reasonable length limit (e.g., 5000 chars) in UI validation |
| User combines wrong series | Confirmation dialog showing both series numbers and resulting graftCount |
| Frame capacity exceeded silently | UI shows calculated result before confirm; validation in Domain |
| Starter/finisher release timing | Reuse existing atomic release logic from normal completion path |

## Migration Plan

1. Deploy Elm code with new `notes` field (default "") - backward compatible with existing batches
2. Deploy Firebase security rules allowing `notes` field
3. No data migration needed - existing batches have empty notes
4. Rollback: revert Elm code, notes field ignored by old code

## Open Questions

- Should combine be allowed from `W_FINISHERZE` source (not just `W_STARTERZE`)? Spec says "series in starter" but also mentions "another series from same day in starter or moved to finisher today" as target. Clarified in spec: source must be in starter, target can be starter or finisher.
- Should target series need to have the same breeding frame? Spec doesn't require it; combining across frames is the point.