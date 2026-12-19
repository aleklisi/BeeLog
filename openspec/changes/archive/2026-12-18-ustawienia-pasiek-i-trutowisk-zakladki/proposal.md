# Proposal: Settings tabs and a Zbor placeholder in commercial apiaries and mating apiaries

## Why

Apiary settings are currently hidden behind a pencil icon on the apiary list, and the mating-hive rename is a separate pencil on each mating-hive card. Users must leave the apiary view to change basic settings, and the pencil controls are compact and easy to miss. The app already uses tabbed subviews for commercial apiaries and hive cards; moving these actions into a dedicated Settings tab makes the flow consistent and gives the commercial apiary a place for a reserved Zbor tab.

## What Changes

- Add a tab bar to the commercial apiary view with the existing tabs plus **Settings** and **Zbor** (placeholder). Settings contains the entire current apiary edit dialog: name, varroa method, pollen-trapping toggle with emptying intervals, NFC link/copy/write actions, and Cancel/Save.
- Add a tab bar to the mating apiary view with **Uliki** (existing list, default) and **Settings** only. Settings contains the apiary name, NFC link/copy/write actions, and a list of mating hives with a rename action that replaces the pencil on each hive card.
- Remove the pencil icons for apiary editing and mating-hive renaming. Keep delete, drag/move, add, alerts, and all other actions unchanged.
- Make the Zbor tab a non-functional placeholder with a translated "coming soon" message; no form, data, loading, or writes. It is independent of pollen trapping and varroa monitoring.
- Keep tab state and any settings draft session-only; switching tabs must not write to Firestore or localStorage. Reopening an apiary/mating apiary resets to the Uliki/Ule tab.
- Preserve existing validation and save behavior: interval fields appear only when pollen trapping is enabled and must be integers ≥ 1; when disabled, saved intervals remain unchanged. Saving uses the existing apiary update path; renaming a mating hive uses the existing rename path.
- No new data fields, collections, indexes, migrations, or Firestore rules. The commercial hive detail, mating hive details, and other views are unchanged.

## Capabilities

### New Capabilities
- `ustawienia-pasiek-i-trutowisk-zakladki`: tabbed Settings for commercial apiaries (with the Zbor placeholder) and mating apiaries (name/NFC plus hive renaming), and removal of the corresponding pencil actions.

### Modified Capabilities
- None. Existing spec requirements are not changed; this change adds a new capability and removes two specific UI controls.

## Impact

- `frontend/src/Views/PasieczyskoTowarowe.elm`, `frontend/src/Views/Trutowisko.elm`, `frontend/src/Views/ApiaryList.elm`: tab bars, settings/placeholder content, pencil removal.
- `frontend/src/Types/Core.elm`, `frontend/src/Update/Varroa.elm` or equivalent handlers, `frontend/src/Navigation.elm`, `frontend/src/Model`/state: new subview variants, session-only switching, and reset to the default tab.
- Existing update paths and ports: `SubmitUpdateApiary`/`jsUpdateApiary` for apiary settings, existing rename handler for mating hives. No Firestore rules or index changes.
- i18n modules for new tab/placeholder labels in PL/EN.
- Tests: Elm and E2E for tab order/visibility, default/reset tab state, settings save/cancel, interval behavior, Zbor placeholder with no writes, mating settings/rename, and absence of pencil buttons.

## Decisions

1. **Scope and views (1A):** New tabs in the commercial apiary view and the mating apiary view. Commercial apiary gets Settings and Zbor; mating apiary gets Settings only. Default tab remains Ule/Uliki.
2. **Zbor placeholder (2A):** Zbor has no data, form, or writes; it shows a translated "coming soon" message and is independent of pollen trapping and varroa monitoring. PL label "Zbor", EN label "Harvest" (cosmetic; easy to change).
3. **Entire apiary edit dialog (3A):** Settings contains the full current dialog: name, varroa method, pollen-trapping toggle with intervals, NFC link/copy/write, Cancel/Save. Mating apiary Settings has no varroa/pollen sections; it has name/NFC plus the mating-hive list and rename action.
4. **Remove pencils (4A):** Remove the apiary-edit pencil from the apiary list and the mating-hive rename pencil from the mating-hive card. Rename is reachable from the mating apiary Settings tab. Delete, drag/move, add, and alerts remain unchanged.
5. **Session state and draft (5A):** Active tab and settings draft are session-only; switching tabs writes nothing; Cancel discards the draft; reopening the view resets to Ule/Uliki and clears the draft.
6. **Tab order (6A):** Commercial: Ule, Monitorowanie warrozy*, Poławianie pyłku*, Settings, Zbor (*conditional). Mating: Ule, Settings.
7. **Validation and saving (7A):** Preserve existing modal behavior: intervals ≥ 1 and required only when pollen trapping is enabled; when disabled, saved intervals remain and are not validated. Saving uses existing update paths; no new validation rules.

## Notes
The Grill me review is recorded in `notes_and_questions.md`; all blocking questions are resolved. See `design.md` for architecture, data/security impact, edge cases, and test strategy.