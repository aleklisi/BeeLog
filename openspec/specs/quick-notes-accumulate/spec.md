# quick-notes-accumulate Specification

## Purpose
Let beekeepers combine multiple quick hive actions and weather context in one editable note draft, then save the complete note with its accumulated tags in a single action. Keep pollen collection on its dedicated record flow.

## Requirements

### Requirement: Quick notes accumulate in the unsaved draft
Quick hive actions SHALL append their formatted action block to the current note draft without saving a note. They SHALL add a relevant draft tag: `matka` for splits, package bees, and queen cell cutting; `przeglad` for honey harvest. Existing draft text and tags SHALL be preserved, and tags SHALL not be duplicated.

#### Scenario: Add multiple quick actions
- **WHEN** a user adds one or more quick hive actions while a note draft already contains text
- **THEN** each action block is appended to the draft
- **AND** relevant tags are accumulated without duplicates
- **AND** no note is saved until the user chooses “Zapisz Notatkę”

#### Scenario: Save accumulated draft
- **WHEN** the user saves a non-empty draft
- **THEN** the complete text and accumulated tags are saved together as one note
- **AND** the draft text and tags are cleared

### Requirement: Weather accumulates as a quick note
The “Dodaj pogodę” control SHALL be presented with quick notes. On success it SHALL insert or update one editable weather line in the draft and add the `pogoda` tag (with `weather` as its English alias). Weather failures SHALL leave the draft available for saving.

#### Scenario: Add weather to a draft
- **WHEN** a user requests weather while composing a note and weather data is available
- **THEN** the localized weather line is inserted into the current draft
- **AND** the weather tag is added once
- **AND** repeating the request updates the line rather than duplicating it

#### Scenario: Weather request fails
- **WHEN** the weather request fails
- **THEN** the existing draft text and tags remain available
- **AND** the user can save the draft without weather data

### Requirement: Pollen collection remains a collection record
The “Pobrano pyłek” action SHALL continue to save a pollen collection record with its associated note and `pylek` tag. It is not a quick note action and does not modify the note draft.

#### Scenario: Record pollen collection
- **WHEN** the user chooses “Pobrano pyłek”
- **THEN** the pollen collection is saved through the pollen collection flow
- **AND** no generic hive note is saved by that action
