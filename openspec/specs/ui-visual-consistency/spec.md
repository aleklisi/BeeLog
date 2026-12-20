# ui-visual-consistency Specification

## Purpose
Ujednolicony wygląd i interakcje powtarzających się elementów UI we wszystkich widokach BeeLog, oparty na wspólnym module `Ui.Components` i klasach `.ui-*`. (TBD — Update Purpose after archive)

## Requirements

### Requirement: Wspólny katalog komponentów i tokenów UI
Powtarzające się elementy interfejsu SHALL być renderowane przez wspólne komponenty z `Ui.Components` i/lub klasy `.ui-*` z `styles.css`, oparte na wspólnych tokenach wymiarów, odstępów, typografii, promieni i cieni. Katalog MUST obejmować przyciski, pola formularzy, karty, nagłówki, zakładki, grupy akcji, modale, tabele/listy, puste stany i badge.

#### Scenario: Widok korzysta ze wspólnych komponentów
- **WHEN** użytkownik otwiera dowolny widok aplikacji (prywatny lub publiczny)
- **THEN** przyciski, pola formularzy (input/select/textarea/etykieta), karty, nagłówki stron i sekcji, zakładki, modale, tabele/listy, puste stany i badge są renderowane z użyciem klas `ui-*` dostarczanych przez `Ui.Components` lub `styles.css`
- **AND** widok nie definiuje własnych, równoległych klas dla tych samych elementów

#### Scenario: Nowy element wspólny dostępny w katalogu
- **WHEN** w aplikacji pojawia się nowy powtarzalny element UI (np. zakładka, puste stan, badge)
- **THEN** ma on odpowiednik w `Ui.Components` i klasach `.ui-*` oraz wspólne tokeny wymiarów i odstępów

### Requirement: Ujednolicone role i hierarchia przycisków we wszystkich widokach
Przyciski o tej samej roli MUST używać tej samej klasy roli (`ui-btn-primary`, `ui-btn-secondary`, `ui-btn-neutral`, `ui-btn-destructive` oraz ról domenowych `ui-btn-nfc`, `ui-btn-voice`, `mating-state-*`) i mieć spójne wymiary, promień, typografię, odstępy oraz stany `hover`, `focus-visible`, `active` i `disabled` w całej aplikacji. Wyjątki domenowe MAY zachować odrębne kolory, ale MUST dziedziczyć wymiary i stany interakcji.

#### Scenario: Porównanie przycisków tej samej roli w różnych widokach
- **WHEN** użytkownik porównuje przycisk głównej akcji (np. zapisu) na liście pasieczysk, karcie ula, w ustawieniach i w widoku hodowli matek
- **THEN** wszystkie mają tę samą klasę roli `ui-btn-primary` (lub `save-action` jako alias tej roli), tę samą wysokość minimalną, promień i typografię
- **AND** stany `hover`, `focus-visible` i `disabled` wyglądają spójnie

#### Scenario: Zachowanie ról domenowych
- **WHEN** użytkownik widzi przycisk NFC, Voice lub przycisk zmiany stanu ulika weselnego
- **THEN** przycisk zachowuje swoją odrębną kolorystykę zgodną z istniejącymi specami
- **AND** jego wymiary, promień i widoczny fokus są spójne z pozostałymi przyciskami

#### Scenario: Brak bezpośredniego użycia legacy klas w widokach
- **WHEN** uruchomiono test strażniczy spójności
- **THEN** widoki nie definiują bezpośrednio zakazanych legacy klas przycisków/sekcji (`settings-primary-action`, `settings-secondary-action`, `settings-preference-action`, `settings-icon-destructive-action`, `secondary-action`, `destructive-action`, `qr-custom-btn`)
- **AND** aliasy `save-action`, `secondary-action` i `destructive-action` mogą być emitowane wyłącznie przez wspólny `Ui.Components`, jeśli wymagają ich istniejące selektory CSS lub kontrakty

### Requirement: Spójne pola formularzy i etykiety
Pola formularzy (input, select, textarea) MUST używać wspólnych klas `ui-input`, `ui-select`, `ui-textarea` oraz wspólnej etykiety `ui-label`, z jednolitą wysokością minimalną, paddingiem, promieniem, obramowaniem, stanem `focus` i obsługą trybu ciemnego. Etykiety MUST mieć spójne wyrównanie i odstęp od pola.

#### Scenario: Porównanie pól w formularzach różnych widoków
- **WHEN** użytkownik porównuje pola tekstowe i selecty w ustawieniach, modalu pasieczyska i formularzu hodowli matek
- **THEN** wszystkie mają klasę `ui-input`/`ui-select`/`ui-textarea`, tę samą wysokość minimalną i promień
- **AND** etykiety mają klasę `ui-label` i spójny odstęp od pola

#### Scenario: Pole w trybie ciemnym
- **WHEN** użytkownik korzysta z formularza w trybie ciemnym (`dark:`)
- **THEN** tło, obramowanie, tekst i pierścień fokusu pola są czytelne i spójne z pozostałymi widokami

