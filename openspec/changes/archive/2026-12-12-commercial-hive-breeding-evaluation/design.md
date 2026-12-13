# Design: Ocena hodowlana uli towarowych

## Context

See `proposal.md` and `specs/commercial-hive-breeding-evaluation/spec.md`. BeeLog already stores commercial hives in `hives/{hiveId}`, notes in `hives/{hiveId}/notes`, and user settings in `users/{uid}`. The hive detail view already has one collapsible „Ustawienia” section, and Settings has an independently collapsible „Pasieczyska towarowe” section. CSV export already uses `jsDownloadCsv` with UTF-8 BOM, semicolon separators, CRLF, and quoted fields.

The feature must remain opt-in, must not introduce a new Firestore collection, and must make the saved review visible in the existing notes list. The main design challenge is therefore not storage but a stable, human-readable note format that can be parsed reliably for CSV export.

## Goals / Non-Goals

**Goals:**

- Add a global opt-in and a per-hive opt-in that are both off by default.
- Provide a guided 23-question form in five sections plus metadata.
- Save one normal note per completed review, with a deterministic key-based format.
- Export the current hive or all hives currently marked „Ul w ocenie” to a date-ranged CSV.
- Keep the UI bilingual, dark-mode compatible, keyboard accessible, and consistent with existing collapsible sections and settings.

**Non-Goals:**

- A separate evaluation collection, evaluation documents, or hidden technical fields on notes.
- Loading a previous review back into the form for editing.
- Automatic scores, rankings, charts, recommendations, or cross-hive analytics inside the app.
- Mating-hive evaluation, public sharing of evaluations, Cloud Functions, or new Firestore rules/indexes.
- Offline drafts or automatic saving of partially filled forms.

## Decisions

### Data model

- `UserSettings` gains `enableBreedingEvaluation : Bool`, default `False`. Decode a missing field as `False`. Persist it through the existing user-settings port to `users/{uid}`.
- `Hive` gains `breedingEvaluationEnabled : Bool`, default `False`. Map a missing field as `False`. Persist it through the existing hive update path as a boolean.
- Notes remain unchanged structurally: `text`, `authorId`, `authorEmail`, `apiaryId`, `adminId`, `timestamp`. No new fields are required by the feature.
- The form draft lives only in the Elm `Model`. It is not written to Firestore or `localStorage` before an explicit save. Toggling sections does not clear it; navigating to another hive resets it.

### Visibility and lifecycle

- The global toggle appears directly under „Włącz Pasieczyska Towarowe”. If the commercial module is disabled, the evaluation toggle is disabled and explains that the commercial module must be enabled first.
- The per-hive checkbox „Ul w ocenie” is rendered in the hive „Ustawienia” content only when the global flag is on. The checkbox writes immediately.
- When the per-hive flag is on, a second collapsible section „Przegląd do oceny” is rendered **after** the whole „Ustawienia” section, not inside it. It remains visible when „Ustawienia” is collapsed.
- Turning off the global or per-hive flag only hides UI. It never deletes notes or resets flags.
- The evaluation section is collapsed by default and uses session-only expansion state (`expandedHiveSections` with a distinct key such as `"evaluation"`). It resets when the user opens a different hive.

### Form and validation

- The exact question catalog and answer types are defined in the spec. The form uses:
  - integer number inputs for frame/frame-count questions,
  - 1–5 scale controls for qualitative questions,
  - single-choice selects for enumerated answers,
  - yes/no controls,
  - a repeatable honey-flow list for Q17 with a computed total,
  - checkboxes for Q20 with „Brak” mutually exclusive,
  - paired inputs for Q9, Q16, Q19 and Q21.
- Date is the only required field. It defaults to the current date, must be a valid `YYYY-MM-DD` date, and cannot be in the future.
- All other questions may be unanswered. Unanswered values are rendered as „—” in the note.
- Numeric fields reject negative values; Q22 is limited to 0–100; Q21 requires a method when a result is provided and vice versa.
- Q20 „Brak” cannot be combined with a disease option. Selecting a disease clears „Brak”; selecting „Brak” clears diseases.
- Q17 rows require a non-empty flow name and a non-negative mass; empty rows are ignored. The total is computed, not user-entered.
- Validation errors are shown inline next to the relevant field, in the current UI language.

### Saving

- „Zapisz przegląd” is disabled only while a save is in progress. It is not disabled for unanswered optional questions.
- On success, the app:
  1. formats the note body using the stable format,
  2. creates one note through the existing `jsSaveNote` flow with the current user as author,
  3. clears the form and resets the review date to today,
  4. keeps the evaluation section open,
  5. shows a success message and lets the normal notes list show the new note.
- On failure, the form keeps all entered values and shows an error.
- Each save is a new note. There is no update-in-place and no load-previous-review flow. Users can edit or delete the resulting note with existing note controls.
- The note body is plain text and uses the existing `white-space: pre-wrap` rendering.

### Note format (export contract)

The note body starts with a fixed marker and then uses one line per key. Section headings are plain text and are ignored by the parser.

```text
[BeeLog ocena hodowlana v1]
[DATA] Data przeglądu: 2026-05-05
[OCENA] Ocena ogólna (1–5): 4
[REKOMENDACJA] Rekomendacja: Obserwować

1. Czerwienie i dynamika rozwoju rodziny
[Q1] Ile ramek czerwiu krytego znajduje się w gnieździe?: 6
[Q2] Ile ramek czerwiu otwartego (jajeczek i larw) jest w gnieździe?: 3
...
[UWAGI] Uwagi: Rodzina spokojna, dobra zimowlka.
```

