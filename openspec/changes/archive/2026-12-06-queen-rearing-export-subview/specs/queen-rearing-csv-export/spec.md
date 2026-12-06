# Spec Delta

## MODIFIED Requirements

### Requirement: Sekcja eksportu z dwiema akcjami CSV
Widok Hodowli matek SHALL zawierać podwidok „Eksport”, wybierany czwartym przyciskiem przełącznika podwidoków po „Zestawieniach”, z dwiema osobnymi akcjami: „Serie matek” i „Zasoby hodowlane”. Sekcja eksportu SHALL być renderowana wyłącznie w tym podwidoku. Każda akcja SHALL generować odrębny plik CSV.

#### Scenario: Widoczność przycisku podwidoku eksportu
- **WHEN** użytkownik otworzy widok Hodowli matek
- **THEN** widzi przełącznik z czterema podwidokami: „Lista serii”, „Kalendarz prac”, „Zestawienia” i „Eksport”
- **AND** przycisk „Eksport” znajduje się po „Zestawieniach”

#### Scenario: Widoczność sekcji eksportu
- **WHEN** użytkownik wybierze podwidok „Eksport”
- **THEN** widzi sekcję „Eksport” z dwiema akcjami CSV i krótkim opisem ich zakresu

#### Scenario: Brak sekcji eksportu poza podwidokiem eksportu
- **WHEN** użytkownik przebywa w podwidoku „Lista serii”, „Kalendarz prac”, „Zestawienia” albo w szczegółach serii
- **THEN** sekcja „Eksport” i jej akcje CSV nie są renderowane

#### Scenario: Eksport serii matek
- **WHEN** użytkownik wybierze „Serie matek”, a dane serii są dostępne
- **THEN** aplikacja generuje i pobiera plik CSV zawierający wyłącznie serie hodowlane

#### Scenario: Eksport zasobów hodowlanych
- **WHEN** użytkownik wybierze „Zasoby hodowlane”, a dane zasobów są dostępne
- **THEN** aplikacja generuje i pobiera plik CSV zawierający matki reproduktorki, startery, finishery i ramki hodowlane

#### Scenario: Brak eksportu zbiorczego
- **WHEN** użytkownik korzysta z podwidoku „Eksport”
- **THEN** aplikacja nie wymaga archiwum ZIP ani zewnętrznej biblioteki do pakowania plików
