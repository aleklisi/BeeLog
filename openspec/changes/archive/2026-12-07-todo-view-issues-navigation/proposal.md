# Proposal

## Why

Beekeepers currently need to search several apiary and queen-rearing views to find overdue actions and missing information. A generated To-Do view will collect those signals in one place and take the user directly to the affected hive, mating hive, apiary, or breeding batch.

## What Changes

- Add a To-Do view whose items are generated from existing hive, mating-hive, and queen-rearing data; version 1 has no manual task creation or completion state.
- Generate stable items with severity, explanation, optional due date, and navigation target; sort and group them, deduplicate them, and cap the display at 200.
- Add an always-visible authenticated menu entry with a badge for critical and warning items.
- Support navigation to the relevant detail view and a return path to To-Do.
- Provide empty/loading states, translations, dark theme styling, and keyboard and touch support.
- Reuse existing mating-hive attention rules and queen-rearing next-action calculations without changing their thresholds.

## Capabilities

### New Capabilities

- `todo-view-issues-navigation`: Generated issue list, severity and ordering, menu count, and navigation between To-Do and the affected records.

### Modified Capabilities

None.

## Impact

- Elm model/domain and UI: To-Do item types and rules, application data loading, main navigation, To-Do view, and translations.
- Tests: focused Elm rule tests and E2E navigation/accessibility coverage, run through `make elm_test` and `make e2e_test`.
- Existing queen-rearing and mating-hive rule behavior remains unchanged; no manual task persistence or Firestore schema is introduced.

## Pytania i odpowiedzi

- **Znacznik inspekcji:** wersja 1 opiera się wyłącznie na najnowszym znaczniku notatki; nie dodajemy `lastInspectionAt`. Gdy notatek nie ma albo znacznika nie da się tanio pobrać, pomijamy tylko tę regułę.
- **Pozycje informacyjne:** są widoczne od razu; filtr lub zwijanie to ewentualna późniejsza iteracja.
- **Limit:** stały limit 200 pozycji, a nie ustawienie użytkownika.
- **Identyfikator serii:** przekazujemy dokładnie tę wartość stringową, której używa istniejąca trasa do `QueenRearingBatchView`; potwierdzamy ją w kodzie przed podłączeniem nawigacji.
