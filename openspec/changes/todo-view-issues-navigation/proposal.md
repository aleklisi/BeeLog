# Change: Dodanie widoku „To-Do” z listą działań do zrobienia oraz nawigacją do ula lub serii hodowlanej

## Why
Podczas zarządzania pasieką i hodowlą matek pszczelarz potrzebuje jednego, zbiorczego widoku „To-Do”, w którym widzi wykryte problemy i zaległe czynności z krótkim opisem. Dziś sygnały są rozproszone po listach uli, ulików i serii, a przejście do właściwego miejsca wymaga ręcznego szukania. Jeden widok skraca czas reakcji i zmniejsza ryzyko pominięcia ważnego zadania.

## What Changes
- Dodanie widoku `TodoView` z automatycznie generowaną listą pozycji na podstawie istniejących danych; bez ręcznego CRUD w wersji 1.
- Źródła pozycji: ule towarowe, uliki weselne i serie hodowlane; pozycje znikają automatycznie po rozwiązaniu problemu.
- Pozycja zawiera: stabilny identyfikator, wagę (`krytyczny`/`ostrzeżenie`/`informacja`), tytuł, opis, cel (ul/ulik/seria/pasieczysko), termin i etykietę akcji.
- Sortowanie po wadze, terminie i nazwie; limit 200 pozycji; grupowanie po wadze.
- Nowa pozycja „To-Do” w menu głównym, zawsze widoczna dla zalogowanego użytkownika, z licznikiem pozycji krytycznych i ostrzeżeń.
- Kliknięcie pozycji przenosi do `HiveDetailView`, `UlikDetailView` albo `QueenRearingBatchView`; powrót wraca do `TodoView`.
- Pusty stan, tryb ciemny, i18n, obsługa mobilna i klawiaturowa.
- Zachowanie spójności z BeeLog (Elm MVU, Cloud Firestore, testy `make elm_test`, `make e2e_test`).

## Decisions

### Model danych pozycji
- Nowy typ `TodoItem` w `Types` (np. `Types.Todo`) z polami:
  - `id : String` — stabilny klucz pochodny, np. `hive:{apiaryId}:{hiveId}:no-queen`, `ulik:{apiaryId}:{ulikId}:mating`, `batch:{batchId}:deadline`;
  - `severity : TodoSeverity` — `TodoCritical | TodoWarning | TodoInfo`;
  - `title : String`, `description : String`;
  - `target : TodoTarget` — `TodoHive`, `TodoUlik`, `TodoBatch` albo `TodoApiary`;
  - `dueDate : Maybe String` — lokalna data `YYYY-MM-DD`;
  - `actionLabel : String`.
- Pozycje są wyliczane w pamięci i nie są zapisywane w Firestore. Brak ręcznego dodawania, edycji, odhaczania i odraczania w wersji 1.
- `id` nie może zależeć od kolejności listy ani od tłumaczenia; służy do stabilnego klucza w HTML i do deduplikacji.

### Reguły dla uli towarowych
- **Brak matki w żadnym korpusie** — waga `krytyczny`; dotyczy ula z niepustą listą korpusów, w której żaden korpus nie ma `hasQueen`. Termin: brak.
- **Zaległa inspekcja ponad 30 dni** — waga `ostrzeżenie`; podstawa to najnowszy znacznik czasu notatki ula (`lastNoteAt`). Termin = `lastNoteAt + 30 dni`. Jeżeli brak jakiejkolwiek notatki, reguła jest pomijana (brak punktu odniesienia).
- **Brak typu ramki** — waga `ostrzeżenie`; dla ula korpusowego pusty `frameType`, dla leżaka pusty `broodFrameType`, dla kombinowanego pusty `broodFrameType` albo pusty `superFrameType`, gdy `hasSuper` jest prawdziwe.
- Reguły nie tworzą pozycji dla uli, których dane są niekompletne w sposób uniemożliwiający ocenę (np. brak korpusów przy typie korpusowym).

### Reguły dla ulików weselnych
- **Bezmatek bez matecznika ponad 3 dni** — waga `krytyczny`; stan `bezmatek`, a od ostatniego wpisu historii ze stanem `bezmatek` minęło więcej niż 3 dni. Jeżeli historia jest pusta, reguła jest pomijana.
- **Matecznik po terminie wygryzienia** — waga `ostrzeżenie`; stan `z_matecznikiem` i `expectedHatchDate` dzisiaj lub wcześniej. Termin = `expectedHatchDate`.
- **Matka nieunasienniona po terminie unasiennienia** — waga `ostrzeżenie`; stan `matka_wygryziona` i `expectedMatingDate` dzisiaj lub wcześniej. Termin = `expectedMatingDate`.
- **Przekroczony deadline 30 dni od wygryzienia** — waga `krytyczny`; stan `z_matecznikiem` lub `matka_wygryziona` i więcej niż 30 dni od `expectedHatchDate`. Termin = `expectedHatchDate + 30 dni`.
- **Matka unasienniona gotowa do przeniesienia** — waga `informacja`; stan `matka_czerwi` (UNC) i `expectedMatingDate` dzisiaj lub wcześniej. Termin = `expectedMatingDate`.
- Reguły ulików korzystają z istniejącej funkcji `Views.Trutowisko.ulikAttentionReasons` oraz jej helperów dat; nie duplikujemy logiki progów. Dla stanu `bezmatek` nie tworzymy dodatkowo pozycji „brak matki”, aby uniknąć duplikatu z regułą 3 dni.

