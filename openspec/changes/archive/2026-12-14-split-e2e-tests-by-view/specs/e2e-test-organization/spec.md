# Spec Delta: Organizacja testów E2E per widok

## Purpose
Testy Playwright są zorganizowane w pliki odpowiadające widokom aplikacji (`ViewState` i podwidokom hodowli matek), współdzielą helpery sesji i danych, a każdy scenariusz E2E jest powiązany ze scenariuszem OpenSpec, który sprawdza. Istniejące monolity są podzielone bez zmiany asercji, a braki pokrycia są dopisywane według jawnego katalogu dodatkowych scenariuszy.

## ADDED Requirements

### Requirement: Plik E2E odpowiada jednemu widokowi
Każdy plik testów E2E SHALL mieć jeden główny widok: konstruktor `ViewState` albo jeden podwidok `QueenRearingSubView`, w katalogu `e2e/views/<grupa>/`. Testy przekrojowe SHALL mieszkać w `e2e/cross-cutting/`; plik widoku SHALL NOT zawierać jako wątku pobocznego asercji o obcym widoku poza krokami dojścia do widoku docelowego.

#### Scenario: Plik hodowli matek dotyczy jednego podwidoku
- **WHEN** przeglądany jest plik `e2e/views/queen-rearing/batches.spec.js`
- **THEN** zawiera wyłącznie scenariusze listy serii hodowlanych (tworzenie, start, filtry, sortowanie, alerty)
- **AND** scenariusze kalendarza, zasobów, dostępności, zestawień i eksportu znajdują się w osobnych plikach tego samego katalogu

#### Scenario: Scenariusz przekrojowy nie jest ukryty w pliku widoku
- **WHEN** scenariusz sprawdza zachowanie niezależne od bieżącego widoku (np. zgodę cookies, analitykę, historię nawigacji)
- **THEN** znajduje się w `e2e/cross-cutting/`
- **AND** plik widoku odwołuje się do niego co najwyżej w macierzy pokrycia w `e2e/README.md`

### Requirement: Widok da się uruchomić i przeglądać niezależnie
Każdy plik widoku SHALL dać się uruchomić samodzielnie przez `make e2e_test` z selekcją ścieżki (np. `make e2e_test PLAYWRIGHT_ARGS="e2e/views/queen-rearing/batches.spec.js"`) bez uruchamiania pozostałych plików i bez zależności od kolejności wykonania innych plików.

#### Scenario: Selektywne uruchomienie jednego widoku
- **WHEN** deweloper uruchamia `make e2e_test PLAYWRIGHT_ARGS="e2e/views/mating/ulik-detail.spec.js"`
- **THEN** wykonują się wyłącznie testy karty ulika weselnego
- **AND** wynik nie zależy od tego, czy wcześniej uruchomiono inne pliki

#### Scenario: Awaria jednego widoku wskazuje plik widoku
- **WHEN** test w pliku widoku zawiedzie w CI
- **THEN** nazwa pliku i tytuł testu wskazują widok oraz scenariusz, którego dotyczy awaria
- **AND** pozostałe widoki da się uruchomić niezależnie w celu potwierdzenia izolacji błędu

### Requirement: Powiązanie scenariusza E2E ze scenariuszem OpenSpec
Każdy plik widoku SHALL deklarować, które specyfikacje i wymagania z `openspec/specs/` pokrywa, przez adnotację Playwright typu `openspec` wskazującą ścieżkę specyfikacji i nazwę wymagania. Macierz w `e2e/README.md` SHALL dla każdego wymagania każdej specyfikacji wskazywać poziom pokrycia: E2E (z plikiem widoku), test jednostkowy Elm, `make rules_test` albo ręczne oznaczenie z uzasadnieniem.