### Requirement: Spójne karty, sekcje i nagłówki
Karty, podkarty, nagłówki stron i nagłówki sekcji MUST używać wspólnych klas (`ui-card`, `ui-subcard`, `ui-page-header`, `ui-section-header`) i wspólnych tokenów odstępów, promieni, obramowań i cieni. Hierarchia nagłówków MUST być taka sama w porównywalnych kontekstach.

#### Scenario: Porównanie kart i sekcji
- **WHEN** użytkownik przegląda karty pasieczysk, uli, zadań i zasobów hodowlanych
- **THEN** karty mają klasę `ui-card` (lub `ui-subcard` dla zagnieżdżonych), ten sam padding, promień, obramowanie i cień
- **AND** nagłówki stron i sekcji mają spójne marginesy i typografię

#### Scenario: Sekcja zwijana
- **WHEN** użytkownik widzi zwijaną sekcję w dowolnym widoku
- **THEN** nagłówek sekcji i przycisk zwijania mają wspólny wygląd, wysokość min. 44px oraz poprawną wartość `aria-expanded`

### Requirement: Spójne zakładki, modale, puste stany i badge
Zakładki, modale, komunikaty pustych stanów, tabele/listy i badge MUST używać wspólnych klas i mieć spójny wygląd (aktywna zakładka, tło i obramowanie modala, padding, typografia, stany puste) w całej aplikacji.

#### Scenario: Porównanie zakładek w różnych widokach
- **WHEN** użytkownik przełącza zakładki w widoku pasieki towarowej, trutowiska i karty ula
- **THEN** zakładki mają wspólną klasę i ten sam wygląd aktywnej oraz nieaktywnej zakładki, w tym stan `focus-visible` i `aria-selected`/`aria-current`

#### Scenario: Modal w różnych widokach
- **WHEN** użytkownik otwiera modal (np. nowego ula, potwierdzenia usunięcia, edycji profilu)
- **THEN** modal ma wspólną strukturę `ui-modal-backdrop`/`ui-modal-panel`, spójny padding, promień, cień i wewnętrzne przewijanie na wąskich ekranach

#### Scenario: Pusty stan listy
- **WHEN** lista lub sekcja nie ma danych
- **THEN** komunikat pustego stanu ma wspólną klasę `ui-empty-state` i spójny wygląd w każdym widoku

### Requirement: Zachowanie istniejącej palety i ról kolorów
Ujednolicenie MUST zachować obecną paletę kolorów i role zdefiniowane w `ui-theme-colors`, `app-branding` oraz specach widoków (kolory stanów ulików weselnych, kolory przycisków pasiek i uli, akcje destrukcyjne, akcje nawigacji). Zmiana MAY porządkować klasy i tokeny, ale MUST NOT zmieniać przypisania kolorów do ról ani kontrastu w trybie jasnym i ciemnym.

#### Scenario: Kolory ról pozostają bez zmian
- **WHEN** użytkownik porównuje wygląd akcji głównej, destrukcyjnej, NFC, Voice i stanów ulika weselnego przed i po zmianie
- **THEN** każda rola zachowuje dotychczasową kolorystykę i czytelny kontrast w obu motywach

#### Scenario: Tryb ciemny i jasny
- **WHEN** użytkownik przełącza motyw jasny/ciemny na dowolnym widoku
- **THEN** wszystkie wspólne komponenty mają spójne i czytelne kolory w obu motywach

### Requirement: Zachowanie funkcjonalności i kontraktów testowych
Ujednolicenie wyglądu MUST NOT zmieniać zachowania aplikacji: zdarzeń, walidacji, przepływów, routingu ani komunikatów i18n. Atrybuty `data-testid` MUST pozostać na elementach, które zachowują tę samą rolę; przy usunięciu redundantnego elementu jego test ID MAY zostać usunięty, a testy MUST sprawdzać nowy wzorzec interakcji. Istniejące testy Elm, E2E i OpenSpec MUST nadal przechodzić.

#### Scenario: Zachowane data-testid i etykiety istniejących akcji
- **WHEN** użytkownik lub test korzysta z akcji, która zachowuje tę samą rolę po zmianie
- **THEN** akcja nadal ma ten sam `data-testid`, tę samą etykietę i to samo działanie
- **AND** testy aktualizują selektory wyłącznie dla usuniętych elementów i potwierdzają nowy wzorzec interakcji

#### Scenario: Brak zmian w danych i uprawnieniach
- **WHEN** porównano zmiany w repozytorium
- **THEN** nie zmieniono modelu danych, `firestore.rules`, indeksów, portów JS ani routingu

### Requirement: Wszystkie widoki objęte migracją
Migracja MUST obejmować wszystkie widoki prywatne, publiczne i powierzchnie wspólne BeeLog. Każdy widok MUST importować `Ui.Components` i używać wspólnych klas dla przycisków, pól, kart i nagłówków.

