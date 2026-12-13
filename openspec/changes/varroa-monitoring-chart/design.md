# Design: Monitorowanie warrozy w pasiece towarowej

## Context

See `proposal.md` for motivation and `specs/varroa-monitoring/spec.md` for requirements.

Obecny stan, który kształtuje rozwiązanie:

- `Hive` i `Apiary` są zdefiniowane w `frontend/src/Types/Core.elm`; dekodery uzupełniają brakujące pola domyślnymi wartościami w `frontend/src/Types/Decoders.elm`.
- Ustawienia użytkownika są zapisywane przez `jsSaveUserSettings` i odczytywane do pól `Model`. Sekcja „Pasieczyska towarowe” znajduje się w `frontend/src/Views/Settings.elm`.
- Notatki ula są podkolekcją `hives/{hiveId}/notes`, obsługiwaną przez porty `jsLoadNotes`, `jsSaveNote`, `jsUpdateNote` i `jsDeleteNote` w `frontend/src/index.js`. Reguły Firestore pozwalają właścicielowi pasieki na odczyt i zapis tej podkolekcji przez wildcard.
- Widok uli pasieki towarowej to `frontend/src/Views/PasieczyskoTowarowe.elm`; jest osadzony w `HiveListView`.
- Podwidoki hodowli matek są wzorcem UI: przyciski w jednym wierszu, aktywny przycisk w ciemnozielonym stylu, treść wybierana przez pole `Model` (`QueenRearingSubView`).
- W projekcie nie ma biblioteki wykresów. Wykres musi być czystym SVG w Elm, bez nowej zależności npm.
- Lista uli jest paginowana (`hivesHasMore`), więc podwidok warrozy nie może opierać się wyłącznie na aktualnie wczytanej stronie uli.

## Goals / Non-Goals

**Goals:**

- Dodać dwa poziomy opt-in (globalny i per ul) oraz metodę pomiaru na pasiekę.
- Zapisywać pomiar jako zwykłą notatkę, bez nowej kolekcji i bez nowych reguł Firestore.
- Pokazać w pasiece jeden wykres wielu serii z datami, kolorami, trendami wykładniczymi i filtrującą legendą.
- Zapewnić czyste, testowalne funkcje parsowania notatki, dopasowania trendu i skalowania osi.
- Zachować i18n PL/EN, tryb ciemny, obsługę klawiatury i responsywność.

**Non-Goals:**

- Nowy edytor pomiarów poza notatką, historia zmian pomiaru, cofanie i audyt.
- Konwersja jednostek między metodami, prognozy poza dopasowaniem wykładniczym, alerty progowe.
- Eksport CSV, publiczne udostępnianie wykresu, powiadomienia push.
- Zmiany w ulach weselnych, regułach Firestore, indeksach i Cloud Functions.
- Rozpoznawanie znacznika wpisanego ręcznie w dowolnej nocie; źródłem są notatki utworzone akcją pomiaru.

## Decisions

### 1. Model danych i kompatybilność

- `UserSettings` zyskuje `enableVarroaMonitoring : Bool`, domyślnie `False`. Dekoder używa istniejącego `optionalSetting`, więc stare ustawienia działają bez migracji.
- `Apiary` zyskuje `varroaMonitoringMethod : String`, domyślnie `"osyp"`. Dekoder mapuje brak pola i nieznaną wartość na `"osyp"`. Pole jest ignorowane dla pasiek typu `trutowisko`.
- `Hive` zyskuje `varroaMonitoringEnabled : Bool`, domyślnie `False`. Dekoder używa `decodeBoolField`, więc brak pola oznacza `False`.
- `Model` zyskuje stan podwidoku, wybranego ula, formularza pomiaru, danych wykresu, stanu ładowania i błędu. Stan jest sesyjny; nic z tego nie trafia do `localStorage` ani Firestore poza samymi flagami i notatkami.
- Nowe pola są zapisywane istniejącymi ścieżkami: ustawienia przez `jsSaveUserSettings`, flaga ula przez `jsUpdateHive`, metoda pasieki przez rozszerzony `jsUpdateApiary`.

### 2. Notatka pomiarowa jako źródło prawdy

