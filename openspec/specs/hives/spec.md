# Hives

## Purpose
Manages commercial hives (ule towarowe) including structural korpusy configuration, queen and excluder tracking, and vertical layout display.

## Requirements

### Requirement: Voice Dictation for Commercial Hive Notes
Users SHALL be able to dictate notes for commercial hives using the browser's supported speech recognition interface.

#### Scenario: Dictated text is added to a commercial hive note
- **WHEN** a user starts voice dictation while viewing a commercial hive and speech is recognized
- **THEN** the recognized text MUST be added to the note being composed.

### Requirement: Commercial Hive Management
Users SHALL be able to create, edit, and view commercial hives with multi-korpus architecture.

#### Scenario: Korpus Editor Operations
- **WHEN** a user modifies a commercial hive's korpuses
- **THEN** they MUST be able to add a korpus immediately above or below the selected existing korpus, toggle "krata odgrodowa" (excluder) and "matka" (queen) presence with explanatory tooltips `(i)`, and delete the selected korpus with a minimum safeguard of at least 1 korpus.

#### Scenario: Korpus Operations Keep the Selected Target
- **WHEN** a user adds a korpus above or below a specific korpus
- **THEN** the new korpus MUST appear on the selected side of that korpus, regardless of its position in the hive.
- **WHEN** a user deletes a korpus
- **THEN** the korpus identified by that delete control MUST be removed, and other korpuses MUST retain their data.
- **AND** at least one korpus MUST remain.

#### Scenario: Reorder Korpuses by Drag and Drop
- **WHEN** a user drags a korpus to another position in a korpusowy hive
- **THEN** the korpus MUST move before or after the korpus at the selected drop zone and the order MUST be saved.
- **AND** its queen and excluder data MUST remain associated with that korpus.
- **AND** its displayed korpus number MUST remain stable when its position changes.

#### Requirement: Korpus Barrier and Entrance State
Each korpus in a korpusowy hive SHALL independently track an excluder above it, a sealed foil above it, and whether its entrance is open.

#### Scenario: Configure Foil Above a Korpus
- **WHEN** a user toggles "Folia na korpusie" for a korpus
- **THEN** the state MUST be saved independently for that korpus and shown as a barrier above it, like the excluder marker.
- **AND** an information hint MUST explain that the sealed foil separates korpuses above it from those below it.

#### Scenario: Configure an Open Entrance
- **WHEN** a user toggles "Otwarty wylotek w korpusie" for a korpus
- **THEN** the open entrance state MUST be saved independently for that korpus and support managing a two-queen hive.

### Requirement: Hive Vertical Display
Commercial hives MUST be visually organized and displayed vertically.

#### Scenario: Sequential Line Layout
- **WHEN** multiple commercial hives exist in a commercial apiary
- **THEN** each successive hive MUST be displayed in a subsequent line underneath the previous one.

### Requirement: New Hive Types Support
The system SHALL support multiple commercial hive types including korpusowy, lezak, and kombinowany, with type-specific frame and super capacity limits and adjustment controls.

#### Scenario: Selecting Hive Types
- **WHEN** a user creates or edits a commercial hive
- **THEN** they MUST be able to select between korpusowy, lezak, and kombinowany, and configure type-specific parameters (brood nest, supers, frame counts).

#### Scenario: Lezak Hive Capacity and Frame Controls
- **WHEN** a user creates or configures a lezak hive
- **THEN** they MUST configure maximum brood frames (`maxBroodFrames`) and whether a super is present (`hasSuper`). If `hasSuper` is true, they MUST configure maximum super frames (`maxSuperFrames`).
- **AND** the active number of brood frames MUST be adjustable between 1 and `maxBroodFrames`.
- **AND** when `hasSuper` is true, the active number of super frames MUST be adjustable between 1 and `maxSuperFrames`.

#### Scenario: Kombinowany Hive Super Adjustment Buttons
- **WHEN** a user views or edits a kombinowany hive
- **THEN** they MUST be able to increase or decrease the number of supers using dedicated "Dodaj nadstawkę" and "Zabierz nadstawkę" buttons with a minimum limit of 0 supers.

