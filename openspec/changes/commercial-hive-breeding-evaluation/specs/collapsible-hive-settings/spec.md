# Spec: Zwijane sekcje ustawień — rozszerzenie o ocenę hodowlaną

## MODIFIED Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ula towarowego (`HiveDetailView`) oraz ulika weselnego (`UlikDetailView`) SHALL udostępniać dokładnie jeden zwijany nagłówek **„Ustawienia”**. Wszystkie pola konfiguracyjne widoku SHALL być zawarte w jego treści. Dodatkowo, wyłącznie w widoku ula towarowego, gdy globalna ocena hodowlana jest włączona, a ul ma zaznaczoną flagę **„Ul w ocenie”**, widok SHALL udostępniać drugi, niezależny zwijany nagłówek **„Przegląd do oceny”** umieszczony pod sekcją „Ustawienia”, poza jej zwijaną treścią. Pola formularza oceny SHALL NOT być traktowane jako pola konfiguracyjne ustawień. Widok ulika weselnego SHALL NOT renderować sekcji „Przegląd do oceny”.

#### Scenario: Jeden nagłówek ustawień
- **WHEN** użytkownik otworzy szczegóły ula lub ulika
- **THEN** widzi jeden zwinięty nagłówek „Ustawienia”
- **AND** w widoku nie ma osobnych nagłówków dla danych, matki, NFC ani ustawień zaawansowanych

#### Scenario: Rozwinięcie wszystkich ustawień
- **WHEN** użytkownik aktywuje nagłówek „Ustawienia”
- **THEN** widzi wszystkie ustawienia dostępne w danym widoku
- **AND** ponowna aktywacja ukrywa wszystkie te ustawienia

#### Scenario: Praca operacyjna pozostaje widoczna
- **WHEN** ustawienia są zwinięte
- **THEN** edytor korpusów, notatki oraz bieżący stan i akcje ulika pozostają poza zwijaną treścią
- **AND** historia stanów ulika pozostaje poza zwijaną treścią

#### Scenario: Drugi nagłówek tylko przy włączonej ocenie
- **WHEN** użytkownik otworzy szczegóły ula towarowego z zaznaczoną flagą „Ul w ocenie” przy włączonej globalnej ocenie
- **THEN** widzi nagłówek „Ustawienia” oraz drugi nagłówek „Przegląd do oceny”
- **AND** nagłówek „Przegląd do oceny” znajduje się pod sekcją „Ustawienia” i nie jest jej częścią

#### Scenario: Ocena poza zwijaną treścią ustawień
- **WHEN** użytkownik zwinie sekcję „Ustawienia” w ulu z włączoną oceną
- **THEN** sekcja „Przegląd do oceny” pozostaje widoczna
- **AND** formularz oceny nie jest duplikowany wewnątrz sekcji „Ustawienia”

#### Scenario: Brak oceny w uliku weselnym
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie zawiera nagłówka ani formularza „Przegląd do oceny”
- **AND** widok nadal ma dokładnie jeden nagłówek „Ustawienia”
