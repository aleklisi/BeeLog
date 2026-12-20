## ADDED Requirements

### Requirement: Listenery hodowli matek w rejestrze widoku
Subskrypcje kolekcji hodowli matek SHALL być rejestrowane jako `queen:<kolekcja>` w `activeSubscriptions` i SHALL być zwalniane przy zmianie widoku, wylogowaniu i usunięciu konta; SHALL NOT tworzyć duplikatów. Pomysły: użyć `subscribe(key, ...)` w `reloadQueenRearing`; dodać klucze `queen:*` do `jsSetActiveView`; ładować dopiero po wejściu w widok; testy S8–S10.

#### Scenario: Listenery tylko w widoku hodowli
- **WHEN** użytkownik opuszcza widok hodowli matek
- **THEN** subskrypcje `queen:<kolekcja>` zostają zwalniane
- **AND** inne aktywne listenery widoku pozostają bez zmian

#### Scenario: Ponowne wejście bez duplikatów
- **WHEN** użytkownik wraca do widoku hodowli matek
- **THEN** powstaje jeden zestaw sześciu subskrypcji
- **AND** nie ma drugiego listenera dla tej samej kolekcji

#### Scenario: Sprzątanie przy wylogowaniu
- **WHEN** użytkownik się wylogowuje lub usuwa konto
- **THEN** wszystkie subskrypcje `queen:*` zostają zwolnione
- **AND** aplikacja nie odbiera dalszych aktualizacji
