# Spec Delta: Publiczna strona startowa przed logowaniem

## Purpose

Publiczna strona startowa BeeLog wyjaśnia niezalogowanym odwiedzającym, czym jest projekt i jakie funkcje oferuje, udostępnia publiczny katalog pasiek oraz prowadzi do logowania, bez ujawniania danych prywatnych.

## ADDED Requirements

### Requirement: Landing przed logowaniem pod adresem `/`

Aplikacja SHALL wyświetlać niezalogowanemu użytkownikowi publiczną stronę startową pod `/`. Strona SHALL zawierać zakładki „O projekcie” i „Nasze pasieki” oraz SHALL domyślnie otwierać „O projekcie”. Zalogowany użytkownik wchodzący na `/` SHALL nadal widzieć główny widok aplikacji, a nie landing.

#### Scenario: Anonimowe wejście na stronę główną
- **WHEN** niezalogowany użytkownik otwiera `/`
- **THEN** widzi publiczną stronę startową z aktywną zakładką „O projekcie”
- **AND** widzi nagłówek z brandem BeeLog, obiema zakładkami i przyciskiem „Zaloguj się” w prawym górnym rogu

#### Scenario: Zalogowany użytkownik omija landing
- **WHEN** zalogowany użytkownik otwiera `/`
- **THEN** aplikacja wyświetla jego główny widok zamiast publicznej strony startowej

#### Scenario: Bezpośrednie wejście na zakładkę katalogu
- **WHEN** niezalogowany użytkownik otwiera `/nasze-pasieki`
- **THEN** landing otwiera się z aktywną zakładką „Nasze pasieki” i widocznym katalogiem

#### Scenario: Historia przeglądarki między zakładkami
- **WHEN** użytkownik przełącza się między „O projekcie” a „Nasze pasieki” i użyje przycisku wstecz lub dalej
- **THEN** adres i aktywna zakładka wracają do właściwego stanu bez przeładowania strony

---

### Requirement: Publiczny nagłówek z zakładkami i logowaniem

Na publicznych trasach `/`, `/nasze-pasieki` i `/{slug}` aplikacja SHALL wyświetlać wspólny nagłówek: brand po lewej, zakładki „O projekcie” i „Nasze pasieki”, przycisk „Zaloguj się” w prawym górnym rogu. Aktywna zakładka SHALL być oznaczona stanem dostępnym dla technologii asystujących. Nagłówek SHALL być obsługiwalny klawiaturą i SHALL nie powodować poziomego przewijania na ekranie o szerokości 360 px.

#### Scenario: Aktywna zakładka jest rozpoznawalna
- **WHEN** użytkownik przegląda landing lub katalog
- **THEN** zakładka odpowiadająca bieżącej trasie ma wyróżnienie wizualne i atrybut `aria-current="page"`
- **AND** druga zakładka pozostaje klikalna

#### Scenario: Obsługa klawiaturą
- **WHEN** użytkownik nawiguje klawiaturą po publicznym nagłówku
- **THEN** może dojść do obu zakładek i przycisku logowania, a fokus jest wyraźnie widoczny
- **AND** aktywacja klawiszem Enter lub Space uruchamia wybraną akcję

#### Scenario: Wąski ekran telefonu
- **WHEN** niezalogowany użytkownik otwiera publiczny nagłówek na ekranie o szerokości od 360 px
- **THEN** brand, zakładki i przycisk logowania zawijają się lub układają czytelnie w dostępnej szerokości
- **AND** strona nie wymusza poziomego przewijania
- **AND** każdy element interaktywny ma cel dotykowy co najmniej 44 px

---

### Requirement: Zakładka „O projekcie”

Zakładka „O projekcie” SHALL przedstawiać krótki opis BeeLog oraz listę funkcjonalności dostępnych w aplikacji. Treść SHALL występować w języku polskim i angielskim zgodnie z wybranym językiem. Treść SHALL NOT przedstawiać funkcji planowanych jako dostępne.

#### Scenario: Opis projektu i funkcji
- **WHEN** niezalogowany użytkownik otwiera zakładkę „O projekcie”
- **THEN** widzi krótki opis projektu oraz listę funkcji, takich jak pasieki i ule, trutowiska, hodowla matek, praca w terenie, wydajność, publiczne profile i ustawienia
- **AND** każda wymieniona funkcja jest aktualnie dostępna w aplikacji

#### Scenario: Wersja angielska
- **WHEN** użytkownik ma zapisany język angielski
- **THEN** opis projektu, etykiety zakładek, przycisk logowania i treść funkcji są wyświetlane po angielsku

#### Scenario: Przełączenie zakładki
- **WHEN** użytkownik przebywający w katalogu wybierze „O projekcie”
- **THEN** aplikacja pokazuje opis projektu, a adres zmienia się na `/`

---

### Requirement: Zakładka „Nasze pasieki” z publicznym katalogiem

