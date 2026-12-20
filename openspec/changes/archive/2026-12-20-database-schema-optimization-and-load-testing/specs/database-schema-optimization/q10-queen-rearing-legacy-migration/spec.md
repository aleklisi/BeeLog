## ADDED Requirements

### Requirement: Migracja legacy poza ścieżką widoku
Migracja dokumentów `users/{uid}/{kolekcja}` SHALL być wykonywana skryptem z `--dry-run`; aplikacja SHALL NOT uruchamiać pełnego skanu ani zapisów przy pierwszym wejściu w widok hodowli. Pomysły: idempotentny skrypt z ochroną przed produkcją; w aplikacji co najwyżej ograniczony fallback po fladze; test `--dry-run` bez zapisów; dokumentacja procedury.

#### Scenario: Pierwsze wejście bez migracji
- **WHEN** użytkownik pierwszy raz otwiera hodowlę matek
- **THEN** aplikacja nie wykonuje pełnego skanu kolekcji legacy ani zapisów migracyjnych
- **AND** widok ładuje dane z kolekcji najwyższego poziomu

#### Scenario: Migracja w trybie dry-run
- **WHEN** uruchamiany jest skrypt migracyjny z `--dry-run`
- **THEN** raportuje planowane przeniesienia i usunięcia bez modyfikowania danych
- **AND** ponowne uruchomienie jest idempotentne
