# Tasks

## 1. Add settings and hive flags

- [ ] 1.1 Add `enableBreedingEvaluation` to `UserSettings`, its decoder with default `false`, the Elm model, the settings-save port, and the E2E settings state; verify default-off and persistence with `make elm_test` and `make e2e_test`.
- [ ] 1.2 Add the „Włącz ule w ocenie hodowlanej” toggle in Settings → Pasieczyska towarowe directly under the commercial toggle, including the disabled state and explanation when the commercial module is off, plus PL/EN translations; verify with `make e2e_test`.
- [ ] 1.3 Add `breedingEvaluationEnabled` to `Hive`, its decoder/mapping with default `false`, the hive update path, and the E2E hive state; verify persistence and default-off with `make elm_test` and `make e2e_test`.
- [ ] 1.4 Add the „Ul w ocenie” checkbox to the hive „Ustawienia” content, visible only when the global flag is on, with immediate persistence; verify visibility and saving with `make elm_test` and `make e2e_test`.

## 2. Build the evaluation section and form

- [ ] 2.1 Add the second collapsible „Przegląd do oceny” section under the hive settings section, visible only for flagged commercial hives, with accessible header and session-only expansion state; verify placement, collapse behavior, and dark theme with `make elm_test` and `make e2e_test`.
- [ ] 2.2 Implement the 23-question catalog in five sections plus date, overall score, recommendation, and notes, using typed controls, PL/EN labels, scale endpoint descriptions, and stable test ids; verify all fields render with `make elm_test` and `make e2e_test`.
- [ ] 2.3 Implement Q17 repeatable honey-flow rows with automatic total, Q20 mutually exclusive disease choices with optional „Inne” text, and paired Q9/Q16/Q19/Q21 inputs; verify with `make elm_test` and `make e2e_test`.
- [ ] 2.4 Implement form validation for required/non-future date, non-negative numbers, Q22 0–100, and paired Varroa result/method; verify inline errors and blocked saves with `make elm_test` and `make e2e_test`.
- [ ] 2.5 Implement the explicit save flow that formats the note, creates one normal note per save, clears the form on success, keeps data on failure, and does not autosave or persist a draft; verify note creation, reset, error handling, and no Firestore writes before save with `make elm_test` and `make e2e_test`.

## 3. Implement note formatting, parsing, and CSV

- [ ] 3.1 Implement the stable note formatter with the marker, metadata keys, all question keys, „—” for blanks, Q17 flow/total format, Q20 list and „Inne”, and final multiline `[UWAGI]`; verify exact output with `make elm_test`.
- [ ] 3.2 Implement a tolerant parser for review notes, including missing keys, date fallback to the note timestamp, and skipping notes without the marker; verify round-trip and malformed-note behavior with `make elm_test`.
- [ ] 3.3 Implement wide CSV generation with the required columns, inclusive date filtering, sorting, UTF-8 BOM, semicolon separator, CRLF, and field escaping consistent with existing CSV exports; verify with `make elm_test`.

## 4. Add per-hive and settings exports

- [ ] 4.1 Add the „Eksportuj dane z oceny” button in the expanded evaluation section and an accessible date-range dialog with defaults, validation, Escape handling, and focus return; verify with `make e2e_test`.
- [ ] 4.2 Implement the current-hive export by loading all notes for that hive, parsing review notes, filtering by review date with timestamp fallback, and downloading the CSV; verify current-hive scope and empty-range messaging with `make elm_test` and `make e2e_test`.
- [ ] 4.3 Add the settings-level „Eksportuj dane z oceny” button under the global toggle, enabled only when the global flag is on, and implement export across all the user's commercial hives with `breedingEvaluationEnabled == true`; verify flagged-only scope, all-apiary coverage, and empty-range messaging with `make elm_test` and `make e2e_test`.
- [ ] 4.4 Add the on-demand fetch ports and E2E fixtures for commercial apiaries, flagged hives, and notes; verify no new Firestore collection, index, or rule is required with `make rules_test`.

## 5. Verify behavior and documentation

- [ ] 5.1 Add Elm tests for decoders, validation, formatter, parser, date filtering, CSV escaping, and export scope; add E2E tests for default-off flags, section lifecycle, form save, per-hive export, settings export, disable/enable preservation, dark theme, and keyboard access; verify with `make elm_test` and `make e2e_test`.
- [ ] 5.2 Confirm existing Firestore rules still deny unauthorized reads/writes for flags and notes and add rules coverage if the current matrix lacks it; verify with `make rules_test`.
- [ ] 5.3 Run `make test_openspec`, then `make elm_test`, `make e2e_test`, and `make rules_test`; resolve all failures before marking the change complete.
- [ ] 5.4 Review `README.md` against the implemented behavior and update only user-visible descriptions, and append a `CHANGELOG.md` entry when implementation is complete.
