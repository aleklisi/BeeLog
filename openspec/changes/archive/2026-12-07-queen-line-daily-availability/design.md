# Design

## Context

See `proposal.md` and the delta spec. Queen-rearing series already include stage dates, line/breed information through breeder queens, and count fields; the new table is a read-only subview of queen rearing.

## Goals / Non-Goals

**Goals:** derive per-day expected availability from existing series without changing stored data or top-level navigation.

**Non-Goals:** reserve/sell queens, track mortality, persist view filters, or introduce a canonical line registry.

## Decisions

- **Use the existing text label as the line key.** Group by `breed ++ " " ++ line`; a stable registry ID would require a data migration and is not justified for this read-only view.
- **Retain planned series without enough resource data.** Put them in a `(brak linii)` group so users can see missing assignments rather than silently losing planned work.
- **Keep view state session-only.** Range, multi-line filters, and expanded rows stay in the model and are discarded when leaving/reloading the view.
- **Make availability calculations pure domain helpers.** Reuse local date helpers and `model.currentDate`; use existing date fallbacks and precedence for `(N)`, `(UNC)`, and count without adding UTC conversions or Firestore writes.
- **Defer CSV until its shared export capability is available.** The availability view works without CSV; reveal an export action only when the queen-rearing CSV support is implemented and reusable.
- **Do not add a main-navigation entry.** Open from the queen-rearing header to keep it near its source data.

## Risks / Trade-offs

- **Text labels merge/split groups when renamed** → Show the source breed/line labels and accept this limitation until a stable line catalog is introduced.
- **Predicted emergence can be mistaken for confirmed stock** → Label values as estimates and show underlying series details on expansion.
- **Large series sets can slow aggregation** → Build lookup dictionaries by ID and test helper performance on representative data.
