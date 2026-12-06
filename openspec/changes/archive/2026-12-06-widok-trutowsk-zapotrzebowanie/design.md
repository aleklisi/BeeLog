# Design

## Context

The project uses Elm for the frontend with a Firebase/Firestore backend. The trutowsk (mating hive) view is part of the queen-rearing module. The existing collapsible-hive-settings capability already provides a collapsible "Ustawienia" section pattern in hive and ulik views. The trutowsk view currently displays mating nuclei (uliki weselne) but without specific sorting by queen emergence date.

## Goals / Non-Goals

**Goals:**
- Add a new collapsible "Zapotrzebowanie" section to the trutowsk view following the existing collapsible section pattern
- Implement queen demand calculation with three inputs: required queen count, optional queen line filter, optional grouping by mating hives
- Sort uliki weselne by queen emergence date (oldest first) in the trutowsk view
- Reuse existing UI components and styling (green collapsible header style, accessibility patterns)

**Non-Goals:**
- Backend API changes - all calculations are client-side
- Persisting the collapsible state (session-only like existing sections)
- Changing the data model for uliki weselne or trutowsk
- Adding new Firestore indexes or queries

## Decisions

### 1. Collapsible Section Implementation
**Decision**: Reuse the existing collapsible section component/pattern from `collapsible-hive-settings` capability.

**Rationale**: The project already has a well-tested pattern for collapsible sections with green styling, chevron indicator, keyboard accessibility (aria-expanded), and session-only state. Creating a new component would duplicate code and risk inconsistency.

**Alternatives considered**:
- Create a new generic collapsible component: Rejected - adds unnecessary abstraction for only two use cases
- Copy-paste the existing implementation: Rejected - violates DRY, harder to maintain

### 2. Demand Calculation Logic
**Decision**: Implement demand calculation as a pure Elm function in the trutowsk view module.

**Rationale**: The calculation is deterministic based on user inputs and existing data (uliki weselne with their queen lines and mating hive associations). No backend call needed. Pure function is testable and fast.

**Alternatives considered**:
- Backend cloud function: Rejected - adds latency, complexity, and cost for simple client-side math
- Firestore aggregation query: Rejected - not needed for this use case, data already in memory

### 3. Queen Line Filtering
**Decision**: Filter by exact string match on the queen line field (linia matek) in uliki weselne data.

**Rationale**: Queen lines are free-text fields in the existing data model. Exact match is simple and predictable. Can be enhanced later with autocomplete if needed.

**Alternatives considered**:
- Partial/fuzzy matching: Rejected - adds complexity without clear user need
- Dropdown with existing lines: Rejected - requires fetching distinct values, overkill for MVP

### 4. Grouping by Mating Hives
**Decision**: Group results by trutowisko (mating hive) when checkbox is checked, showing demand per hive.

**Rationale**: Beekeepers often manage multiple mating hives and need to see demand distribution. Grouping uses existing trutowisko association on uliki weselne.

**Alternatives considered**:
- Group by apiary: Rejected - trutowisko is more granular and relevant for mating operations
- No grouping option: Rejected - user explicitly requested this feature

### 5. Uliki Weselne Sorting
**Decision**: Sort uliki weselne list by `queenEmergenceDate` (dzień wygryzienia matki) ascending in the view model before rendering.

**Rationale**: Simple client-side sort on existing field. Handles missing dates by placing them last (consistent with "oldest first" semantics).

**Alternatives considered**:
- Sort in Firestore query: Rejected - would require composite index, data already loaded in memory
- Sort by creation date as fallback: Rejected - queen emergence date is the domain-relevant field

### 6. State Management
**Decision**: Keep collapsible state in local component state (Elm model), not persisted.

**Rationale**: Consistent with `collapsible-hive-settings` requirement: "Stan rozwinięcia... SHALL be sesyjny i SHALL NOT be zapisywany w Firestore ani localStorage."

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Demand calculation logic may need to evolve (e.g., different formulas per queen type) | Keep calculation in a separate pure module with clear interface; easy to extend |
| Queen line free-text input may have typos/inconsistent values | Add validation feedback; consider autocomplete in future iteration |
| Large number of uliki weselne could slow rendering | Virtualize list if needed; current counts are small (dozens per trutowsk) |
| Sorting by missing dates places them at end - may confuse users | Add visual indicator for nuclei without emergence date; document in UI |
| Collapsible section adds to vertical space in trutowsk view | Default to collapsed; users expand only when needed |

## Migration Plan

1. Add new collapsible section component to trutowsk view (reuse existing pattern)
2. Implement demand calculation pure functions with unit tests
3. Add sorting logic to uliki weselne list in view model
4. Integrate UI inputs and wire up search action
5. Add integration tests for the new section
6. Deploy - no data migration needed (no schema changes)

## Open Questions

- Should the demand calculation consider only active uliki weselne or all? (Spec says "wyszukać zapotrzebowanie" - implies all, but could clarify)
- What exactly does "zapotrzebowanie" calculate - number of additional queens needed beyond current? (Spec doesn't define the formula; needs product clarification)
- Should the grouping show totals per group? (Likely yes, but not specified)