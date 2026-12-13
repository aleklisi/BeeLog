# hive-note-todo-tag Specification

## Purpose

Tag `todo` („Do zrobienia”/„To do”) na notatkach uli towarowych: szósty standardowy tag notatki, pomarańczowy wykrzyknik na karcie ula, dopóki dowolna notatka ma ten tag, oraz wpis informacyjny w widoku To-Do prowadzący do karty ula. Bez migracji Firestore — brak pola `tags` oznacza pustą listę.

## Requirements

### Requirement: TODO Tag

System SHALL offer a Predefined Tag `todo` ("Do zrobienia"/"To do") with a distinct color (orange), added to the standard tag list. It SHALL be addable/removable like other tags on an existing note.

#### Scenario: TODO tag available

- **WHEN** the user opens the tag picker on a note card
- **THEN** `todo` is offered among predefined tags not already present on the note
- **AND** it uses the orange color

### Requirement: Hive Marked With Exclamation

WHEN a commercial hive has at least one note tagged `todo`, the hive card SHALL be marked with an exclamation indicator signaling that something is to be done.

#### Scenario: Hive with TODO note

- **WHEN** a hive has a note with tag `todo`
- **THEN** the hive card displays an exclamation indicator
- **AND** the indicator disappears when the tag is removed from all notes

### Requirement: Hive Appears on Todo List

A hive with a note tagged `todo` SHALL appear on the Todo list with an entry pointing to the TODO.

#### Scenario: Todo list entry

- **WHEN** the user opens the Todo view
- **THEN** hives with a `todo`-tagged note are listed
- **AND** each entry navigates to the hive

### Requirement: No Migration

The system SHALL NOT require a Firestore migration. Absence of `tags` means empty list.

#### Scenario: Legacy note

- **WHEN** a legacy note without `tags` is loaded
- **THEN** it is treated as having no tags
