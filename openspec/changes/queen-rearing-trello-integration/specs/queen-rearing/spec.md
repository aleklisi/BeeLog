# Spec Delta: Trello Integration (Free Tier) for Queen Rearing

## ADDED Requirements

### Requirement: Eksport serii hodowlanej do darmowego Trello
Użytkownik SHALL móc połączyć darmowe konto Trello, wybrać tablicę oraz listę i wyeksportować serię hodowlaną jako kartę Trello przy użyciu wyłącznie darmowych mechanizmów platformy.

#### Scenario: Utworzenie darmowej karty Trello dla serii
- **GIVEN** użytkownik skonfigurował dostęp do Trello i wybrał listę docelową
- **WHEN** użytkownik eksportuje serię hodowlaną
- **THEN** w Trello powstaje karta z nazwą zawierającą numer serii i matkę reproduktorkę
- **AND** opis karty zawiera szczegółowe parametry szczepienia, uli i wskaźników w formie tekstowej
- **AND** karta ma ustawiony termin (Due Date) na dzień wygryzienia serii
- **AND** przypisane są standardowe etykiety (matka reproduktorka, starter, finisher, nr listwy w cieplarce)
- **AND** utworzona jest checklista z datowanymi kolejnymi krokami (np. transfer do finishera, cieplarka, wygryzienie).

#### Scenario: Aktualizacja karty po zmianie harmonogramu
- **GIVEN** seria została wyeksportowana, a jej harmonogram uległ zmianie
- **WHEN** użytkownik ponownie eksportuje serię
- **THEN** istniejąca karta Trello jest aktualizowana bez tworzenia duplikatów.

#### Scenario: Przenoszenie karty między listami przez API
- **GIVEN** karta Trello jest powiązana z serią
- **WHEN** użytkownik zmienia etap serii w BeeLog
- **THEN** karta w Trello zostaje przeniesiona na odpowiednią darmową listę docelową tablicy.