Zakładka „Nasze pasieki” SHALL osadzać dotychczasowy publiczny katalog profili pod `/nasze-pasieki`, obejmujący listę i mapę opublikowanych pasiek. Katalog SHALL nadal pobierać wyłącznie profile z `published == true`, SHALL ograniczać wynik do 100 profili i SHALL zachowywać dotychczasowe stany: ładowanie, pusty wynik i błąd. Wybór pozycji katalogu SHALL otwierać publiczny profil pod `/{slug}`.

#### Scenario: Katalog w zakładce
- **WHEN** niezalogowany użytkownik otwiera „Nasze pasieki”
- **THEN** widzi listę opublikowanych profili oraz mapę pasiek
- **AND** żaden profil nieopublikowany nie jest widoczny

#### Scenario: Przejście do profilu i powrót
- **WHEN** użytkownik wybiera pozycję katalogu, a następnie wraca przyciskiem wstecz
- **THEN** otwiera się publiczny profil pod `/{slug}`, a po powrocie katalog jest ponownie widoczny pod `/nasze-pasieki`

#### Scenario: Stan pusty lub błąd
- **WHEN** katalog nie zawiera opublikowanych profili albo odczyt kończy się błędem
- **THEN** użytkownik widzi dotychczasowy komunikat o braku profili albo błąd z możliwością ponowienia
- **AND** publiczny nagłówek i przycisk logowania pozostają dostępne

---

### Requirement: Wejście do logowania pod `/login`

Przycisk „Zaloguj się” SHALL prowadzić do ekranu logowania pod `/login`. Ekran logowania SHALL zachować dotychczasowy przycisk logowania Google oraz dostęp do polityki prywatności. Bezpośrednie wejście na `/login` SHALL działać dla niezalogowanego użytkownika, a powrót SHALL prowadzić do poprzedniej publicznej strony.

#### Scenario: Kliknięcie przycisku logowania
- **WHEN** niezalogowany użytkownik wybierze „Zaloguj się” w prawym górnym rogu
- **THEN** aplikacja otwiera `/login` z przyciskiem logowania Google i linkiem do polityki prywatności

#### Scenario: Powrót z logowania
- **WHEN** użytkownik będący na `/login` użyje przycisku wstecz przeglądarki
- **THEN** wraca do poprzedniej publicznej strony bez utraty stanu landingu

#### Scenario: Udane logowanie
- **WHEN** użytkownik zaloguje się przez Google na `/login`
- **THEN** aplikacja przechodzi do głównego widoku zalogowanego użytkownika

#### Scenario: Polityka prywatności z ekranu logowania
- **WHEN** niezalogowany użytkownik wybierze politykę prywatności na `/login`
- **THEN** otwiera się dotychczasowy dialog polityki prywatności

---

### Requirement: Wylogowanie wraca do trasy logowania

Po wylogowaniu aplikacja SHALL wyczyścić stan zalogowanego użytkownika i SHALL wyświetlić ekran logowania pod `/login`, aby adres był zgodny z widokiem i działała historia przeglądarki.

#### Scenario: Wylogowanie z menu
- **WHEN** zalogowany użytkownik wybierze „Wyloguj się”
- **THEN** aplikacja kończy sesję i wyświetla ekran logowania
- **AND** adres przeglądarki wskazuje `/login`

---

### Requirement: Spójność języka i trybu ciemnego

Wszystkie nowe elementy landingu i publicznego nagłówka SHALL obsługiwać język polski i angielski oraz tryb jasny i ciemny. Zmiana języka lub motywu SHALL natychmiast aktualizować etykiety i wygląd bez przeładowania strony.

#### Scenario: Tryb ciemny
- **WHEN** użytkownik ma włączony tryb ciemny i otwiera landing
- **THEN** nagłówek, zakładki, przycisk logowania i treść „O projekcie” mają czytelne kolory w ciemnym motywie
- **AND** aktywna zakładka pozostaje rozróżnialna

#### Scenario: Zmiana języka bez przeładowania
- **WHEN** użytkownik zmieni język na angielski lub polski
- **THEN** etykiety publicznego nagłówka i treść „O projekcie” zmieniają się na wybrany język

---

### Requirement: Brak nowych odczytów i ujawniania danych

Publiczna strona startowa SHALL NOT wykonywać nowych odczytów ani zapisów Cloud Firestore. Katalog SHALL korzystać z dotychczasowego zapytania o opublikowane profile, a landing SHALL NOT ujawniać danych prywatnych użytkowników, pasiek ani uli.

#### Scenario: Wejście na landing bez odczytu Firestore
- **WHEN** niezalogowany użytkownik otwiera `/`
- **THEN** aplikacja nie pobiera profili, pasiek ani innych dokumentów z Cloud Firestore

#### Scenario: Katalog pozostaje ograniczony do opublikowanych profili
- **WHEN** użytkownik otwiera zakładkę „Nasze pasieki”
- **THEN** zapytanie zwraca wyłącznie dokumenty z `published == true` i maksymalnie 100 wyników
- **AND** landing nie ujawnia adresów e-mail, identyfikatorów właścicieli ani danych uli