### Reguły dla hodowli matek
- **Zaległe lub pilne następne działanie serii** — waga `krytyczny`, gdy termin minął; `ostrzeżenie`, gdy termin przypada w ciągu najbliższych 24 godzin. Termin i opis pochodzą z `QueenRearing.Domain.nextAction`/`batchActionAlert`.
- **Przekroczony `deadlineEpoch`** — waga `krytyczny`; jeżeli `deadlineEpoch` jest wcześniejszy niż bieżący epoch, a reguła następnego działania nie utworzyła już pozycji dla tej serii, powstaje pozycja z terminem z deadline'u.
- **Seria bez kompletnych zasobów** — waga `ostrzeżenie`; dotyczy statusów aktywnych:
  - `W_STARTERZE`: brak startera, reproduktorki lub ramki hodowlanej;
  - `W_FINISHERZE`: brak finishera, reproduktorki lub ramki hodowlanej;
  - `W_CIEPLARCE`: brak listwy cieplarki, reproduktorki lub ramki hodowlanej.
  Serie `ZAPLANOWANA` są pomijane, ponieważ mogą być celowo niekompletne.
- Pozycje z ustawień (np. brak skonfigurowanej linii) są pomijane w wersji 1.

### Waga, sortowanie i limit
- Kolejność wag: `krytyczny` → `ostrzeżenie` → `informacja`.
- W obrębie wagi: rosnąco po `dueDate` (pozycje bez terminu na końcu), następnie alfabetycznie po tytule (bez uwzględniania wielkości liter).
- Po sortowaniu lista jest ograniczana do 200 pozycji; jeżeli wykryto więcej, widok pokazuje informację „Pokazano 200 z N”.
- Pozycje są grupowane po wadze z nagłówkami grup i licznikami. Deduplikacja po `id` odbywa się przed sortowaniem.

### Menu i licznik
- `TodoView` jest nową pozycją menu głównego, zawsze widoczną dla zalogowanego użytkownika — także gdy wszystkie moduły opcjonalne są wyłączone.
- Pozycja menu znajduje się po pozycjach modułów, a przed Ustawieniami i Wylogowaniem.
- Badge pokazuje liczbę pozycji `krytyczny + ostrzeżenie`; `informacja` nie jest wliczana. Gdy liczba wynosi 0, badge jest ukryty; powyżej 99 wyświetla „99+”.
- Badge ma dostępną etykietę (np. „To-Do, 3 pilne zadania”) i nie jest jedynym nośnikiem informacji — liczba jest też widoczna w widoku.

### Nawigacja i powrót
- Kliknięcie pozycji celu `TodoHive` otwiera `HiveDetailView` z `apiaryId`, `hiveId` i `hiveName`.
- `TodoUlik` otwiera `UlikDetailView` z `apiaryId`, `ulikId` i `ulikName`.
- `TodoBatch` otwiera `QueenRearingBatchView` z identyfikatorem serii używanym przez istniejący widok.
- `TodoApiary` otwiera listę uli lub ulików odpowiedniego pasieczyska (w zależności od typu pasieczyska).
- Przed nawigacją aplikacja zapisuje `todoReturnView = Just TodoView` (lub równoważny znacznik). Przycisk powrotu w widoku szczegółów sprawdza ten znacznik i wraca do `TodoView`, po czym go czyści.
- Jeżeli użytkownik opuści widok szczegółów inną ścieżką, znacznik powrotu jest czyszczony, aby nie wpływał na późniejszą nawigację.

### Wydajność i wczytywanie danych
- Lista jest wyliczana na żądanie przy wejściu do `TodoView` i po zmianie istotnych danych, a nie przy każdym komunikacie.
- Wymagane kolekcje (`apiaries`, `hives`, `uliki`, `queenRearingData`) są wczytywane, jeżeli nie są jeszcze dostępne.
- Do łączenia danych używamy `Dict` po `id` (reproduktorki, pasieczyska, ule, uliki), aby uniknąć zagnieżdżonych `List.filter` i złożoności `O(n²)`.
- Najnowszy znacznik notatki ula (`lastNoteAt`) jest potrzebny tylko dla reguły inspekcji; jeżeli nie da się go tanio wczytać, reguła jest pomijana, a pozostałe pozycje nadal działają.

### Interfejs
- Lista jest czytelna w trybie jasnym i ciemnym (`dark:`), w pełni przetłumaczona (PL/EN), obsługiwana klawiaturą i wygodna na ekranach dotykowych.
- Każda pozycja ma widoczną wagę (kolor + etykietę/ikonę), tytuł, opis, termin i etykietę akcji; sama informacja o wadze nie może opierać się wyłącznie na kolorze.
- Pusty stan rozróżnia brak problemów od braku wczytanych danych.

### Testy
- Testy jednostkowe z fixtures dla każdej reguły, sortowania, limitu 200, deduplikacji i licznika badge.
- Test E2E: wejście z menu, badge, kliknięcie pozycji ula/ulika/serii, powrót do `TodoView`, pusty stan.
- Reguły współdzielone (`ulikAttentionReasons`, `Domain.nextAction`) pozostają bez zmian; testy potwierdzają, że To-Do ich nie modyfikuje.

## Impact
- Affected specs: `todo-view-issues-navigation`; pośrednio `main-navigation` (nowa pozycja i badge), `queen-rearing`, `mating-apiaries`, `hives`.
- Affected code: `Types.Core` (`ViewState`, `Model`, znacznik powrotu), nowy `Types.Todo` lub moduł domenowy, `Main.elm` (menu, nawigacja, wczytywanie), nowy widok `Views.Todo`, `I18n.elm`, style Tailwind `dark:`, testy `make elm_test` i `make e2e_test`.
