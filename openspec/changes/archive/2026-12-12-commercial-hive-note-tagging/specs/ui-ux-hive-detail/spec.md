# ui-ux-hive-detail

## MODIFIED Requirements

### Requirement: Hive Detail Note Tag Layout

In the "Notatki" section of a commercial hive's detail view, each note card SHALL show its tag chips (colored per tag: Warroza red, Karmienie dark green, Matka light blue, Przegląd yellow, Leczenie blue) and a `#` button that opens an inline tag picker for that note. The picker SHALL list the predefined tags not yet on the note as buttons and an `X` button to close it; clicking a picker tag adds it immediately. Clicking a tag chip on the card SHALL remove that tag. The new-note form and the note text edit mode SHALL NOT show tag controls. Above the list, a tag filter bar ("Filtruj:" with "Wszystkie" and one chip per distinct tag in the loaded notes) SHALL allow filtering by a single tag; the bar SHALL be visible only when loaded notes have tags or a filter is active. Layout SHALL proceed in this order: note composer (textarea + action group), tag filter bar, note cards, "Pokaż więcej" button when more notes exist.

#### Scenario: Tag picker on a note card

- **WHEN** the user clicks `#` on a note card
- **THEN** a picker appears at that card listing the predefined tags that can still be added, each as a colored button, plus an `X` button
- **AND** clicking a listed tag adds it to the note and removes it from the picker list
- **AND** clicking `X` closes the picker

#### Scenario: Colored chips and removal by click

- **WHEN** a note has predefined tags
- **THEN** each tag is shown as a chip in its assigned color under the note text
- **AND** clicking a chip removes that tag from the note

#### Scenario: Filter bar visibility

- **WHEN** loaded notes in the section have no tags and no filter is active
- **THEN** the tag filter bar is not shown

#### Scenario: Empty filter result

- **WHEN** a tag filter is active and no loaded note matches it
- **THEN** the list area shows "Brak notatek z tym tagiem" and a way to clear the filter, while "Pokaż więcej" remains available when more notes exist

#### Scenario: Phone layout for notes with tags

- **WHEN** the user opens a hive with tagged notes at a 375px viewport width
- **THEN** the `#` button, picker options, `X` button, chips, and filter chips wrap within the viewport without horizontal overflow
- **AND** tag chips are compact and neat: small padding around the label, no extra margins around the text, and a height well below standard form controls

### Requirement: Hive Detail Note Tag Accessibility

Tag controls in the notes section SHALL be keyboard operable: the `#` button SHALL expose its expanded state (`aria-expanded`), picker options and `X` SHALL be buttons reachable by Tab, tag chips SHALL be buttons whose `aria-label` announces removal, active filter chips SHALL expose `aria-pressed`, and focus SHALL be visible. All tag-related strings SHALL be localized (PL/EN), including "Dodaj tag", "Zamknij listę tagów", "Usuń tag", "Filtruj:", "Wszystkie", "Brak notatek z tym tagiem", and "Wszystkie tagi dodane"; a stored tag value itself is never translated beyond the predefined label mapping.

#### Scenario: Keyboard operation of the picker

- **WHEN** the user tabs to the `#` button on a note card and presses Enter
- **THEN** the picker opens with `aria-expanded` true on the button and focus remains visible and operable
- **AND** pressing Enter on `X` closes the picker

#### Scenario: English tag labels

- **WHEN** the interface language is English
- **THEN** the `#` button, the `X` button, and predefined tag chips use English labels (e.g. "Varroa") while the stored keys remain unchanged