- Akcja „Dodaj pomiar warrozy” używa nowego portu `jsSaveVarroaMeasurement`, który tworzy dokument w `hives/{hiveId}/notes` z polami:
  - `text` — czytelny tekst z markerem, surowymi danymi i wynikiem,
  - `varroaMeasurement: true` — znacznik do zapytania,
  - `varroaDate`, `varroaMethod`, `varroaResult` — pomocnicze pola do ewentualnego debugowania i szybkiego odczytu,
  - `varroaRaw` — surowe dane metody (daty wkładki i dni dla osypu; liczba pszczół dla testu pudrowego),
  - `apiaryId`, `adminId`, `timestamp`, `authorId`, `authorEmail` — jak w zwykłej notatce.
- Tekst notatki dla naturalnego osypu ma format:

```text
[BeeLog warroza v1]
[METODA] osyp
[DATA-WSADZENIA] 2026-05-01
[DATA-WYJECIA] 2026-05-06
[DNI] 5
[ROZTOCZE] 60
[WYNIK] 12
```

- Tekst notatki dla testu pudrowego ma format:

```text
[BeeLog warroza v1]
[METODA] na100pszczol
[DATA] 2026-05-05
[PSZCZOLY] 300
[ROZTOCZE] 5
[WYNIK] 2
```

- Parser w czystym module Elm czyta tekst, a nie pomocnicze pola. Dzięki temu edycja notatki przez użytkownika jest respektowana. Notatka bez markera, z niepoprawną datą, bez wymaganych danych metody lub bez nieujemnego wyniku jest ignorowana.
- Wynik jest obliczany przy zapisie i zapisywany w `[WYNIK]`: osyp dzienny `roztocze / dni` dla `osyp`, `ceiling(roztocze * 100 / pszczoly)` dla `na100pszczol`. Parser nie przelicza surowych danych ponownie; czyta wynik, więc ręczna edycja `[WYNIK]` jest respektowana.
- Dla `osyp` datą punktu na wykresie jest `[DATA-WYJECIA]`; dla `na100pszczol` jest to `[DATA]`.
- Parser akceptuje kropkę i przecinek jako separator dziesiętny oraz nadmiarowe białe znaki. Klucze są stałe i niezależne od języka; etykiety w notatce są tylko dla człowieka.
- Nowa notatka jest od razu widoczna w zwykłej liście notatek ula. Edycja i usuwanie korzystają z istniejących akcji notatek.

### 3. Odczyt danych do wykresu

- Nowy port `jsLoadVarroaMeasurements { apiaryId }`:
  1. pobiera wszystkie ule pasieki zapytaniem `where("apiaryId", "==", apiaryId)` (bez paginacji widoku),
  2. zbiera pomiary ze wszystkich tych uli, niezależnie od bieżącej flagi `varroaMonitoringEnabled` (aktualizacja 2026-12-13: wykres ma zbierać dane ze wszystkich uli pasieki; wyłączenie flagi ula nie ukrywa jego historii),
  3. dla każdego ula pobiera notatki zapytaniem `where("varroaMeasurement", "==", true)` bez `orderBy`, aby nie wymagać indeksu złożonego,
  4. sortuje notatki po stronie JS/Elm i wysyła do Elma teksty oraz podstawowe metadane.
- Brak `orderBy` w zapytaniu jest świadomą decyzją: równość na jednym polu korzysta z automatycznego indeksu, a sortowanie po dacie pomiaru i tak odbywa się po sparsowaniu.
- Odczyt jest jednorazowy i uruchamiany przy wejściu do podwidoku oraz po zapisaniu pomiaru. Nie ma realtime listenera. Wynik jest cache'owany w `Model` razem z `apiaryId`, aby powrót do tego samego podwidoku nie powtarzał odczytu; zapis nowego pomiaru unieważnia cache.
- W trybie E2E porty czytają i zapisują `state.hives` oraz `state.notes` w `localStorage`, zgodnie z istniejącymi portami notatek.

### 4. Stan podwidoku i warunki widoczności

