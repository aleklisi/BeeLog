## ADDED Requirements

### Requirement: Lista pasieczysk bez odczytu dzieci
Lista pasieczysk SHALL pobierać najwyżej jedną stronę dokumentów i SHALL NOT pobierać dzieci ani zapisywać podsumowań w ścieżce odczytu. Pomysły: `limit(100)`; usunąć `fetchChildrenForApiary` i `persistSummary` z odczytu; backfill przenieść do skryptu migracyjnego; puste listy dzieci w dekoderze; testy S1/S2.

#### Scenario: Jedna strona bez dzieci
- **WHEN** użytkownik otwiera listę pasieczysk
- **THEN** zapytanie pobiera najwyżej jedną stronę dokumentów pasieczysk
- **AND** nie wywołuje `fetchChildrenForApiary` ani `persistSummary` w ścieżce odczytu

#### Scenario: Stary dokument bez liczników
- **WHEN** lista zawiera pasieczysko bez `hiveCount`/`ulikCount`
- **THEN** dekoder używa wartości domyślnych i widok renderuje się bez zapisu naprawczego
- **AND** podsumowanie uzupełnia skrypt migracyjny poza ścieżką odczytu
