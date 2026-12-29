# Spec Delta: Moduł karmienia i zimowli (`#TO_REVIEW`)

## Purpose

Zapewnić pszczelarzowi ustrukturyzowaną ewidencję karmienia (typ pokarmu, dawka, jednostka, suma sezonowa) oraz zimowli (status przezimowania, siła rodziny, oblot wiosenny, straty zimowe) dla uli i pasiek towarowych, bez dodawania nowych kolekcji Firestore.

## ADDED Requirements

### Requirement: Structured feeding entries on commercial hives
The system SHALL allow recording a feeding entry in a commercial hive detail tab (`Karmienie i zimowla` / `Feeding & wintering`) with date, feed type (`Syrop 3:2`, `Syrop 1:1`, `Inwert`, `Ciasto`, `Inny`), positive amount, unit (`l` or `kg`), and optional note. Each entry SHALL be saved as a hive note marked `[BeeLog karmienie v1]` with the existing `karmienie` tag.

#### Scenario: User logs autumn syrup feeding
- **WHEN** a user submits a valid feeding entry with type `Syrop 3:2`, amount `5`, unit `l`, and date `2026-09-10`
- **THEN** a structured note containing `[BeeLog karmienie v1]` and tag `karmienie` is saved on the hive
- **AND** the entry appears in the hive feeding history and in the regular hive notes list

#### Scenario: Feeding and wintering module is enabled in settings
- **WHEN** a user enables the feeding and wintering module in commercial apiary settings
- **THEN** the feeding and wintering tab is available on commercial hive details
- **AND** the feeding and wintering summary is available in the commercial apiary view

#### Scenario: Feeding and wintering module is disabled by default
- **WHEN** a user has not enabled the feeding and wintering module
- **THEN** the hive tab and apiary summary are hidden
- **AND** enabling the module does not change or remove previously saved notes

#### Scenario: Invalid feeding amount is rejected
- **WHEN** a user attempts to save a feeding entry with amount `0` or a negative number
- **THEN** the form displays a validation error, keeps the entered values, and does not write a note

### Requirement: Unit-safe feeding totals per hive and apiary
The system SHALL aggregate feeding totals separately for liters (`l`) and kilograms (`kg`) without silently mixing or converting units, both on the hive detail tab and in the read-only apiary summary.

#### Scenario: Hive receives both syrup and fondant
- **WHEN** a hive has feeding records of `5 l` syrup and `2 kg` fondant in the selected season
- **THEN** the summary displays `5 l` and `2 kg` separately rather than summing them into a single unit

#### Scenario: Legacy unstructured notes with feeding tag
- **WHEN** a hive has a plain note tagged `karmienie` without `[BeeLog karmienie v1]`
- **THEN** it remains visible in the notes list and is ignored by structured feeding totals without errors

### Requirement: Wintering status and apiary loss rate summary
The system SHALL allow recording a wintering evaluation per hive and season (`przygotowanie`, `obserwowana`, `przezimowala`, `strata_zimowa`), optional colony strength (`1`–`5`), cleansing flight date, and optional loss reason as a structured note `[BeeLog zimowla v1]`. The apiary summary SHALL count survived vs lost colonies using the latest wintering entry per hive for the selected season and display the winter loss percentage (or an empty state when zero hives are evaluated).

#### Scenario: Recording winter loss offers optional deactivation
- **WHEN** a user saves a wintering entry with status `strata_zimowa`
- **THEN** the entry is stored and counted in the apiary winter loss summary
- **AND** the UI offers an explicit optional action to mark the hive inactive (`isActive = false`) without mutating `isActive` automatically

#### Scenario: Apiary has no wintering entries for selected season
- **WHEN** a user opens the wintering summary for a season with zero evaluated hives
- **THEN** the view shows a clear empty state without dividing by zero or displaying `NaN`

### Requirement: CSV export of feeding and wintering summary
The system SHALL allow exporting the currently filtered apiary feeding and wintering summary to CSV.

#### Scenario: User exports season summary
- **WHEN** a user clicks the CSV export button in the apiary feeding and wintering view
- **THEN** the browser downloads a UTF-8 CSV file containing hive names, separate `l` and `kg` feeding totals, and the latest wintering status for the selected season
