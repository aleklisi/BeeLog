## ADDED Requirements

### Requirement: Paginacja notatek z sortowaniem
Lista notatek SHALL używać `orderBy(timestamp, desc)` i `limit(pageSize)`, a kolejne strony SHALL pobierać przez `startAfter`; SHALL NOT polegać wyłącznie na sortowaniu w pamięci ani używać rosnącego `limit`. Pomysły: `lastDoc` per `hiveId`; reset kursora po dodaniu/usunięciu notatki; sortowanie w pamięci tylko jako fallback; dodać `startAfter` do importów; test S4.

#### Scenario: Deterministyczne sortowanie notatek
- **WHEN** użytkownik otwiera listę notatek ula
- **THEN** zapytanie używa `orderBy` po znaczniku czasu i `limit` strony
- **AND** sortowanie w pamięci nie jest jedynym mechanizmem kolejności

#### Scenario: Trzy strony notatek bez duplikatów
- **WHEN** użytkownik doładowuje kolejne strony 120 notatek
- **THEN** każda strona jest pobierana przez `startAfter` od ostatniej notatki
- **AND** żadna notatka nie pojawia się dwukrotnie ani nie zostaje pominięta
