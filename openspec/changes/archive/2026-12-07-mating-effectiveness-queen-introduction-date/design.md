# Design

## Context

See proposal.md for motivation.

Current state:
- `UlikWeselny` type in `Types/Core.elm` tracks mating hive state, expected hatch/mating dates, but NOT the actual queen introduction date
- `Performance.elm` calculates mating success rate as `matedCount / ulikCount` based on current state only
- No time-based analysis of insemination effectiveness exists
- Firestore stores mating hive data with current fields

Constraints:
- Must maintain backward compatibility with existing mating hive data (no required migration)
- New field `queenIntroducedAt` should be optional
- Should integrate with existing Performance view and CSV export
- Must follow existing Elm patterns in the codebase

## Goals / Non-Goals

**Goals:**
- Add `queenIntroducedAt` field to `UlikWeselny` and `UlikQueen` types
- Implement time-based insemination effectiveness metrics in `Performance.elm`
- Extend Performance view with time-based analysis charts/tables
- Extend CSV export with new metrics
- Allow setting/editing introduction date in UlikDetail view

**Non-Goals:**
- Automatic calculation of introduction date from state history (manual entry only for now)
- Integration with queen-rearing batch data (separate capability)
- Predictive analytics or ML-based forecasting
- Real-time notifications based on introduction date

## Decisions

### 1. Field Placement: `UlikWeselny` vs `UlikQueen`

**Decision:** Add `queenIntroducedAt : Maybe String` to `UlikWeselny` (not `UlikQueen`)

**Rationale:** The introduction date is specific to a mating hive instance, not the queen itself. A queen can be moved between hives, and each introduction is a separate event. `UlikQueen` tracks queen identity (breed, line, marking), while `UlikWeselny` tracks the hive state and timeline.

**Alternative considered:** Add to `UlikQueen` - rejected because queen can be re-introduced to different hives.

### 2. Date Format: ISO 8601 String vs Custom Type

**Decision:** Use `Maybe String` with ISO 8601 format (YYYY-MM-DD)

**Rationale:** Consistent with existing date fields (`expectedHatchDate`, `expectedMatingDate`, `graftedAt` in queen-rearing). Elm's `String` type is already used throughout for dates. No need for custom type overhead.

### 3. Fallback Logic for Missing Introduction Date

**Decision:** When `queenIntroducedAt` is `Nothing`, exclude from time-based grouping but include in overall rate. For display purposes, show "brak danych" (no data).

**Rationale:** Avoids misleading calculations. Using `expectedHatchDate` or state transition date as fallback would be speculative and could skew metrics.

**Alternative considered:** Use `expectedHatchDate` as fallback - rejected due to accuracy concerns.

### 4. Time Bucket Boundaries

**Decision:** Use fixed buckets: 0-7, 7-14, 14-21, 21-30, 30+ days since introduction

**Rationale:** Aligns with beekeeping practice (typical mating window 7-21 days, 30-day deadline). Fixed buckets are simple to implement and understand.

**Alternative considered:** Configurable buckets - deferred as non-goal.

### 5. Performance Calculation Location

**Decision:** Extend `Performance.elm` with new functions `inseminationMetrics` and `apiaryInseminationMetrics`

**Rationale:** Keeps all performance logic in one module. Follows existing pattern of `seriesMetrics` and `apiaryMetrics`.

### 6. UI Integration in Performance View

**Decision:** Add new tab section "Analiza czasu unasienniania" (Insemination Time Analysis) in Performance view for mating apiaries tab

**Rationale:** Separates time-based analysis from current state-based overview. Minimal disruption to existing view.

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Incomplete data (many hives without introduction date) | Exclude from time-based metrics, show data completeness indicator |
| User confusion between expectedHatchDate and queenIntroducedAt | Clear labels, tooltips, and validation (introduction date ≤ expected hatch date) |
| Performance impact of new calculations | Calculations are O(n) on hive list, negligible for typical apiary sizes (<1000 hives) |
| Breaking CSV consumers | Append new columns at end, document as additive change |
| Firestore schema drift | New field is optional, existing documents read without error |

## Migration Plan

1. **Deploy types and decoders first**: Add `queenIntroducedAt` as `Maybe String` with `Decode.maybe` - existing documents decode successfully
2. **Deploy Performance calculations**: New functions handle `Nothing` gracefully
3. **Deploy UI changes**: Introduction date field in UlikDetail, new Performance tab section
4. **No data migration needed**: Field is optional, empty for existing hives
5. **Rollback**: Revert code changes; Firestore documents with new field are ignored by old code

## Open Questions

1. Should introduction date be set automatically when transitioning to state M? (Spec says prompt with default today - implementation detail)
2. Should we add a quick-set button "Ustaw na dzisiaj" in UlikDetail? (UI enhancement, can decide during implementation)
3. Integration with queen-rearing: when a queen from a completed batch is introduced to a mating hive, should we auto-link? (Out of scope for this change, but worth considering for future)