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

- `ui-theme-colors`: clarify that view-specific apiary and hive navigation roles take precedence over the general secondary-navigation rule.

## Impact

- Affected UI: `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/HiveDetail.elm`, `Views/UlikDetail.elm`, shared button components and styles, plus labels where needed.
- Tests: button/component checks and focused E2E coverage, run through `make elm_test` and `make e2e_test`.
- Existing role and accessibility conventions in `apiary-views`, `hives`, `nfc-and-data`, `ui-theme-colors`, `commercial-hive-ordering`, and `ui-component-standards` remain the reference.

## Decisions

1. Use existing `Primary`, `Save`, `Secondary`, `Neutral`, `Destructive`, `Nfc`, and `Voice` roles for ordinary actions. Creation, rename, save, and navigation use the primary dark-green role; deletion uses destructive red; cancel uses secondary/neutral; NFC is blue and voice dictation is brown.
2. Keep mating-hive state-transition controls on their existing `MatingState` colors so they continue to match the timeline. This exception applies only to controls that change a mating-hive state; other actions in mating-hive details use the shared action roles.
3. Use the view-specific primary role for navigation from apiary and hive views, including commercial-hive and mating-hive details. The general secondary-navigation guidance remains the default for views without a more specific role requirement.
4. Keep commercial hive and korpus reordering neutral and keyboard accessible with Up/Down keys on the drag handle; do not show reorder arrow buttons.
5. Show text for an existing loading operation, expose its disabled state, and prevent repeat activation.

## Pytania i odpowiedzi

- **Role dla ulika weselnego:** stosujemy te same role co w ulu towarowym; akcje specyficzne używają `Primary`/`Secondary`, a kontrolki zmiany stanu zachowują role `MatingState` wymagane dla zgodności z osią czasu.
- **Dostępność zmiany kolejności:** pozostawiamy istniejące strzałki jako alternatywę klawiaturową i zapewniamy widoczny focus na uchwycie przeciągania.
- **Stan ładowania:** zmieniamy etykietę (np. „Zapisywanie…”), aby informacja była czytelna także bez animacji; blokujemy ponowne kliknięcie.
