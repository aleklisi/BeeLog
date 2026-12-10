## ADDED Requirements

### Requirement: Zapisy tylko zmienionych pozycji kolejności
Zapisy kolejności pasieczysk, uli i ulików SHALL aktualizować wyłącznie dokumenty, których `order` zmienił się względem poprzedniej listy; SHALL NOT zapisywać całej listy. Pomysły: porównać starą i nową tablicę; użyć `writeBatch` (dodać eksport) lub `Promise.all` tylko dla zmian; ograniczyć do 1–3 zapisów; test S5.

#### Scenario: Reorder 200 pozycji
- **WHEN** użytkownik przeciąga element na liście 200 pozycji
- **THEN** aktualizowane są wyłącznie dokumenty, których `order` rzeczywiście się zmienił
- **AND** liczba zapisów wynosi od 1 do 3, a nie 200

#### Scenario: Brak zmian kolejności
- **WHEN** nowa kolejność jest identyczna z poprzednią
- **THEN** aplikacja nie wykonuje żadnego zapisu
- **AND** widok pozostaje spójny bez odświeżania listy
