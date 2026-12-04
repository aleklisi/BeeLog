# Design

## Context

See `proposal.md` for motivation and `specs/todo-view-issues-navigation/spec.md` for the item rules and observable behavior. The application already has typed view navigation, mating-hive attention reasons, queen-rearing next-action logic, and date helpers that should be reused.

## Goals / Non-Goals

**Goals:**

- Keep issue generation as deterministic, testable domain logic separate from HTML rendering.
- Reuse existing data and rule helpers while keeping the To-Do list current as required collections load or change.
- Preserve correct navigation and return behavior across detail views.

**Non-Goals:**

- Persist To-Do items, add manual CRUD, or change existing attention thresholds.
- Add a new inspection timestamp field; version 1 uses the latest available note timestamp and may omit that rule when unavailable.

## Decisions

1. **Represent items with a stable domain type.** Use a `TodoItem` carrying a stable ID, severity, copy, target, optional local date, and action label. IDs derive from source kind and record identifiers, never translated titles or list positions, so they can support deduplication and stable rendering.
2. **Generate items in pure functions and index related data.** Put rules in a domain module that returns `List TodoItem`; use `Dict` indexes for cross-record joins instead of nested full-list filters. This keeps the rules independently testable and avoids quadratic joins.
3. **Reuse existing date and issue logic.** Use established date parsing/calendar helpers, `ulikAttentionReasons`, and `QueenRearing.Domain.nextAction`; do not recreate thresholds or compare local dates through UTC timestamps.
4. **Use a fixed display cap and show full urgent counts.** Sort and deduplicate all candidates first, compute the badge from the deduplicated critical/warning items, then cap visible rows at 200. This makes the badge independent of truncation and avoids an unbounded page.
5. **Keep the list generated and ephemeral.** Do not store tasks or completion state in Firestore. Resolved issues disappear when the view is recalculated.
6. **Mark return navigation only when leaving To-Do.** Store a return marker when an item opens a destination from To-Do and clear it after return or any unrelated navigation, preventing stale return behavior.
7. **Use the existing batch navigation identifier.** Confirm which string the current `QueenRearingBatchView` route consumes and pass that exact value; keep the To-Do target compatible with the existing route.

## Risks / Trade-offs

- **Note timestamps may not be available without additional reads** → Skip only the inspection rule when no cheap timestamp is available; continue generating other issue types.
- **Large datasets can produce many candidates** → Join using indexes and cap rendered rows after sorting, while preserving the full urgent count.
- **Stale return state can alter unrelated back navigation** → Clear the marker on every non-To-Do navigation and test direct detail entry.
- **Related specs may not reflect new navigation entry** → Keep implementation changes scoped to this capability and identify any follow-up spec synchronization during review.