- Nowy typ `CommercialHiveSubView = CHSubViewHives | CHSubViewVarroa` i pole `commercialHiveSubView` w `Model`.
- Wejście do `HiveListView` ustawia `CHSubViewHives` i czyści wybór ula. Dzięki temu stan nie przecieka między pasiekami.
- Podwidok warrozy jest dostępny, gdy `apiary.apiaryType == "towarowe"` i `enableVarroaMonitoring == True` (aktualizacja 2026-12-13: bez warunku co najmniej jednego monitorowanego ula, bo wykres agreguje wszystkie ule pasieki).
- Jeżeli globalne ustawienie zostanie wyłączone, reducer ustawia `CHSubViewHives`.
- Przełącznik używa tych samych klas i układu co `qr-view-switcher`, ale z własnymi `data-testid`: `commercial-hive-view-switcher`, `commercial-hive-view-hives`, `commercial-hive-view-varroa`.

### 5. Sekcja pomiaru w karcie ula (aktualizacja 2026-12-13)

Poprzednia wersja zakładała panel pomiaru w podwidoku pasieki z wyborem ula. Decyzją użytkownika z 2026-12-13 nowy pomiar wpisuje się w karcie ula towarowego:

- W `Views/HiveDetail.elm` istnieje zwijana sekcja „Monitorowanie warrozy” (analogiczna do sekcji „Ustawienia”, „Ramka pracy” i „Przegląd do oceny”), widoczna tylko gdy globalne monitorowanie jest włączone i ten ul ma flagę `varroaMonitoringEnabled`. W podwidoku pasieki nie ma formularza pomiaru.
- Sekcja jest przypisana do bieżącego ula — nie ma wyboru ula. Zawsze zawiera:
  - select „Metoda oceny porażenia warrozą rodziny” (`SetApiaryVarroaMethod apiaryId metoda`) zmieniający metodę wspólną dla pasieki z natychmiastowym zapisem przez `jsUpdateApiary`, wraz z informacją o wspólnym charakterze metody i skutku dla wykresu,
  - przycisk „Zapisz pomiar” (`SaveVarroaMeasurement apiaryId hiveId`).
- Pola zależne od metody pasieki:
  - `osyp`: data włożenia wkładki, data wyjęcia wkładki i liczba roztoczy na wkładce; wynik to osyp dzienny, a punkt trafia na datę wyjęcia,
  - `na100pszczol`: data pomiaru (domyślnie dziś), liczba pszczół i liczba roztoczy; wynik to roztocze na 100 pszczół zaokrąglone w górę.
- Walidacja jest czystą funkcją zależną od metody: poprawne daty, dla `osyp` co najmniej jeden dzień i data wyjęcia nie wcześniejsza niż włożenia, liczba roztoczy >= 0, dla `na100pszczol` podana liczba pszczół, a ul należy do pasieki i ma włączone monitorowanie.
- Po sukcesie formularz wraca do wartości domyślnych, notatki ula są ponownie ładowane, a cache pomiarów pasieki jest odświeżany. Błąd zapisu zachowuje wartości i pokazuje komunikat.
- Metoda jest wybierana w sekcji „Monitorowanie warrozy” karty ula (miejsce oceny rodziny) albo w oknie edycji pasieki; obie ścieżki zapisują to samo pole pasieki. Zmiana w karcie ula jest natychmiastowa (jak pozostałe przełączniki ula), poprzedni podgląd wyniku jest czyszczony, a pola formularza przełączają się na nową metodę.

### 6. Wykres SVG

- Nowy moduł `frontend/src/Varroa/Chart.elm` zawiera czyste funkcje:
  - `parseMeasurementNote : String -> Maybe VarroaMeasurement`,
  - `trend : List VarroaMeasurement -> Maybe ExponentialTrend` (nachylenie, intercept, czas podwojenia),
  - `niceScale`, `xScale`, `yScale`, `bandCurves`, `seriesColor`.
