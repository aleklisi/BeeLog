# Collapsible Hive Settings Specification

## Purpose

Zwijana sekcja „Ustawienia” ogranicza przewijanie w szczegółach ulików weselnych (`UlikDetailView`), zachowując szybki dostęp do bieżącej pracy i danych konfiguracyjnych. Karta ula towarowego (`HiveDetailView`) zamiast zwijanych sekcji wykorzystuje pasek zakładek określony w specyfikacji `commercial-hive-detail-tabs`.

## Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ulika weselnego (`UlikDetailView`) SHALL udostępniać dokładnie jeden zwijany nagłówek **„Ustawienia”** obejmujący wszystkie pola konfiguracyjne ulika. Widok szczegółów ula towarowego (`HiveDetailView`) SHALL NOT używać zwijanych sekcji; jego treść SHALL być podzielona na zakładki określone w specyfikacji `commercial-hive-detail-tabs`.

#### Scenario: Jeden nagłówek ustawień
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widzi jeden zwinięty nagłówek „Ustawienia”
- **AND** w widoku nie ma osobnych nagłówków dla danych, matki, NFC ani ustawień zaawansowanych

#### Scenario: Rozwinięcie wszystkich ustawień
- **WHEN** użytkownik aktywuje nagłówek „Ustawienia” w widoku ulika weselnego
- **THEN** widzi wszystkie ustawienia dostępne w tym widoku
- **AND** ponowna aktywacja ukrywa wszystkie te ustawienia

#### Scenario: Praca operacyjna pozostaje widoczna
- **WHEN** ustawienia ulika są zwinięte
- **THEN** bieżący stan i akcje ulika pozostają poza zwijaną treścią
- **AND** historia stanów ulika pozostaje poza zwijaną treścią

#### Scenario: Ul towarowy ma zakładki zamiast zwijanych sekcji
- **WHEN** użytkownik otworzy szczegóły ula towarowego
- **THEN** widzi pasek zakładek z aktywną zakładką „Stan ula i notatki”
- **AND** nie widzi zwijanych nagłówków „Ustawienia”, „Przegląd do oceny”, „Ramka pracy” ani „Monitorowanie warrozy”

#### Scenario: Drugi nagłówek tylko przy włączonej ocenie
- **WHEN** użytkownik otworzy szczegóły ula towarowego z zaznaczoną flagą „Ul w ocenie” przy włączonej globalnej ocenie
- **THEN** na pasku zakładek widzi zakładkę „Ocena”
- **AND** nie widzi drugiego zwijanego nagłówka „Przegląd do oceny”

#### Scenario: Ocena poza zwijaną treścią ustawień
- **WHEN** użytkownik otworzy zakładkę „Ustawienia” ula z włączoną oceną
- **THEN** formularz oceny nie jest częścią tej zakładki
- **AND** formularz oceny jest osiągalny wyłącznie w zakładce „Ocena”

#### Scenario: Brak oceny w uliku weselnym
- **WHEN** użytkownik otworzy szczegóły ulika weselnego
- **THEN** widok nie zawiera nagłówka ani formularza „Przegląd do oceny”
- **AND** widok nadal ma dokładnie jeden nagłówek „Ustawienia”

### Requirement: Podział pól na sekcje
Wszystkie pola konfiguracyjne ulika weselnego SHALL należeć do jednej zwijanej sekcji „Ustawienia”, bez osobnych nagłówków grup. Pola konfiguracyjne ula towarowego SHALL należeć do zakładek „Matka” i „Ustawienia” określonych w `commercial-hive-detail-tabs`.

#### Scenario: Pola konfiguracyjne ulika
- **WHEN** użytkownik rozwinie ustawienia ulika
- **THEN** widzi nazwę, typ, terminy, dane matki i NFC dostępne dla tego ulika

#### Scenario: Pola konfiguracyjne ula
- **WHEN** użytkownik otworzy kartę ula towarowego
- **THEN** dane matki znajdują się w zakładce „Matka”
- **AND** pozostałe pola konfiguracyjne, w tym przełączniki funkcji na górze, znajdują się w zakładce „Ustawienia”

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
Nagłówki zwijanej sekcji ulika weselnego SHALL używać jasnozielonej stylistyki znanej z panelu Ustawień, z czytelnym tekstem, chevronem i spójnymi odstępami w trybie jasnym i ciemnym (`dark:`). Pasek zakładek ula towarowego SHALL używać stylistyki przełącznika podwidoków hodowli matek określonej w `commercial-hive-detail-tabs`.

#### Scenario: Wygląd nagłówka sekcji
- **WHEN** użytkownik wyświetla nagłówek sekcji ulika
- **THEN** ma on jasnozieloną powierzchnię, czytelny tekst, chevron oraz spójne odstępy z sekcjami Ustawień

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego w widoku ulika
- **THEN** nagłówek, chevron i rozwinięta treść mają czytelny kontrast i widoczny stan fokusu

#### Scenario: Spójność między ulem a ulikiem
- **WHEN** użytkownik porówna widok ula towarowego z widokiem ulika
- **THEN** ulik ma zwijany nagłówek z chevronem, a ul towarowy ma przyciski zakładek bez chevronów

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
Stan rozwinięcia jedynej sekcji ustawień ulika weselnego SHALL być sesyjny i SHALL NOT być zapisywany w Firestore ani `localStorage`. Stan zakładki ula towarowego SHALL być sesyjny na zasadach określonych w `commercial-hive-detail-tabs`.

#### Scenario: Brak trwałego zapisu
- **WHEN** użytkownik zmieni stan rozwinięcia ustawień ulika
- **THEN** aplikacja nie zapisuje tego stanu w danych użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset na innym szczególe
- **WHEN** użytkownik przejdzie do szczegółów innego ulika weselnego
- **THEN** sekcja „Ustawienia” jest zwinięta

### Requirement: Testy przełączania i zachowania danych
Testy SHALL potwierdzać jeden przełącznik zwijanych ustawień w widoku ulika oraz pasek zakładek w widoku ula towarowego, a także zachowanie wartości pól i brak zapisu przy samym przełączaniu.

#### Scenario: Jeden przełącznik i komplet ustawień
- **WHEN** uruchomione są testy widoków ula i ulika
- **THEN** testy potwierdzają jeden nagłówek ustawień i dostępność wszystkich pól ulika po jego rozwinięciu
- **AND** potwierdzają zakładki ula towarowego oraz że samo przełączenie nie zapisuje ani nie czyści danych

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
