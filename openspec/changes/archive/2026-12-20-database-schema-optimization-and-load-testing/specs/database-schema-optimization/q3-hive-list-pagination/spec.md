## ADDED Requirements

### Requirement: Paginacja list uli i ulików kursorem
Listy uli i ulików SHALL pobierać pierwszą stronę przez `onSnapshot` z `limit(pageSize)`, a kolejne przez `getDocs` z `startAfter(lastDoc)`; SHALL NOT używać rosnącego `limit(pageSize × page)`. Pomysły: `lastDoc` per `kind:apiaryId`; dodać `startAfter` do `src/firebase.js`; reset kursora po create/delete; zachować `legacyLoadTestMode`; test S3 bez duplikatów.

#### Scenario: Pierwsza strona listy
- **WHEN** użytkownik wchodzi w listę 200 ulików
- **THEN** zapytanie pobiera stronę o rozmiarze 50–100 elementów
- **AND** lista pokazuje „Pokaż więcej”, gdy są kolejne elementy

#### Scenario: Kolejna strona bez prefiksu
- **WHEN** użytkownik wybiera „Pokaż więcej”
- **THEN** zapytanie pobiera wyłącznie nową stronę przez `startAfter` od ostatniego dokumentu
- **AND** poprzednie strony nie są ponownie pobierane

#### Scenario: Brak duplikatów i pominięć
- **WHEN** lista jest paginowana po `order`
- **THEN** kolejne strony nie duplikują ani nie pomijają elementów
- **AND** kolejność jest deterministyczna dzięki kursorowi dokumentu
