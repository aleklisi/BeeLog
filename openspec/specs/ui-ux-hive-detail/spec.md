# ui-ux-hive-detail

## Purpose

Karta ula towarowego (`HiveDetail`, zorganizowana w pasek zakładek zgodnie z `commercial-hive-detail-tabs`) — dane techniczne ula (nazwa, typ, ramki, nadstawki), matka i opalitek, link NFC, poławiacz pyłku, edytor korpusów (dla uli korpusowych), konfiguracja gniazda i nadstawek (dla leżaka/kombinowanego) oraz notatki z dyktowaniem głosowym i zdjęciem stanu ula.

## Stan obecny (analiza)

- Sekcje zwijane (Ustawienia, Matka Pszczela) — dobrze na telefonie, na laptopie sekcja ustawień rozciąga się na pełną szerokość przy długich polach select/input.
- Wszystkie inputy i selecty mają inline `style "width" "100%"` — na laptopie formularze zbyt szerokie, trudne w czytaniu długich linii.
- Edytor korpusów: przyciski dodania korpusu nad/pod („+ ⬆️”, „+ ⬇️”) i usuwania („🗑️”) to małe przyciski `min-h-9` (36px) — poniżej celu dotykowego 44px na telefonie.
- Strefy przeciągania korpusów (przed/po) są wąskie (24px wysokie) — na telefonie trudne w trafieniu, na laptopie niewidoczne bez instrukcji.
- Notatki: textarea, przyciski Dyktuj/Zapisz/Zrzut uła w jednym wierszu — na wąskim ekranie mogą się zawijać nieestetycznie.
- Link NFC: pole readonly + przycisk Kopiuj — działa, ale pole ma `min-width: 200px`, co na bardzo wąskich ekranach może się nie mieścić.
- Brak etykiet opisowych dla skrótów klawiszowych reorder korpusów (istnieją w kodzie, niewidoczne w UI).

## Możliwości poprawy UI/UX

### Telefon
- Pola formularza na pełną szerokość, sekcje ustawień jednokolumnowe.
- Przyciski akcji korpusów (dodaj nad/pod, usuń) w jednym wierszu z każdym mindestens 44px, lub w dwie stacked grupy na bardzo wąskich ekranach.
- Strefy drop korpusów wyraźnie zaznaczone, min. 44px wysokości.
- Przyciski notatek (Dyktuj, Zapisz, Zrzut uła) układane w jeden wiersz z zawijaniem lub w dwie kolumny na wąskich ekranach.
- Pole NFC bez sztywnego `min-width: 200px`.

### Laptop
- Sekcje ustawień mogą układać się obok siebie (dwa wąskie formularze side by side) z ograniczoną szerokością czytania.
- Edytor korpusów z wyraźnymi strefami drop i wystarczającą szerokością podglądu pionowego ula.

## Requirements

### Requirement: Formularz danych technicznych czytelny na każdym ekranie
Pola nazwy, typu ula, ramki i nadstawki MUST być łatwe w obsłudze na telefonie i nie być niepotrzebnie rozciągnięte na laptopie.

#### Scenario: Pola na telefonie
- **WHEN** użytkownik edytuje dane techniczne uła na ekranie 375px
- **THEN** każde pole input/select zajmuje pełną szerokość sekcji i mieści się w ekranie
- **AND** etykiety pól są w pełni czytelne

#### Scenario: Pola na laptopie
- **WHEN** użytkownik edytuje dane techniczne uła na ekranie 1280px
- **THEN** powiązane pola mogą być grupowane obok siebie z ograniczoną szerokością czytania
- **AND** żadne pole nie wychodzi poza obszar treści

### Requirement: Przyciski edytora korpusów wygodne w dotyku
Przyciski dodania korpusu nad, dodania korpusu pod i usunięcia korpusu MUST mieć cel dotykowy co najmniej 44px wysokości na telefonie.

