# Spec Delta

## ADDED Requirements

### Requirement: Stała oś czasu cyklu matki w widoku ulika weselnego
W widoku szczegółów ulika weselnego (`UlikDetailView`) oś czasu cyklu matki SHALL być renderowana bezpośrednio nad przełącznikiem „Ustawienia”, poza zwijaną treścią, i SHALL pozostawać widoczna niezależnie od stanu rozwinięcia ustawień. Gdy brakuje daty wygryzienia, widok SHALL pokazywać dotychczasowy komunikat o braku daty.

#### Scenario: Oś czasu widoczna przy zwiniętych ustawieniach
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** oś czasu cyklu matki jest widoczna nad przełącznikiem „Ustawienia”
- **AND** ustawienia są domyślnie zwinięte, a oś czasu pozostaje widoczna

#### Scenario: Oś czasu widoczna przy rozwiniętych ustawieniach
- **WHEN** użytkownik rozwinie ustawienia ulika weselnego
- **THEN** oś czasu cyklu matki nadal jest widoczna nad przełącznikiem „Ustawienia”
- **AND** nie jest duplikowana wewnątrz zwijanej treści

#### Scenario: Brak daty wygryzienia
- **WHEN** ulik weselny nie ma ustawionej daty wygryzienia
- **THEN** nad przełącznikiem „Ustawienia” widoczny jest komunikat o braku daty wygryzienia

### Requirement: Stałe podsumowanie terminów i opalitka pod ustawieniami
W widoku szczegółów ulika weselnego, bezpośrednio pod przełącznikiem „Ustawienia” i poza jego zwijaną treścią, SHALL być widoczne podsumowanie tylko do odczytu ze spodziewanym terminem wygryzienia, spodziewanym terminem unasiennienia oraz kolorem i numerem opalitka. Podsumowanie SHALL odzwierciedlać aktualne wartości modelu i SHALL NOT pozwalać na edycję.

#### Scenario: Podsumowanie widoczne przy zwiniętych ustawieniach
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** pod przełącznikiem „Ustawienia” widoczne są spodziewany termin wygryzienia, spodziewany termin unasiennienia oraz kolor i numer opalitka, gdy matka ma opalitek

#### Scenario: Aktualizacja po zmianie w ustawieniach
- **WHEN** użytkownik zmieni datę lub dane opalitka w rozwiniętych ustawieniach
- **THEN** podsumowanie pod przełącznikiem pokazuje nowe wartości bez dodatkowego zapisu

#### Scenario: Brak opalitka
- **WHEN** matka w uliku weselnym nie ma opalitka
- **THEN** podsumowanie pokazuje informację „Brak opalitka” bez pustego koloru i numeru

#### Scenario: Brak wartości daty
- **WHEN** spodziewany termin wygryzienia lub unasiennienia nie jest ustawiony
- **THEN** podsumowanie pokazuje czytelny placeholder zamiast pustego pola

#### Scenario: Edycja pozostaje w ustawieniach
- **WHEN** użytkownik rozwinie ustawienia ulika weselnego
- **THEN** edytowalne pola dat i opalitka nadal znajdują się w zwijanej treści ustawień
- **AND** podsumowanie pod przełącznikiem pozostaje tylko do odczytu

### Requirement: Brak dodatkowych nagłówków grup w szczegółach ulika weselnego
Widok szczegółów ulika weselnego SHALL NOT renderować nagłówków „Dane Uliku Weselnego” ani „Stan i Matka Pszczela”. Ich treść, w tym bieżący stan i akcje zmiany stanu, SHALL pozostać dostępna.

#### Scenario: Nagłówki nie są widoczne
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** w widoku nie ma tekstów „Dane Uliku Weselnego” ani „Stan i Matka Pszczela”

#### Scenario: Treść i akcje pozostają dostępne
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** bieżący stan ulika oraz przyciski zmiany stanu pozostają widoczne i aktywne

### Requirement: Odstęp między bieżącym stanem a akcjami zmiany stanu
W widoku szczegółów ulika weselnego pionowy odstęp między bieżącym stanem a pierwszym przyciskiem zmiany stanu SHALL być równy odstępowi między kolejnymi przyciskami zmiany stanu.

#### Scenario: Równy odstęp
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** odległość między bieżącym stanem a pierwszym przyciskiem zmiany stanu jest taka sama jak odległość między sąsiednimi przyciskami zmiany stanu
