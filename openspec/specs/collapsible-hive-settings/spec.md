# Collapsible Hive Settings Specification

## Purpose

Zwijane sekcje ograniczają przewijanie w szczegółach uli i ulików weselnych, zachowując szybki dostęp do bieżącej pracy i danych konfiguracyjnych.

## Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ula towarowego (`HiveDetailView`) oraz ulika weselnego (`UlikDetailView`) SHALL udostępniać dokładnie jeden zwijany nagłówek **„Ustawienia”** obejmujący wszystkie pola konfiguracyjne. Wyłącznie w widoku ula towarowego, przy włączonej ocenie hodowlanej i fladze ula **„Ul w ocenie”**, widok SHALL dodatkowo udostępniać niezależny zwijany nagłówek **„Przegląd do oceny”** pod sekcją „Ustawienia”, poza jej treścią.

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

### Requirement: Podział pól na sekcje
Wszystkie pola konfiguracyjne ula i ulika SHALL należeć do jednej sekcji „Ustawienia”, bez osobnych nagłówków grup.

#### Scenario: Pola konfiguracyjne ula
- **WHEN** użytkownik rozwinie ustawienia ula
- **THEN** widzi nazwę, typ, parametry ramek, dane matki, NFC i ustawienia zaawansowane dostępne dla tego ula

#### Scenario: Pola konfiguracyjne ulika
- **WHEN** użytkownik rozwinie ustawienia ulika
- **THEN** widzi nazwę, typ, terminy, dane matki i NFC dostępne dla tego ulika

### Requirement: Zachowanie danych i brak niezamierzonego zapisu
Zwijanie i rozwijanie wspólnej sekcji ustawień SHALL NOT modyfikować danych ula, SHALL NOT czyścić wartości pól i SHALL NOT wywoływać zapisu do Firestore.

#### Scenario: Wartość zachowana po zwinięciu
- **WHEN** użytkownik zmieni pole ustawień, zwinie sekcję i ponownie ją rozwinie
- **THEN** pole pokazuje aktualną wartość modelu

#### Scenario: Przełączenie bez zapisu
- **WHEN** użytkownik zwinie lub rozwinie ustawienia
- **THEN** aplikacja nie zapisuje danych do Firestore ani nie pokazuje komunikatu o zapisie

### Requirement: Akcje zapisu i anulowania pozostają widoczne
Jeżeli widok udostępnia akcje zapisu lub anulowania, SHALL umieszczać je poza zwijaną treścią, w pasku akcji widocznym niezależnie od stanu sekcji.

#### Scenario: Pasek akcji przy zwiniętych sekcjach
- **WHEN** wszystkie sekcje są zwinięte, a widok ma akcje zapisu/anulowania
- **THEN** akcje pozostają widoczne i aktywne

#### Scenario: Pasek akcji przy rozwiniętych sekcjach
- **WHEN** użytkownik rozwinie sekcję
- **THEN** pasek akcji nadal jest widoczny i nie jest zasłaniany przez treść sekcji

#### Scenario: Sticky footer na wąskim ekranie
- **WHEN** widok jest otwarty na wąskim ekranie
- **THEN** pasek akcji pozostaje dostępny, a treść ma dolny odstęp, który zapobiega zasłonięciu ostatnich pól

### Requirement: Spójność wizualna z sekcjami Ustawień
Nagłówki zwijanych sekcji SHALL używać jasnozielonej stylistyki znanej z panelu Ustawień, z czytelnym tekstem, chevronem i spójnymi odstępami w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Wygląd nagłówka sekcji
- **WHEN** użytkownik wyświetla nagłówek sekcji
- **THEN** ma on jasnozieloną powierzchnię, czytelny tekst, chevron oraz spójne odstępy z sekcjami Ustawień

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** nagłówek, chevron i rozwinięta treść mają czytelny kontrast i widoczny stan fokusu

#### Scenario: Spójność między ulem a ulikiem
- **WHEN** użytkownik porówna zwijane sekcje ula i ulika
- **THEN** nagłówki, chevrony i sposób przełączania wyglądają tak samo

### Requirement: Dostępność i obsługa dotykowa
Nagłówek sekcji SHALL być przyciskiem dostępnym z klawiatury i czytników ekranu, SHALL mieć `aria-expanded` oraz SHALL zapewniać obszar aktywacji co najmniej 44 px.

#### Scenario: Wartość aria-expanded
- **WHEN** sekcja jest rozwinięta
- **THEN** jej nagłówek ma `aria-expanded="true"`
- **WHEN** sekcja jest zwinięta
- **THEN** jej nagłówek ma `aria-expanded="false"`

#### Scenario: Powiązanie nagłówka z treścią
- **WHEN** nagłówek sekcji jest renderowany
- **THEN** ma atrybut `aria-controls` wskazujący identyfikator treści sekcji

#### Scenario: Obsługa klawiatury
- **WHEN** użytkownik przeniesie fokus na nagłówek sekcji i naciśnie Enter lub Space
- **THEN** sekcja przełącza stan, a fokus pozostaje czytelny

#### Scenario: Obsługa dotykowa
- **WHEN** użytkownik korzysta z ekranu dotykowego
- **THEN** każdy nagłówek sekcji ma obszar aktywacji co najmniej 44 px i nie nachodzi na sąsiednie sekcje

### Requirement: Stan sesyjny bez trwałej persystencji
Stan rozwinięcia jedynej sekcji ustawień SHALL być sesyjny i SHALL NOT być zapisywany w Firestore ani `localStorage`.

#### Scenario: Brak trwałego zapisu
- **WHEN** użytkownik zmieni stan rozwinięcia ustawień
- **THEN** aplikacja nie zapisuje tego stanu w danych użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset na innym szczególe
- **WHEN** użytkownik przejdzie do szczegółów innego ula lub ulika
- **THEN** sekcja „Ustawienia” jest zwinięta

### Requirement: Testy przełączania i zachowania danych
Testy SHALL potwierdzać jeden przełącznik w każdym widoku, wspólne pokazywanie ustawień oraz zachowanie wartości i brak zapisu.

#### Scenario: Jeden przełącznik i komplet ustawień
- **WHEN** uruchomione są testy widoków ula i ulika
- **THEN** testy potwierdzają jeden nagłówek ustawień i dostępność wszystkich pól po jego rozwinięciu
- **AND** potwierdzają, że zwinięcie nie zapisuje ani nie czyści danych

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