#### Scenario: Test wskazuje sprawdzany scenariusz OpenSpec
- **WHEN** czytelnik otwiera test przejścia ulika weselnego do stanu PNU
- **THEN** test lub jego blok `describe` niesie adnotację wskazującą `openspec/specs/mating-apiaries/spec.md` i wymaganie o automatycznym wejściu w PNU
- **AND** wiersz macierzy w `e2e/README.md` łączy to wymaganie z tym plikiem testu

#### Scenario: Wymaganie bez pokrycia E2E jest jawnie sklasyfikowane
- **WHEN** wymaganie specyfikacji dotyczy reguł Firestore (np. `firestore-access-control`)
- **THEN** macierz klasyfikuje je jako `make rules_test`, a nie jako E2E
- **AND** uzasadnienie wskazuje, że tryb E2E (`window.__E2E__`) omija reguły

#### Scenario: Brakujące pokrycie jest widoczne przed scaleniem
- **WHEN** do specyfikacji dodano nowe wymaganie bez testu na żadnym poziomie
- **THEN** macierz nie zawiera dla niego wiersza z pokryciem
- **AND** braki są dopisane do macierzy jako jawne luki z właścicielem-zmianą, a nie pominięte milcząco

### Requirement: Współdzielone helpery sesji i danych testowych
Setup sesji testowej (tryb `__E2E__`, podmienione Google GSI, obsługa banera zgód, reset `__E2E_STATE__`, logowanie użytkownika testowego) oraz fabryki danych (pasieczysko, ul, ulik, notatka, seria hodowlana, zasoby) i parser CSV SHALL mieszkać we współdzielonych modułach `e2e/helpers/` importowanych przez pliki widoków. Pliki widoków SHALL NOT kopiować własnej implementacji stubu GSI ani bloków zgód.

#### Scenario: Jeden helper logowania dla wszystkich widoków
- **WHEN** dowolny plik widoku potrzebuje zalogowanego użytkownika testowego
- **THEN** korzysta z helpera sesji z `e2e/helpers/`
- **AND** tekst przycisku zgody „Tylko niezbędne” występuje w repozytorium testów w dokładnie jednym miejscu pomocniczym

#### Scenario: Fabryka danych zamiast przepisywanych seedów
- **WHEN** test potrzebuje pasieczyska towarowego z ulami o znanym stanie
- **THEN** buduje je fabryką z `e2e/helpers/`, a nie ręcznie przepisanym obiektem JSON w teście
- **AND** fabryka dostarcza komplet wymaganych przez dekodery pól z sensownymi wartościami domyślnymi

### Requirement: Podział monolitów bez zmiany asercji
Przenoszenie istniejących testów do plików per widok SHALL zachować tytuły testów, selektory, kroki i asercje 1:1. Liczba testów po każdej fazie podziału SHALL NOT być mniejsza niż przed fazą, a niezmienione scenariusze SHALL NOT być przepisywane „przy okazji”.

#### Scenario: Podział pliku hodowli matek zachowuje wszystkie scenariusze
- **WHEN** `e2e/queen-rearing.spec.js` zostanie podzielony na pliki podwidoków
- **THEN** każdy z dotychczasowych 16 testów istnieje w pliku swojego podwidoku pod tym samym tytułem
- **AND** `make e2e_test` przechodzi w całości po podziale

#### Scenario: Zmiana asercji wymaga osobnego uzasadnienia
- **WHEN** w trakcie przenoszenia konieczna jest zmiana kroku lub asercji
- **THEN** zmiana jest opisana w opisie zmiany z przyczyną (np. usunięty pomocniczy wątek obcego widoku)
- **AND** nie jest łączona z dodawaniem nowych scenariuszy w tej samej fazie

### Requirement: Dodatkowe scenariusze pokrywają jawne luki per widok
Po przeniesieniu istniejących testów każdy plik widoku SHALL dostać dodatkowe scenariusze z katalogu w `design.md` tej zmiany, co najmniej priorytetu P0 dla widoków dotkniętych tymi lukami: rzeczywistą walidację formularzy, przepływ wylogowania, zimne wejścia deep-link/NFC i nieznane trasy, stany puste odróżnialne od pustych wyników filtra, propagację ustawień do widoków-konsumentów, zamykanie modali klawiszem Escape z powrotem fokusu, oraz smoke językowy PL/EN i trybu ciemnego.