#### Scenario: Audyt kompletności widoków
- **WHEN** uruchomiono test strażniczy lub audyt
- **THEN** każdy plik widoku w `frontend/src/Views/**/*.elm` (w tym pasieki, ule towarowe, trutowiska, uliki weselne, hodowla matek i zasoby, dostępność matek, wydajność, zadania, ustawienia, ustawienia pasiek/trutowisk, landing, logowanie, katalog publiczny, profil publiczny, polityka prywatności, 404, brak dostępu, błąd konfiguracji, nagłówek, powiadomienia, modale, baner zgody) importuje `Ui.Components`
- **AND** dla każdego widoku potwierdzono użycie wspólnych klas dla przycisków, pól, kart i nagłówków

#### Scenario: Widok publiczny spójny z panelem
- **WHEN** użytkownik porównuje przyciski, karty i pola na stronie publicznej (np. katalogu pasiek lub profilu publicznego) z odpowiadającymi elementami w panelu
- **THEN** elementy mają te same klasy ról i spójne wymiary, odstępy oraz stany interakcji

### Requirement: Testy i kryteria akceptacji spójności UI
Zmiana MUST zawierać testy weryfikujące wspólne komponenty i brak regresji: testy jednostkowe Elm dla `Ui.Components`, test strażniczy zakazanych legacy klas/importów oraz testy E2E/DOM potwierdzające wspólne klasy ról na reprezentatywnych widokach.

#### Scenario: Test strażniczy wykrywa regresję
- **WHEN** w widoku pojawi się zakazana legacy klasa przycisku/sekcji lub widok przestanie używać wspólnych komponentów
- **THEN** test strażniczy kończy się niepowodzeniem z informacją o pliku i klasie

#### Scenario: Testy wspólnych komponentów
- **WHEN** uruchomiono `make elm_test`
- **THEN** testy jednostkowe `Ui.Components` potwierdzają poprawne klasy ról, rozmiarów i nowych komponentów (zakładki, nagłówki sekcji, puste stany, badge)

#### Scenario: Testy E2E spójności
- **WHEN** uruchomiono `make e2e_test`
- **THEN** testy potwierdzają, że przyciski tej samej roli na reprezentatywnych widokach mają wspólną klasę `ui-btn-*`, a pola i karty odpowiednio `ui-input`/`ui-select` i `ui-card`

#### Scenario: Pełna walidacja
- **WHEN** uruchomiono `make test_openspec`
- **THEN** walidacja OpenSpec w trybie strict przechodzi

### Requirement: Spójne przeciąganie kart pasieczysk i uli
Zmiana kolejności pasieczysk i uli towarowych SHALL działać przez przeciąganie całej karty, bez osobnego widocznego uchwytu z sześcioma kropkami. Karta ula SHALL zachować obsługę klawiatury strzałkami oraz widoczny fokus, a jej pozostałe akcje (np. usuwanie i otwarcie szczegółów) SHALL nadal działać niezależnie od przeciągania.

#### Scenario: Przeciąganie ula towarowego
- **WHEN** użytkownik przeciąga kartę ula nad inną kartę w tej samej pasiece
- **THEN** kolejność uli zmienia się zgodnie z pozycją upuszczenia, tak jak na liście pasieczysk
- **AND** na karcie nie ma osobnego przycisku/uchwytu z sześcioma kropkami

#### Scenario: Reorder ula klawiaturą
- **WHEN** użytkownik ustawia fokus na karcie ula i naciska strzałkę w górę lub w dół
- **THEN** ul zmienia pozycję o jedno miejsce w odpowiednim kierunku
- **AND** fokus pozostaje widoczny, a akcje karty nadal są dostępne

#### Scenario: Akcje karty pozostają niezależne
- **WHEN** użytkownik aktywuje przycisk usuwania albo otwiera kartę ula
- **THEN** akcja nie rozpoczyna przeciągania ani nie wywołuje zmiany kolejności

### Requirement: Spójne układy i wspólne komponenty widoków
Powtarzające się komponenty i układy aplikacji SHALL korzystać ze wspólnych klas i komponentów `Ui.Components`, zachowując istniejący podział widoków, dostępność, treść, test IDs i zachowanie domenowe.

#### Scenario: Wspólny wzorzec komponentu na różnych widokach
- **WHEN** użytkownik przechodzi między widokami wykorzystującymi ten sam rodzaj akcji, karty, zakładki lub nagłówka
- **THEN** wspólny element zachowuje spójne wymiary, odstępy, role kolorów i stany interakcji
- **AND** widok nadal zachowuje swoje treści i akcje właściwe dla domeny

#### Scenario: Responsywność i ciemny motyw
- **WHEN** wspólny komponent jest wyświetlany na telefonie lub komputerze, w jasnym albo ciemnym motywie
- **THEN** treść mieści się w układzie widoku, fokus jest widoczny, a tekst i stany akcji pozostają czytelne
