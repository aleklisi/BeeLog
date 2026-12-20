## ADDED Requirements

### Requirement: `hasMore` listy uli i ulików z liczników
`hasMore` listy uli i ulików SHALL być wyliczane z `hiveCount`/`ulikCount` pasieczyska albo z `snapshot.size == pageSize`; SHALL NOT wykonywać `getCountFromServer` przy emitcie listy. Pomysły: przekazać podsumowanie do portu `hivesHasMore`/`ulikiHasMore`; fallback na rozmiar strony dla starych dokumentów; pokryć granicę `pageSize`; testy S2/S6.

#### Scenario: Brak agregacji przy emitcie
- **WHEN** lista uli lub ulików emituje aktualizację
- **THEN** `hasMore` jest wyliczane z liczników albo rozmiaru strony
- **AND** nie jest wykonywane `getCountFromServer`

#### Scenario: Brak liczników w starym dokumencie
- **WHEN** pasieczysko nie ma wiarygodnych `hiveCount`/`ulikCount`
- **THEN** `hasMore` korzysta z porównania `snapshot.size == pageSize`
- **AND** widok nie blokuje się na dodatkowym zapytaniu