#### Scenario: Walidacja formularza jest testowana w widoku formularza
- **WHEN** użytkownik zapisuje pasieczysko, ul albo ulik z pustą nazwą lub serię hodowlaną z liczbą wylęgniętych większą od przyjętych
- **THEN** właściwy plik widoku zawiera scenariusz odrzucenia zapisu z komunikatem błędu
- **AND** modal pozostaje otwarty z zachowanymi polami formularza

#### Scenario: Wylogowanie zamyka dostęp do widoków chronionych
- **WHEN** zalogowany użytkownik testowy klika wylogowanie
- **THEN** aplikacja wraca do widoku logowania/landingu
- **AND** żaden widok chroniony nie jest widoczny, a ponowne wejście wymaga ponownego zalogowania

#### Scenario: Zimne wejście na nieznaną trasę nie zawiesza aplikacji
- **WHEN** użytkownik otwiera nieistniejący slug profilu publicznego albo nieznaną ścieżkę publiczną
- **THEN** aplikacja pokazuje fallback (landing albo komunikat) zamiast pustego ekranu
- **AND** scenariusz znajduje się w pliku widoku publicznego, którego dotyczy

### Requirement: Izolacja stanu między plikami widoków
Każdy plik widoku SHALL izolować stan: unikalny identyfikator użytkownika testowego (albo jawny reset `__E2E_STATE__` przed każdym testem), brak zależności od kolejności plików oraz brak zapisywania współdzielonych plików poza raportami Playwrighta.

#### Scenario: Dwa pliki widoków uruchomione w dowolnej kolejności
- **WHEN** pliki `commercial/hive-list.spec.js` i `mating/ulik-list.spec.js` są uruchamiane w odwrotnej kolejności niż zwykle
- **THEN** oba przechodzą bez zmiany asercji
- **AND** żaden nie wymaga danych przygotowanych przez drugi

### Requirement: Nowa funkcja widoku powstaje z testem E2E w pliku widoku
Zmiana OpenSpec dodająca lub zmieniająca widok albo podwidok SHALL w tym samym zakresie zawierać zadania dopisania lub aktualizacji scenariuszy E2E w pliku tego widoku (albo jawne uzasadnienie pokrycia na poziomie Elm/`rules_test`/ręcznym w macierzy). Nowy widok SHALL powstawać razem z nowym plikiem E2E.

#### Scenario: Nowy podwidok hodowli matek ma własny plik testów
- **WHEN** zmiana funkcjonalna dodaje nowy podwidok do `QueenRearingView`
- **THEN** w tej samej zmianie powstaje plik w `e2e/views/queen-rearing/` dla tego podwidoku
- **AND** macierz w `e2e/README.md` zawiera wiersze łączące nowe wymagania z tym plikiem

### Requirement: Bramki walidacji po każdej fazie
Każda faza podziału i każdy batch dodatkowych scenariuszy SHALL kończyć się zielonym `make e2e_test` oraz — dla artefaktów OpenSpec i macierzy — `make test_openspec`. Pełna suita `make all_test` SHALL przechodzić przed archiwizacją zmiany, a `make elm_test` SHALL pozostać bez zmian, ponieważ zmiana nie dotyka kodu aplikacji.

#### Scenario: Faza podziału jest merge'owalna osobno
- **WHEN** faza dzieląca jeden widok jest zakończona
- **THEN** `make e2e_test` przechodzi w całości, w tym dla pozostałych, jeszcze nieprzeniesionych plików
- **AND** stare i nowe pliki nie dublują tego samego scenariusza po zakończeniu fazy
