## ADDED Requirements

### Requirement: `hasMore` notatek z rozmiaru strony
`hasMore` listy notatek SHALL być wyliczane z `snapshot.size == pageSize`; SHALL NOT wykonywać `getCountFromServer` przy emitcie listy. Pomysły: strona mniejsza niż `pageSize` kończy listę; dokładnie `pageSize` oznacza „może być więcej”; nie blokować UI agregacją; test S4 z 120 notatkami.

#### Scenario: Brak agregacji przy emitcie notatek
- **WHEN** lista notatek emituje aktualizację
- **THEN** `hasMore` jest wyliczane z rozmiaru strony
- **AND** nie jest wykonywane `getCountFromServer`

#### Scenario: Granica pełnej strony
- **WHEN** strona zawiera dokładnie `pageSize` notatek
- **THEN** widok pokazuje „Pokaż więcej”
- **AND** pusta kolejna strona ukrywa przycisk bez błędu
