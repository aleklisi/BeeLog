# Collapsible Hive Settings Specification

## Purpose

Zwijane sekcje ograniczają przewijanie w szczegółach uli i ulików weselnych, zachowując szybki dostęp do bieżącej pracy i danych konfiguracyjnych.

## Requirements

### Requirement: Niezależne zwijane sekcje w widoku ula i ulika
Widok szczegółów ula towarowego (`HiveDetailView`) oraz ulika weselnego (`UlikDetailView`) SHALL dzielić pola konfiguracyjne na niezależnie zwijane sekcje. Każda sekcja SHALL mieć własny stan rozwinięcia.

#### Scenario: Domyślnie wszystkie sekcje zwinięte
- **WHEN** użytkownik otworzy szczegóły ula lub ulika
- **THEN** wszystkie sekcje są zwinięte, a ich zawartość jest ukryta
- **AND** widoczne są nagłówki sekcji, dzięki czemu główna praca z ulem pozostaje na górze ekranu

#### Scenario: Rozwinięcie jednej sekcji
- **WHEN** użytkownik aktywuje nagłówek zwiniętej sekcji
- **THEN** zawartość tylko tej sekcji staje się widoczna
- **AND** pozostałe sekcje zachowują swój dotychczasowy stan

#### Scenario: Zwinięcie rozwiniętej sekcji
- **WHEN** użytkownik aktywuje nagłówek rozwiniętej sekcji
- **THEN** zawartość tej sekcji zostaje ukryta
- **AND** pozostałe sekcje pozostają bez zmian

#### Scenario: Kilka rozwiniętych sekcji jednocześnie
- **WHEN** użytkownik rozwinie dwie lub więcej sekcji
- **THEN** wszystkie rozwinięte sekcje pozostają widoczne jednocześnie
- **AND** aplikacja nie wymusza trybu akordeonu

#### Scenario: Wejście do innego ula
- **WHEN** użytkownik opuści szczegóły ula i otworzy inny ul lub ulik
- **THEN** stan rozwinięć jest resetowany i wszystkie sekcje są ponownie zwinięte

### Requirement: Podział pól na sekcje
Sekcje SHALL grupować pola w kolejności: dane podstawowe, matka, NFC oraz ustawienia zaawansowane. Zakres pól SHALL odpowiadać danym dostępnym w danym widoku.

#### Scenario: Sekcja danych podstawowych
- **WHEN** użytkownik rozwinie sekcję „Dane ula” lub „Dane ulika”
- **THEN** widzi nazwę, typ ula, typy ramek, liczbę ramek, pojemność, nadstawkę i liczbę korpusów, jeżeli występują w danym widoku

#### Scenario: Sekcja matki
- **WHEN** użytkownik rozwinie sekcję „Matka”
- **THEN** widzi pola obecności opalitka, koloru, numeru oraz pozostałe dane matki dostępne w widoku

#### Scenario: Sekcja NFC
- **WHEN** użytkownik rozwinie sekcję „NFC”
- **THEN** widzi link NFC, kod/tag NFC oraz akcję kopiowania lub przypisania tagu

#### Scenario: Sekcja ustawień zaawansowanych
- **WHEN** użytkownik rozwinie sekcję „Ustawienia zaawansowane”
- **THEN** widzi poławiacz pyłku, kolejność oraz pozostałe parametry techniczne dostępne w widoku

#### Scenario: Sekcja bez pól
- **WHEN** w danym widoku sekcja nie ma żadnego pola do wyświetlenia
- **THEN** aplikacja nie renderuje pustej sekcji

### Requirement: Zachowanie danych i brak niezamierzonego zapisu
Zwijanie i rozwijanie sekcji SHALL NOT modyfikować danych ula, SHALL NOT czyścić niezapisanych wartości pól i SHALL NOT wywoływać zapisu do Firestore.

#### Scenario: Wpisana wartość zachowana po zwinięciu
- **WHEN** użytkownik wpisze wartość w polu, a następnie zwinie sekcję i ją rozwinie
- **THEN** wpisana wartość nadal jest widoczna w polu

#### Scenario: Zaznaczenie checkboxa zachowane po zwinięciu
- **WHEN** użytkownik zmieni stan checkboxa w sekcji, a następnie zwinie i rozwinie sekcję
- **THEN** stan checkboxa pozostaje zmieniony

#### Scenario: Zwijanie nie zapisuje danych
- **WHEN** użytkownik zwinie lub rozwinie sekcję
- **THEN** aplikacja nie wysyła zapisu do Firestore i nie pokazuje komunikatu o zapisaniu zmian

#### Scenario: Zmiana danych w zwiniętej sekcji przez inne pole
- **WHEN** inne pole widoku zmieni wartość powiązaną z ukrytą sekcją
- **THEN** po rozwinięciu sekcja pokazuje aktualną wartość z modelu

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
Stan rozwinięcia sekcji SHALL być przechowywany wyłącznie w sesji aplikacji (`expandedHiveSections : List String`) i SHALL NOT być zapisywany w Firestore ani `localStorage`.

#### Scenario: Brak zapisu stanu sekcji
- **WHEN** użytkownik zmieni stan rozwinięcia sekcji
- **THEN** aplikacja nie zapisuje tej informacji w danych użytkownika ani w pamięci trwałej przeglądarki

#### Scenario: Reset po ponownym wejściu
- **WHEN** użytkownik odświeży stronę albo ponownie otworzy szczegóły ula
- **THEN** wszystkie sekcje są zwinięte zgodnie z domyślnym stanem

### Requirement: Testy przełączania i zachowania danych
Zmiana SHALL być pokryta testem jednostkowym stanu sekcji oraz testem E2E zwijania, rozwijania i zachowania danych.

#### Scenario: Test jednostkowy przełączania
- **WHEN** uruchomione są testy jednostkowe
- **THEN** pokrywają dodanie i usunięcie każdego klucza sekcji, niezależność sekcji oraz reset stanu przy wejściu do szczegółów

#### Scenario: Test E2E zwijania i danych
- **WHEN** uruchomiony jest test E2E widoku ula
- **THEN** test zwija i rozwija sekcje, wpisuje wartość, sprawdza jej zachowanie po zwinięciu oraz potwierdza brak zapisu przy przełączaniu

#### Scenario: Test E2E widoczności akcji
- **WHEN** uruchomiony jest test E2E widoku z akcjami zapisu/anulowania
- **THEN** test potwierdza, że akcje pozostają widoczne przy zwiniętych i rozwiniętych sekcjach