#### Scenario: Non-negative Initial Super Count
- **WHEN** a user creates a kombinowany hive
- **THEN** the initial number of supers MUST be 0 or greater, and negative values MUST NOT be saved.

#### Scenario: Hive Snapshot Content
- **WHEN** a user saves a hive snapshot as a note
- **THEN** the snapshot MUST include the hive name, hive type, pollen trap, and queen information, and MUST NOT include an NFC link.
- **AND** a leżak snapshot MUST include brood frame type and count, whether a super is present, and super frame type and active and maximum frame counts when present.
- **AND** a kombinowany snapshot MUST include brood frame type and count and the number and frame type of supers.
- **AND** a korpusowy snapshot MUST include its frame type.
- **AND** a korpusowy snapshot MUST list korpuses from top to bottom with each korpus's queen, excluder, foil, and open entrance states.

### Requirement: Commercial hive primary actions use dark green
Create, rename, save, and navigation actions in commercial hive views MUST use a high-contrast dark-green treatment in light and dark themes.

#### Scenario: Primary hive actions are visible in both themes
- **WHEN** a user creates, renames, saves, or navigates from a commercial hive view in either theme
- **THEN** the relevant action appears dark green with readable text and visible hover and keyboard-focus states

### Requirement: Commercial hive destructive actions use red and cancel actions use secondary styling
Delete actions in commercial hive views MUST use the shared high-contrast red destructive role in light and dark themes, while cancel actions MUST use the shared secondary/neutral role so they remain distinguishable from both primary and destructive actions.

#### Scenario: Cancel or delete a hive change
- **WHEN** a user is offered a delete or cancel action while managing a commercial hive in either theme
- **THEN** the delete action appears red and the cancel action uses secondary styling, both with readable text and visible hover and keyboard-focus states

### Requirement: Commercial hive voice dictation uses warm brown
Actions that start or control voice dictation for commercial hive notes MUST use a warm brown treatment with readable contrast in light and dark themes.

#### Scenario: Start voice dictation
- **WHEN** a user views the voice dictation action for a commercial hive note in either theme
- **THEN** the action appears warm brown with readable text and visible hover and keyboard-focus states

### Requirement: Emotikony kolorowe w nazwie uli

System SHALL pozwalać na wpisywanie i wklejanie emotikon 🔴🟠🟡🟢🔵🟣 w polu nazwy uli (`name`) dla uli towarowych i weselnych. Emotikony mogą występować na początku, w środku lub na końcu nazwy, a także wielokrotnie.

#### Scenario: Wklejenie emotikony na początku nazwy ula towarowego
- **GIVEN** użytkownik tworzy nowy ul towarowy
- **WHEN** w polu nazwy wklei "🔴 Mój ul" i zapisze
- **THEN** ul zostanie zapisany z nazwą "🔴 Mój ul" i wyświetla się tak na liście pasieki i w szczegółach ula

#### Scenario: Wklejenie emotikony w środku nazwy ula weselnego
- **GIVEN** użytkownik edytuje ul weselny
- **WHEN** zmieni nazwę na "Ul 🟢 weselny nr 1" i zapisze
- **THEN** nazwa ula weselnego zostanie zaktualizowana i wyświetla się z emotikoną

#### Scenario: Wiele emotikon w nazwie
- **GIVEN** użytkownik tworzy ul towarowy
- **WHEN** wpisze nazwę "🔴🟡🟢 Ul testowy" i zapisze
- **THEN** ul zostanie zapisany z trzema emotikonami na początku nazwy

### Requirement: Zachowanie emotikon w zrzucie stanu ula

Zrzut stanu ula (`Hive.Snapshot`) SHALL zawierać nazwę uli z emotikonami (np. "🔴 Ul nr 5").

#### Scenario: Zrzut stanu zawiera emotikony w nazwie
- **GIVEN** ul towarowy ma nazwę "🔵 Ul zielony" i matkę z opalitkiem
- **WHEN** użytkownik wykonuje zrzut stanu ula jako notatkę
- **THEN** tekst zrzutu zawiera nazwę "🔵 Ul zielony"