#### Scenario: Dodanie korpusu nad na telefonie
- **WHEN** użytkownik dotyka przycisku „Dodaj korpus nad” na ekranie 375px
- **THEN** nowy korpus zostaje dodany nad wybranym korpusem
- **AND** przycisk ma co najmniej 44px wysokości i jest odróżnialny od przycisku usunięcia

### Requirement: Notatki i dyktowanie dostępne na każdym ekranie
Obszar notatki i przyciski dyktowania, zapisu i zdjęcia stanu uła MUST być dostępny i czytelny na telefonie i laptopie.

#### Scenario: Zapis notatki na telefonie
- **WHEN** użytkownik wpisuje notatkę i dotyka przycisku „Zapisz Notatkę” na ekranie 375px
- **THEN** notatka jest zapisywana i pojawia się na liście notatek
- **AND** przyciski Dyktuj, Zapisz i Zrzut uła nie nachodzą na siebie

### Requirement: Hive Detail Note Tag Layout

Each note card SHALL show its tag chips and a `#` button opening an inline tag picker (predefined tags not yet on the note + `X`); clicking a picker tag SHALL add it and clicking a chip SHALL remove it. New-note and edit modes SHALL NOT show tag controls. Above the list, a single-tag filter bar SHALL appear only when loaded notes have tags or a filter is active, ordered: composer, filter bar, note cards, "Pokaż więcej".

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

### Requirement: Filtered Tab Note Cards Layout

The filtered note lists in the „Ramka pracy”, „Monitorowanie warrozy” and „Ocena” tabs SHALL reuse the same note cards (chips, `#` picker, edit, delete) without the new-note composer or the tag filter bar.

#### Scenario: Filtered tab lists reuse note cards

- **WHEN** the user opens the „Ramka pracy” tab of a hive with saved work-frame cuts
- **THEN** each filtered note is shown as a note card with its tag chips and `#` button
- **AND** the tab shows neither the new-note composer nor the tag filter bar

### Requirement: Hive Detail Note Tag Accessibility

Tag controls in the notes section SHALL be keyboard operable: the `#` button SHALL expose `aria-expanded`, picker options and `X` SHALL be Tab-reachable buttons, tag chips SHALL be buttons whose `aria-label` announces removal, active filter chips SHALL expose `aria-pressed`, and focus SHALL be visible. All tag-related strings SHALL be localized (PL/EN); a stored tag value itself is never translated beyond the predefined label mapping.

#### Scenario: Keyboard operation of the picker

- **WHEN** the user tabs to the `#` button on a note card and presses Enter
- **THEN** the picker opens with `aria-expanded` true on the button and focus remains visible and operable
- **AND** pressing Enter on `X` closes the picker

#### Scenario: English tag labels

- **WHEN** the interface language is English
- **THEN** the `#` button, the `X` button, and predefined tag chips use English labels (e.g. "Varroa") while the stored keys remain unchanged

#### Scenario: Localized tag strings

- **WHEN** the user uses tag controls in Polish or English
- **THEN** tag-related strings such as "Dodaj tag", "Zamknij listę tagów", "Usuń tag", "Filtruj:", "Wszystkie", "Brak notatek z tym tagiem" and "Wszystkie tagi dodane" are shown in the interface language, while stored tag keys remain unchanged

### Requirement: Hive Card TODO Indicator

A commercial hive card SHALL show an orange exclamation indicator next to the hive name while at least one note of that hive is tagged `todo`, and the indicator SHALL disappear once the tag is removed from all notes. The indicator SHALL expose a localized accessible label.

#### Scenario: Hive with a TODO note

- **WHEN** the hive list renders a hive whose loaded notes include one tagged `todo`
- **THEN** the hive card shows an orange exclamation indicator labelled "Zadanie do zrobienia" (PL) or "To-do task" (EN)

#### Scenario: Indicator disappears after tag removal

- **WHEN** the `todo` tag is removed from the last tagged note of the hive
- **THEN** the exclamation indicator is no longer rendered on that hive card
