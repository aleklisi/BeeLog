# Proposal

## Why

In commercial apiary and hive views, buttons with different effects can look alike or use inconsistent local colors. Consistent existing button roles will help beekeepers distinguish routine, destructive, NFC, voice, and reorder actions, especially on mobile and in dark mode.

## What Changes

- Apply existing button roles consistently in apiary lists, commercial hive lists, hive and mating-hive details, and their related dialogs.
- Use primary/save roles for create, rename, save, and navigation; destructive for deletion; secondary/neutral for cancel; NFC and voice roles for their respective actions.
- Keep reorder controls neutral and visibly identifiable with a drag handle, focus ring, and grab cursor; preserve keyboard reorder controls where available.
- Make disabled/loading states clear and prevent duplicate activation while preserving readable labels and accessibility attributes.
- Verify role mapping, cancellation, focus, and loading behavior in the supported themes.

## Capabilities

### New Capabilities

- `commercial-hives-button-colors`: Consistent semantic button roles and interaction states in commercial apiary and hive views.

### Modified Capabilities

None.

## Impact

- Affected UI: `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/HiveDetail.elm`, `Views/UlikDetail.elm`, shared button components and styles, plus labels where needed.
- Tests: button/component checks and focused E2E coverage, run through `make elm_test` and `make e2e_test`.
- Existing role and accessibility conventions in `apiary-views`, `hives`, `nfc-and-data`, `ui-theme-colors`, `commercial-hive-ordering`, and `ui-component-standards` remain the reference.

## Pytania i odpowiedzi

- **Role dla ulika weselnego:** stosujemy te same role co w ulu towarowym; akcje specyficzne używają `Primary`/`Secondary`.
- **Dostępność zmiany kolejności:** pozostawiamy istniejące strzałki jako alternatywę klawiaturową i zapewniamy widoczny focus na uchwycie przeciągania.
- **Stan ładowania:** zmieniamy etykietę (np. „Zapisywanie…”), aby informacja była czytelna także bez animacji; blokujemy ponowne kliknięcie.