- Renderowanie używa `Svg.svg` z `viewBox="0 0 800 340"` i `width="100%"`, `height="auto"`, dzięki czemu wykres skaluje się bez poziomego przewijania. Osie, siatka, etykiety i punkty są elementami SVG.
- Oś X: zakres od najwcześniejszej do najpóźniejszej daty widocznej serii, z 5–7 równomiernymi etykietami w formacie `YYYY-MM-DD` (lub krótszym `MM-DD`, jeśli zakres jest krótki). Oś Y: od 0 do „ładnego” maksimum obliczonego wyniku, z 4–6 liniami siatki i etykietą jednostki metody.
- Kolory pochodzą ze stałej palety 8–10 kolorów o dobrym kontraście w obu motywach. Kolor jest przypisywany na podstawie kolejności monitorowanych uli (`order`, potem nazwa i `id`), więc jest stabilny między odświeżeniami.
- Dla każdego ula rysowane są punkty (koła z `title`/`aria-label`) i, jeśli są co najmniej dwa dodatnie pomiary, krzywa trendu próbkowana w 24–32 punktach w zakresie dat pomiarów. Trend nie jest ekstrapolowany poza zakres danych.
- Wartości zerowe są rysowane na osi X i pomijane w logarytmicznym dopasowaniu. Wartości ujemne nie przechodzą walidacji i nie trafiają do danych.
- Po wybraniu ula rysowane jest pasmo odniesienia: dwie krzywe wykładnicze zakotwiczone w pierwszym dodatnim pomiarze, jedna z podwojeniem co 21 dni, druga co 28 dni, wypełnione półprzezroczystym kolorem. Pasmo kończy się na ostatniej dacie pomiaru wybranego ula.
- Legenda jest listą przycisków pod wykresem. Każdy przycisk zawiera tylko próbkę koloru i nazwę ula. Wpisy bez danych są nieaktywne. Kliknięcie przełącza `selectedHiveId`; drugie kliknięcie czyści wybór. Nad legendą lub pod nią znajduje się osobne, krótkie podsumowanie trendów (nazwa, czas podwojenia), aby nie łamać zasady „legenda tylko nazwy”.
- Wykres ma tekstowy opis `aria-label` oraz ukrytą lub zwijaną tabelę danych (data, ul, wartość, jednostka), która zapewnia alternatywę dla czytników ekranu i ułatwia testy E2E.

### 7. Trend wykładniczy

- Daty są zamieniane na liczbę dni przez istniejące `Types.Helpers.parseDate` i `dateToDays`; `t = days - days pierwszego pomiaru`.
- Dopasowanie: dla wyników z `y > 0` liczymy regresję liniową `ln(y)` względem `t`. Nachylenie `b` daje czas podwojenia `ln(2) / b` dni, o ile `b > 0`. Dla `b <= 0` trend jest malejący lub płaski i nie ma sensownego czasu podwojenia; wykres rysuje dopasowaną krzywą, a etykieta pokazuje „brak wzrostu” zamiast liczby tygodni.
- Dopasowana krzywa to `y(t) = exp(a + b * t)`. Rysujemy ją tylko w zakresie od pierwszego do ostatniego pomiaru danej serii.
- Przy jednym dodatnim pomiarze nie ma dopasowania; pokazujemy punkt i, po wybraniu ula, samo pasmo 3–4 tygodni.
- Wszystkie obliczenia są czystymi funkcjami bez `Task`, `Cmd` i czasu systemowego, więc testy jednostkowe są deterministyczne.

### 8. Metoda i pominięte pomiary

- Metoda jest wspólna dla pasieki, więc wszystkie widoczne serie mają tę samą jednostkę osi Y.
- Parser zwraca metodę z notatki. Jeśli różni się od `apiary.varroaMonitoringMethod`, pomiar trafia do licznika `ignoredMeasurements` i nie jest rysowany.
- Widok pokazuje komunikat: „Pominięto N pomiarów zapisanych inną metodą. Wrócą po przywróceniu poprzedniej metody.” Bez automatycznej konwersji.
- Zmiana metody w oknie edycji pasieki zapisuje nowe pole i unieważnia cache wykresu. Stare notatki pozostają bez zmian.

### 9. Ustawienia i edycja pasieki

- Globalny przełącznik „Włącz monitorowanie warrozy” jest renderowany w sekcji „Pasieczyska towarowe”, pod przełącznikiem modułu towarowego. Gdy moduł jest wyłączony, jest `disabled` i ma wyjaśnienie.
- Checkbox ula „Monitorowanie warrozy” jest renderowany w istniejącej zwijanej sekcji „Ustawienia” tylko przy włączonym globalnym monitorowaniu. Zapisuje się natychmiast przez `jsUpdateHive` z polem `varroaMonitoringEnabled`.
- Okno edycji pasieki towarowej zyskuje select „Metoda pomiaru warrozy” z dwiema opcjami i krótkim opisem jednostki. Zapis odbywa się razem z nazwą przez rozszerzony `jsUpdateApiary`. Dla pasiek weselnych pole jest ukryte. Ten sam select (jako „Metoda oceny porażenia warrozą rodziny”) jest dodatkowo renderowany w sekcji „Monitorowanie warrozy” karty ula i zapisuje metodę natychmiast przez ten sam port.
- Nowa pasieka towarowa powstaje z metodą `osyp`; nowy ul ma flagę `False`.

