# ui-ux-hive-detail

## MODIFIED Requirements

### Requirement: Hive Detail Note Tag Layout

In the "Notatki" section of a commercial hive's detail view, each note card SHALL show its tag chips and a `#` button opening an inline tag picker listing predefined tags not yet on the note, plus an `X` button; clicking a picker tag SHALL add it immediately and clicking a chip SHALL remove it. The new-note form and the note text edit mode SHALL NOT show tag controls. Above the list, a tag filter bar SHALL filter by a single tag, visible only when loaded notes have tags or a filter is active. Layout in the default „Stan ula i notatki” tab SHALL proceed in this order: note composer (textarea + action group), tag filter bar, note cards, "Pokaż więcej" button when more notes exist. The filtered note lists in the „Ramka pracy”, „Monitorowanie warrozy” and „Ocena” tabs SHALL reuse the same note cards (chips, `#` picker, edit, delete) without the composer or the tag filter bar.

#### Scenario: Tag picker on a note card

- **WHEN** the user clicks `#` on a note card
- **THEN** a picker appears at that card listing the predefined tags that can still be added, each as a colored button, plus an `X` button
- **AND** clicking a listed tag adds it to the note and removes it from the picker list
- **AND** clicking `X` closes the picker

#### Scenario: Colored chips and removal by click

- **WHEN** a note has predefined tags
- **THEN** each tag is shown as a chip in its assigned color under the note text (Warroza red, Karmienie dark green, Matka light blue, Przegląd yellow, Leczenie blue)
- **AND** clicking a chip removes that tag from the note

#### Scenario: Filter bar visibility

- **WHEN** loaded notes in the section have no tags and no filter is active
- **THEN** the tag filter bar is not shown

#### Scenario: Filter bar contents and layout order

- **WHEN** loaded notes have tags
- **THEN** the filter bar above the list shows "Filtruj:", "Wszystkie" and one chip per distinct tag in the loaded notes
- **AND** layout proceeds in this order: note composer (textarea + action group), tag filter bar, note cards, "Pokaż więcej" button when more notes exist

#### Scenario: Empty filter result

- **WHEN** a tag filter is active and no loaded note matches it
- **THEN** the list area shows "Brak notatek z tym tagiem" and a way to clear the filter, while "Pokaż więcej" remains available when more notes exist

#### Scenario: Phone layout for notes with tags

- **WHEN** the user opens a hive with tagged notes at a 375px viewport width
- **THEN** the `#` button, picker options, `X` button, chips, and filter chips wrap within the viewport without horizontal overflow
- **AND** tag chips are compact and neat: small padding around the label, no extra margins around the text, and a height well below standard form controls

#### Scenario: Filtered tab lists reuse note cards

- **WHEN** the user opens the „Ramka pracy” tab of a hive with saved work-frame cuts
- **THEN** each filtered note is shown as a note card with its tag chips and `#` button
- **AND** the tab shows neither the new-note composer nor the tag filter bar
