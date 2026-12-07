# Proposal

## Why

Beekeepers often establish multiple queen-rearing series (batches) on the same grafting day, each using a separate breeding frame with limited capacity (e.g., 5-10 queen cells per frame). When these series progress to the starter stage, the beekeeper may want to consolidate queen cells from multiple frames into fewer frames to optimize space in the starter and finisher. Currently, this requires manual tracking outside the system. This feature adds a native "Combine" (Skomasuj) workflow that merges queen cells from same-day series while preserving auditability through clickable series links.

## What Changes

- Add a "Skomasuj" (Combine) button next to "Przenieś do finishera" in the **W_STARTERZE** detail section when another series from the same graft day exists in **W_STARTERZE** or **W_FINISHERZE**
- Open a popup to select the target series and enter the number of accepted queen cells in the source series
- Set the target series `acceptedCount` to the sum of its recorded accepted cells and the count entered for the source series; raise `graftCount` only when the sum exceeds it
- The source series transitions to a terminal state equivalent to **ZAKONCZONA** (as if queens had already emerged)
- Record the relationship in structured `combinedFrom` / `combinedInto` fields and display clickable "Skomasowano z serią {NumerSerii}" / "Skomasowano do serii {NumerSerii}" links in the detail view
- Keep the notes field for user-authored notes only
- Support multiple combine operations (e.g., 4 frames × 5 cells → 1 frame of 20 cells)

## Decisions

1. **Combine record instead of a plain note.** The relationship is stored in `combinedFrom` on the target series and `combinedInto` on the source series. The detail view renders the series number as a clickable link that navigates to the referenced series. The free-text notes field is not modified by combine operations, preventing duplicates and keeping user notes separate (confirmed by the user on 2026-12-07).
2. **Sum accepted cell counts.** The target series keeps its recorded `acceptedCount` and adds the source count entered in the combine form. The new value is stored in `acceptedCount`; `graftCount` is raised only when the sum exceeds it so that existing transition validation still holds (confirmed by the user on 2026-12-07).

## Capabilities

### Modified Capabilities

- `queen-rearing`: Extend the batch workflow with a combine action that merges same-day series, transitions the source batch to completed, and maintains a clickable audit trail.

### New Capabilities

- `queen-rearing/combining`: Queen cell combining (komasowanie) workflow for same-day series in starter/finisher stages. Covers the combine action, accepted-count calculation, state transitions, and clickable audit trail.

## Impact

- **Types/Core.elm** and **Views/QueenRearing.elm**: Add the accepted-count input to the combine popup and render clickable combine links
- **Types/QueenRearing.elm**: Use existing `notes`, `combinedFrom`, and `combinedInto` fields; update encoder/decoder when needed
- **QueenRearing/Domain.elm**: Add combine eligibility, accepted-count calculation, and validation logic
- **Main.elm**: Add combine message handling and pass accepted count plus combine references through the port
- **index.js**: Update source and target batch documents atomically (`status`, `combinedInto`, `graftCount`, `acceptedCount`, `combinedFrom`)
- **Tests**: Update Elm unit tests and the Playwright combine workflow test