- Keys are stable across languages: `[DATA]`, `[OCENA]`, `[REKOMENDACJA]`, `[Q1]`–`[Q23]`, plus `[Q9a]`, `[Q9b]`, `[Q16a]`, `[Q16b]`, `[Q17]`, `[Q17T]`, `[Q19a]`, `[Q19b]`, `[Q20I]`, `[Q21a]`, `[Q21b]`, `[UWAGI]`.
- Labels after the key are localized and human-readable; parsers must not depend on them.
- The value is the text after the first `": "` following the key, or the trimmed remainder after `]` when no separator exists.
- `[Q17]` stores the flow list as `rzepak: 12 kg; akacja: 8 kg` or „—”. `[Q17T]` stores the numeric total with the unit in the CSV layer.
- `[Q20]` stores comma-separated selected options. `[Q20I]` stores optional „Inne” text.
- `[UWAGI]` is the last key; its value may contain newlines and is everything after the key line.
- Unanswered keys are still present with „—”, so every review note has the same key set.

### Parsing and CSV generation

- A pure Elm module parses note text into a review record. It ignores notes without the marker, ignores lines without a recognized key, and treats missing keys as empty.
- The review date comes from `[DATA]`. If it is missing or invalid, the parser falls back to the note's `timestampDate`. Notes with neither date are skipped.
- The date filter is inclusive: `from <= reviewDate <= to`. `from` and `to` must be valid dates and `from <= to`; the modal defaults to January 1 of the current year through today.
- CSV generation is a pure function and is covered by `make elm_test`. It follows the existing `QueenRearing.Csv` conventions: UTF-8 BOM, `;` separator, CRLF line endings, and quoting when a field contains `;`, `"`, CR, or LF.
- CSV is wide: one review note per row. Columns: review date, note save date, apiary id, apiary name, hive id, hive name, note id, author, Q1–Q23 (with expanded subfields), overall score, recommendation, notes. Q17 contributes a flow-list column and a total column.
- Rows are sorted by review date ascending, then apiary name and hive name.
- File names contain the export scope and date range, for example `beelog-ocena-hodowlana-<hiveId>-2026-01-01-2026-12-10.csv` and `beelog-ocena-hodowlana-wszystkie-ule-2026-01-01-2026-12-10.csv`.

### Export scopes and data access

- **Current hive:** the export button lives in the expanded evaluation section. It fetches all notes for that hive (not only the currently loaded notes page), parses review notes, filters them, and downloads the CSV.
- **All hives in evaluation (Settings):** the button lives under the global toggle. It fetches the user's commercial apiaries, their commercial hives with `breedingEvaluationEnabled == true`, and the notes of those hives. It does not include hives whose flag is currently off. It is disabled when the global flag is off.
- Both exports read on demand; no background listener or precomputation is added. The global export is intentionally explicit and may cost multiple reads, which is acceptable because it is user-initiated and bounded by the user's own data.
- If no review notes fall in the range, the UI shows an inline message and does not download an empty file.
- Existing Firestore rules remain authoritative. No new collection or public surface is created. In the current owner-only rules, both exports operate on the signed-in owner's apiaries, hives and notes.

### UI and accessibility

- Both toggles, the evaluation header, the export buttons and the modal use existing component/action classes and support light and dark themes.
- The evaluation header is a button with `aria-expanded`, `aria-controls`, keyboard activation, and at least a 44 px activation area.
- The export modal uses `role="dialog"`, an accessible title, initial focus on the first date field, Escape to cancel, and focus return to the invoking button.
- All labels, options, validation messages and CSV headers are localized in Polish and English.
- Stable test ids: `breeding-evaluation-toggle`, `breeding-evaluation-export`, `hive-breeding-evaluation-toggle`, `hive-evaluation-section`, `hive-evaluation-export`, `evaluation-export-dialog`, `evaluation-export-from`, `evaluation-export-to`, `evaluation-export-confirm`.

## Risks / Trade-offs

- **Notes are editable, so the export contract can be broken by manual edits.** Mitigation: a fixed marker and stable keys; the parser ignores unknown lines and emits blanks for missing keys. The UI tells users that the note is a normal note and can be edited.
- **Loading all notes for a hive can be expensive for very chatty hives.** Mitigation: export is explicit, per-hive, and date-ranged in the output; the spec accepts the read cost. A future change can add pagination or a dedicated export index if needed.
- **Global export can fetch many hives and notes.** Mitigation: it only includes hives currently marked „Ul w ocenie”, runs only on user action, and shows progress/empty states. No background sync is added.
- **„Only a note” means no structured history view.** Mitigation: the normal notes list is the history; the note format keeps reviews comparable and exportable. A future structured evaluation collection is explicitly out of scope.
- **Default-off flags can hide existing data after an upgrade.** Mitigation: no data is deleted; flags are preserved when toggled off, and re-enabling restores visibility.

## Testing Strategy

- `make elm_test`: decoders for both flags, form validation, note formatter, parser round-trip, date filtering and fallback, CSV headers/escaping/BOM/semicolon, and scope filtering (current hive vs flagged hives).
- `make e2e_test`: default-off settings, global toggle, per-hive checkbox visibility, evaluation section placement below settings, form fill and note creation, success/error states, per-hive export dialog and download, settings export including only flagged hives, disabled export when global off, dark theme and keyboard behavior.
- `make rules_test`: confirm that existing owner-only rules still prevent unauthorized updates to `breedingEvaluationEnabled` and reads of evaluation notes; no rule changes are expected.
- `make test_openspec`: strict validation of this change.
