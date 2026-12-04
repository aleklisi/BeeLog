# Proposal

## Why
Hodowcy matek pszczelich w aplikacji BeeLog potrzebują szybkiego wglądu w to, ile matek z poszczególnych linii hodowlanych będzie dostępnych w konkretnych dniach sezonu. Dziś terminy trzeba sumować ręcznie na podstawie serii hodowlanych, ustawień i ulików weselnych, co jest podatne na błędy i utrudnia planowanie sprzedaży, wysyłek oraz odbioru przez klientów.

## What Changes
- Dodanie widoku `QueenAvailabilityView` dostępnego z nagłówka widoku Hodowli matek.
- Zestawienie dostępności matek w podziale na dzień i linię hodowlaną, z liczbą matek nieunasiennionych `(N)` i unasiennionych `(UNC)`.
- Domyślny zakres dat: najbliższe 30 dni; maksymalny zakres: 120 dni.
- Filtr wielokrotnego wyboru linii hodowlanych oraz tabela z możliwością rozwinięcia szczegółów serii.
- Opcjonalny eksport bieżącego zestawienia do CSV przez współdzielony mechanizm CSV ze zmiany `queen-rearing-csv-export`.
- Zachowanie spójności z ekosystemem BeeLog (Elm MVU, Cloud Firestore, tryb jasny i ciemny `dark:`, i18n, testy `make elm_test`, `make e2e_test`).

## Decisions

### Widok i nawigacja
- Nowy wariant `ViewState` o nazwie `QueenAvailabilityView`, otwierany przyciskiem „Dostępność matek” w nagłówku `QueenRearingView`, obok istniejących podwidoków (lista, kalendarz, zestawienia).
- Widok jest podwidokiem modułu hodowli matek, a nie osobną pozycją menu głównego. Powrót prowadzi do listy serii hodowlanych.
- Widok nie zapisuje nowych danych w Firestore — wszystkie wartości są wyliczane na podstawie już wczytanych `QueenRearingData`, ustawień użytkownika i `currentDate`.

### Zakres dat
- Domyślnie zakres obejmuje dzień bieżący i kolejne 29 dni (łącznie 30 dni) według lokalnej daty aplikacji.
- Użytkownik może zmienić początek i koniec zakresu; maksymalna długość zakresu wynosi 120 dni łącznie.
- Jeżeli koniec zakresu jest wcześniejszy niż początek, aplikacja normalizuje koniec do początku i nie pokazuje błędu blokującego.
- Daty wcześniejsze niż dzień bieżący są ukrywane w tabeli. Jeżeli cały wybrany zakres jest przeszły, widok pokazuje pusty stan z informacją o braku przyszłych terminów.
- Zakres jest przechowywany tylko w stanie sesji (`Model`), bez zapisu do Firestore.

### Wyliczanie dostępności
- Każda seria (`RepeatingBatch`) jest przypisywana do linii przez powiązaną matkę reproduktorkę (`BreederQueen`) i etykietę `breed ++ " " ++ line`. Serie bez znanej reproduktorki trafiają do wiersza „(brak linii)” zamiast być po cichu pomijane.
- Data `(N)` to oczekiwana data wygryzienia: `emergenceAt`, a jeśli brak — `graftedAt + emergenceDay` liczona przez istniejące helpery kalendarzowe.
- Data `(UNC)` to oczekiwana data unasiennienia: data `(N)` + `hatchingToMatingDays` z ustawień. Jeżeli brak `emergenceAt`, ale istnieje `isolationAt`, używane jest `isolationAt + hatchingToMatingDays`.
- Liczba matek dla serii to pierwsza dostępna wartość: `graftCount`, potem `acceptedCount`, potem `emergedCount`. Wartości są prezentowane jako planowane/oczekiwane, nie gwarantowane; aplikacja nie śledzi śmiertelności.
- Serie `ZAKONCZONA` są pomijane. Serie `ZAPLANOWANA`, `W_STARTERZE`, `W_FINISHERZE` i `W_CIEPLARCE` są uwzględniane, jeżeli da się wyliczyć właściwą datę.
- Ta sama seria wnosi swoją liczbę do wiersza `(N)` w dniu wygryzienia oraz do wiersza `(UNC)` w dniu unasiennienia. Suma w wierszu to `N + UNC` i nie jest interpretowana jako unikalna liczba matek w całym sezonie.

