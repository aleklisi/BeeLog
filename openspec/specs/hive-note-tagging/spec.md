# hive-note-tagging Specification

## Purpose

Tagowanie notatek uli towarowych sześcioma standardowymi tagami z kolorami — dodawanie i usuwanie wyłącznie na istniejącej notatce oraz opcjonalne filtrowanie listy notatek po jednym tagu.

## Requirements

### Requirement: Note Tag List

System SHALL allow an optional list of tags on a note of a commercial hive, stored in the existing note document as `tags`. A Tag is an element of the list — a string — that identifies one of the Predefined Tags. At most six tags SHALL be present on a note. The list SHALL have a deterministic order, with predefined tags in the fixed order defined below.

#### Scenario: Note has no tags

- **WHEN** a note is created or a legacy note without the `tags` field is loaded
- **THEN** the note's tag list is empty
- **AND** the note behaves as before this change

#### Scenario: Tags are stored with the note

- **WHEN** a tag is added to or removed from an existing note
- **THEN** the resulting list is stored in the `tags` field of that note document
- **AND** reloading the hive shows the same tags

### Requirement: Predefined Tags With Colors

System SHALL offer exactly six Predefined Tags with stable keys, Polish and English labels, and a distinct color each: `warroza` — Warroza/Varroa — red; `karmienie` — Karmienie/Feeding — dark green; `matka` — Matka/Queen — light blue; `przeglad` — Przegląd/Inspection — yellow; `leczenie` — Leczenie/Treatment — blue; `todo` — Do zrobienia/To do — orange. There SHALL be no "Inne" tag and no Custom Tags: the user SHALL NOT be able to enter arbitrary tag text.

#### Scenario: Predefined tag list

- **WHEN** the user opens the tag picker on a note card
- **THEN** the picker offers the predefined tags not already present on the note
- **AND** no "Inne" option and no custom-tag text input are shown

#### Scenario: Tag colors

- **WHEN** a predefined tag chip is displayed in the light or dark theme
- **THEN** the chip uses the color assigned to that tag (red, dark green, light blue, yellow, blue, or orange respectively)
- **AND** the tag label remains readable

### Requirement: Adding Tags to an Existing Note

System SHALL allow adding a tag only to a note that already exists, from the note card: the `#` button opens a picker listing the predefined tags that can still be added, clicking a tag in the picker adds it immediately, and the `X` button closes the picker. There SHALL be no tag editor in the new-note form or in the note text edit mode.

#### Scenario: Add a tag with the picker

- **WHEN** the user clicks `#` on a note card and then clicks a tag in the picker
- **THEN** the tag is added to the note and shown as a colored chip on the card
- **AND** the added tag disappears from the picker options
- **AND** reopening the picker still allows adding further tags until `X` is clicked

#### Scenario: Close the picker

- **WHEN** the picker is open and the user clicks `X` (or `#` again)
- **THEN** the picker closes and the note is unchanged by closing itself

#### Scenario: New note has no tags

- **WHEN** the user creates a note through the new-note form
- **THEN** no tag controls are shown in the form and the created note has an empty tag list

### Requirement: Removing Tags From a Note Card

System SHALL remove a tag from a note when the user clicks its chip on the note card, and SHALL persist the removal in the note document.

#### Scenario: Clicking a chip removes the tag

- **WHEN** the user clicks a tag chip on a note card
- **THEN** the tag is removed from the note immediately
- **AND** the chip disappears and the picker (if opened) offers the tag again

#### Scenario: Legacy tag can be removed

- **WHEN** a note contains a legacy tag outside the predefined list and the user clicks its chip
- **THEN** the tag is removed and the remaining tags are unchanged

### Requirement: Tag Limit

System SHALL NOT allow more than six tags on a note. Because only six predefined tags exist, the picker offers no further tag once all six are present.

#### Scenario: All predefined tags present

- **WHEN** a note already has all six predefined tags
- **THEN** the picker offers no tag to add and indicates that all tags are added

### Requirement: Tagging Available in Every Hive

System SHALL show the tag chip area, the `#` button, and the picker on every commercial hive note card, in every commercial apiary.

#### Scenario: Tagging in another hive

- **WHEN** the user opens a note card in a second commercial hive
- **THEN** the same `#` button, picker, and colored chips are available

### Requirement: Backward Compatibility With Existing Notes

System SHALL load a note that has no `tags` field as a note with an empty tag list, without any data migration. Legacy tag values outside the predefined list SHALL remain displayed (neutral chip) until removed.

#### Scenario: Legacy note without tags

- **WHEN** an existing note without the `tags` field is loaded
- **THEN** it displays normally with no chips
- **AND** tags can be added to it with the `#` button
