# Spec Delta: ui-ux-hive-detail

## ADDED Requirements

### Requirement: Tag editor and filter layout in the notes section
Sekcja „Notatki” SHALL mieścić edytor tagów, chipy tagów i pasek filtrów na telefonie oraz SHALL wykorzystywać dostępną szerokość na laptopie. Elementy dotykowe tagów i filtrów SHALL mieć co najmniej 44 px wysokości na telefonie.

#### Scenario: Phone layout
- **WHEN** użytkownik otworzy sekcję „Notatki” na ekranie 375px
- **THEN** edytor tagów, chipy i pasek filtrów mieszczą się w szerokości ekranu
- **AND** nie pojawia się poziomy pasek przewijania
- **AND** każdy chip tagu i przycisk filtra ma co najmniej 44 px wysokości

#### Scenario: Laptop layout
- **WHEN** użytkownik otworzy sekcję „Notatki” na ekranie 1280px
- **THEN** pasek filtrów i edytor tagów wykorzystują szerokość treści
- **AND** długie listy tagów zawijają się w czytelne wiersze

#### Scenario: Many tags on a narrow screen
- **WHEN** notatka ma wiele tagów na wąskim ekranie
- **THEN** chipy zawijają się bez ucinania nazw
- **AND** każdy chip pozostaje klikalny i czytelny

### Requirement: Accessible tag controls
Edytor tagów i pasek filtrów SHALL być obsługiwalne z klawiatury, SHALL mieć czytelne stany zaznaczenia oraz SHALL działać w trybie jasnym i ciemnym. Tagi standardowe SHALL mieć etykiety w aktywnym języku, a tagi własne SHALL być wyświetlane w treści wpisanej przez użytkownika.

#### Scenario: Keyboard navigation
- **WHEN** użytkownik porusza się po edytorze tagów lub pasku filtrów klawiaturą
- **THEN** może zaznaczyć i odznaczyć tag klawiszem Enter lub Space
- **AND** fokus jest widoczny w obu motywach

#### Scenario: Screen reader state
- **WHEN** czytnik ekranu odczyta tag standardowy
- **THEN** słyszy jego etykietę w aktywnym języku oraz informację, czy tag jest zaznaczony
- **AND** przycisk usunięcia tagu ma odrębną etykietę

#### Scenario: Dark mode
- **GIVEN** włączony jest tryb ciemny
- **WHEN** użytkownik wyświetla tagi i pasek filtrów
- **THEN** chipy, ich obramowania, stany zaznaczenia i fokus mają czytelny kontrast

#### Scenario: English interface
- **GIVEN** aktywny jest język angielski
- **WHEN** użytkownik otworzy edytor tagów
- **THEN** standardowe tagi i komunikaty są po angielsku
- **AND** tagi własne pozostają w języku wpisanym przez użytkownika