### 10. Dostępność, i18n i testy

- Przełącznik podwidoków używa przycisków z `aria-pressed` lub `role="tab"`/`aria-selected`, widocznym fokusem i obszarem 44 px.
- Legenda jest listą przycisków z `aria-pressed`; wykres ma `role="img"` i opis tekstowy; tabela danych jest dostępna z klawiatury.
- Wszystkie nowe teksty przechodzą przez `I18n` (PL/EN), w tym etykiety osi, jednostki, komunikaty walidacji, stan pusty i podsumowanie trendów.
- Testy jednostkowe Elm obejmują parser obu formatów notatki, obliczenie osypu dziennego, zaokrąglenie testu pudrowego, walidację, czas podwojenia, pasmo 3–4 tygodni, skalę osi, wybór serii i przypisanie kolorów.
- Testy E2E obejmują domyślne wyłączenie, zależność od modułu towarowego, checkbox ula, metodę pasieki, zapis pomiaru jako notatki, wykres, legendę, pominięte pomiary, ponowne ładowanie i tryb ciemny.
- `make rules_test` potwierdza, że notatki pomiarowe są dostępne tylko właścicielowi pasieki; nie oczekujemy zmian w regułach.

## Risks / Trade-offs

- **Koszt odczytu rośnie z liczbą monitorowanych uli i notatek.** → Zapytanie po `varroaMeasurement == true` ogranicza dane, odczyt jest jednorazowy i cache'owany, a ponowne wejście do tego samego podwidoku nie powtarza zapytań. Brak realtime listenera jest świadomym kompromisem.
- **Ręczna edycja notatki może zepsuć format.** → Parser ignoruje uszkodzone notatki, a użytkownik nadal widzi je w zwykłej liście notatek. Format jest widoczny w treści notatki.
- **Ręcznie wpisany znacznik nie jest rozpoznawany.** → Akcja „Dodaj pomiar warrozy” jest jedyną udokumentowaną ścieżką i ustawia pole `varroaMeasurement`; to ogranicza koszt i fałszywe trafienia.
- **Zmiana metody ukrywa część historii.** → Widok jawnie pokazuje liczbę pominiętych pomiarów i instrukcję przywrócenia metody; nic nie jest usuwane.
- **Brak biblioteki wykresów oznacza więcej kodu SVG.** → Wydzielenie czystych funkcji skali i trendu oraz testy jednostkowe ograniczają ryzyko; brak nowej zależności jest zgodny z obecnym stosem.
- **Wiele uli i długie nazwy mogą zatłoczyć legendę.** → Legenda zawija się, wpisy mają pełne nazwy i `title`, a wybór jednego ula upraszcza wykres.
- **Nakładanie się z przyszłą oceną hodowlaną (Q21 Varroa).** → Oba mechanizmy korzystają z notatek, ale mają różne znaczniki i pola; ocena hodowlana nie jest źródłem wykresu, a pomiar warrozy nie zmienia formatu oceny.
- **Nakładanie się ze zmianą `skutecznosc-leczenia-warrozy`.** → Tamta propozycja zakłada zakładkę w karcie ula i dwa pomiary przed/po zabiegu. Ten projekt trzyma pomiar w podwidoku pasieki, a checkbox w karcie ula. Format notatki można ponownie wykorzystać, ale nie jest to część tej zmiany; ryzyko wymaga decyzji produktowej przed implementacją skuteczności leczenia.

## Migration Plan

- Brak migracji danych. Stare dokumenty bez nowych pól dekodują się jako `False`/`"osyp"`.
- Wdrożenie może być stopniowe: najpierw pola modelu i ustawienia, potem panel pomiaru i zapis notatki, na końcu wykres i legenda.
- Rollback polega na wyłączeniu globalnego ustawienia; dane i notatki pozostają w Firestore.
- Nowe pola notatek nie wymagają zmian reguł ani indeksów. W razie problemów z odczytem można wyłączyć podwidok bez wpływu na zwykłe notatki.