### Prezentacja
- Tabela jest grupowana po dniu, posortowana rosnąco po dacie, a w obrębie dnia po etykiecie linii.
- Kolumny: data, linia, liczba `(N)`, liczba `(UNC)`, suma. Wiersz dnia może być rozwinięty, aby pokazać serie składające się na liczby.
- Szczegóły serii pokazują numer serii, status, numer ula reproduktorki, datę wygryzienia/unasiennienia oraz użytą wartość licznika.
- Filtr linii to wielokrotny wybór; brak zaznaczonych linii oznacza wszystkie linie. Lista opcji pochodzi z aktywnych i nieaktywnych reproduktorek oraz z serii, aby nie ukrywać danych historycznych.
- Pusty stan występuje, gdy brak serii w zakresie, brak linii spełniających filtr albo cały zakres jest przeszły. Komunikat jest zależny od przyczyny.

### Format danych i czas
- Daty są przechowywane i porównywane jako lokalne stringi `YYYY-MM-DD`; nie wolno tworzyć dat przez `Date`/UTC, aby uniknąć przesunięcia dnia.
- Obliczenia korzystają z istniejących helperów `QueenRearing.Domain` (`addCalendarDays`, `formatDate`, `parseDate`) oraz `model.currentDate`.
- Strefa czasowa aplikacji jest strefą użytkownika; zapisana `timeZone` serii służy wyłącznie do prezentacji istniejących terminów, a nie do przeliczania dni kalendarzowych.

### Eksport i spójność
- Eksport CSV jest opcjonalny, widoczny dopiero po wdrożeniu i udostępnieniu modułu z `queen-rearing-csv-export`; korzysta z jego formatu (UTF-8 z BOM, separator `;`, cytowanie RFC 4180, CRLF).
- Eksport obejmuje wyłącznie widoczne, przyszłe wiersze po zastosowaniu filtra linii i zakresu dat.
- Interfejs działa w trybie jasnym i ciemnym (`dark:`), jest w pełni przetłumaczony (PL/EN), obsługuje klawiaturę i ekrany dotykowe.

### Testy
- Testy jednostkowe obejmują: domyślny zakres 30 dni, limit 120 dni, wyliczanie `(N)`/`(UNC)`, fallback liczników, pomijanie serii zakończonych, brak dryfu UTC oraz filtrowanie po wielu liniach.
- Test E2E obejmuje otwarcie widoku z Hodowli matek, zmianę zakresu, filtr linii, rozwinięcie szczegółów serii i powrót do listy serii.

## Capabilities

### New Capabilities

- `queen-line-daily-availability`: A read-only view of estimated queen-line availability by date.

### Modified Capabilities

None.

## Impact
- Affected specs: `queen-line-daily-availability`; pośrednio `queen-rearing` (nowy podwidok) i `main-navigation` (bez nowej pozycji menu).
- Affected code: `Types.Core` (`ViewState`, pola stanu widoku), `Main.elm` (nawigacja i komunikaty), `Views/QueenRearing.elm` (przycisk wejścia), nowy widok dostępności, `QueenRearing/Domain.elm` (helpery wyliczeń), `I18n.elm`, style Tailwind `dark:`, testy `make elm_test` i `make e2e_test`.

## Pytania i odpowiedzi

- Czy „linia” ma być identyfikowana wyłącznie przez `breed ++ " " ++ line`, czy docelowo potrzebny jest stabilny identyfikator linii słownikowej? Na teraz etykieta tekstowa jest wystarczająca, ale zmiana nazwy linii w ustawieniach zmieni grupowanie.
- Czy serie `ZAPLANOWANA` bez przypisanej ramki/reproduktorki powinny być widoczne w tabeli jako „(brak linii)”, czy całkowicie pomijane? Przyjęto wiersz „(brak linii)”, aby nie tracić danych, ale warto potwierdzić z użytkownikiem.
- Czy eksport CSV ma być widoczny od razu, czy dopiero po wdrożeniu `queen-rearing-csv-export`? W specyfikacji jest opcjonalny, więc może zostać ukryty do czasu udostępnienia współdzielonego modułu.

## Przyjęte rozstrzygnięcia

- Grupowanie używa tekstowego klucza `breed ++ " " ++ line`; stabilny identyfikator linii nie jest potrzebny dla tego podglądu.
- Serie `ZAPLANOWANA` bez przypisanej linii są widoczne w grupie `(brak linii)`.
- Eksport CSV jest ukryty do czasu wdrożenia i udostępnienia wspólnego modułu z `queen-rearing-csv-export`.
