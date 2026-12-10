# Proposal: Monitorowanie warrozy w pasiece towarowej

## Why

Pszczelarz prowadzący pasiekę towarową potrzebuje jednego miejsca, w którym zobaczy przebieg porażenia roztoczami Varroa dla wszystkich uli w pasiece, zamiast przeglądać osobne notatki każdego ula. Obecnie BeeLog nie ma ani przełącznika monitorowania warrozy, ani żadnego widoku zbiorczego, więc wczesne wykrycie wzrostu populacji roztoczy jest trudne i zależy od ręcznego porównywania wpisów.

## What Changes

- Nowe ustawienie globalne **„Włącz monitorowanie warrozy”** w Ustawieniach, w sekcji **Pasieczyska towarowe**, domyślnie wyłączone. Jest zależne od włączonego modułu pasieczysk towarowych.
- Nowa flaga ula towarowego **„Monitorowanie warrozy”** w zwijanej sekcji **„Ustawienia”** szczegółów ula, domyślnie wyłączona. Checkbox jest widoczny tylko przy włączonym ustawieniu globalnym.
- Nowe ustawienie pasieki towarowej **„Metoda pomiaru warrozy”**, wspólne dla wszystkich uli w pasiece: **naturalny osyp (szt./dzień)** albo **test pudrowy / roztocze na 100 pszczół (%)**. Domyślnie osyp. Ustawiane w oknie edycji pasieki.
- Panel pomiaru dostosowuje pola do metody pasieki. Naturalny osyp przyjmuje datę włożenia wkładki, datę wyjęcia wkładki i liczbę roztoczy; wynik to osyp dzienny (liczba roztoczy / liczba dni). Test pudrowy przyjmuje datę, liczbę pszczół (300 sztuk / 85 ml albo 400 sztuk / 100 ml) i liczbę roztoczy; wynik to roztocze na 100 pszczół, zaokrąglone w górę do liczby całkowitej.
- W widoku uli pasieki towarowej pojawia się przełącznik podwidoków **„Ule” / „Monitorowanie warrozy”**, analogiczny do podwidoków hodowli matek. Zakładka monitorowania jest widoczna tylko przy włączonym ustawieniu globalnym i co najmniej jednym ulu z włączonym monitorowaniem w danej pasiece.
- Podwidok **„Monitorowanie warrozy”** zawiera panel **„Dodaj pomiar warrozy”**: wybór monitorowanego ula, pola zależne od metody i przycisk zapisu. Zapis tworzy **zwykłą notatkę** w istniejącej podkolekcji notatek, ze stałym znacznikiem, surowymi danymi i obliczonym wynikiem. Nie powstaje nowa kolekcja.
- Podwidok **„Monitorowanie warrozy”** zawiera wykres z datami na osi X i obliczonym wynikiem na osi Y. Każdy ul ma własny kolor, punkty pomiarowe i wykładniczą linię trendu. Oś Y i jednostka wynikają z metody pasieki.
- Dla wybranego ula wykres pokazuje dodatkowo pasmo odniesienia dla podwojenia populacji co 3–4 tygodnie, a legenda pod wykresem zawiera wyłącznie nazwy uli. Kliknięcie nazwy filtruje wykres do jednego ula; ponowne kliknięcie lub wybór „Wszystkie” wraca do wszystkich serii.
- Zmiana metody w pasiece nie usuwa starych notatek. Pomiary zapisane inną metodą są pomijane na wykresie, a widok pokazuje ich liczbę i wyjaśnienie.
- Zachowanie spójności z architekturą BeeLog: Elm MVU, Cloud Firestore, i18n PL/EN, tryb ciemny, dostępność, `make test_openspec`, `make elm_test`, `make e2e_test`, `make rules_test`.

## Capabilities

### New Capabilities
- `varroa-monitoring`: opt-in monitoring warrozy dla uli towarowych, notatki pomiarowe o stałym formacie, podwidok wykresu w pasiece, serie per ul, wykładnicze trendy i legenda filtrująca.

### Modified Capabilities
- `settings-and-user`: nowe globalne ustawienie monitorowania warrozy w sekcji Pasieczyska towarowe, z zależnością od modułu towarowego i zachowaniem przy braku pola w starszych ustawieniach.
- `ui-ux-commercial-hive-list`: przełącznik podwidoków „Ule” / „Monitorowanie warrozy” w widoku pasieki towarowej, z obsługą klawiatury, fokusu, trybu ciemnego i stanu pustego.

## Decisions

1. **Dwa poziomy włączania:** globalne `enableVarroaMonitoring` w Ustawieniach i per-ul `varroaMonitoringEnabled`. Oba domyślnie `false`; brak pola w istniejących danych oznacza `false`. Globalne wyłączenie ukrywa funkcję, ale nie usuwa flag uli ani notatek.
2. **Metoda na pasiekę:** `varroaMonitoringMethod` jest polem pasieki towarowej, wspólnym dla wszystkich jej uli. Dozwolone wartości: `osyp` (jednostka „szt./dzień”) i `na100pszczol` (jednostka „%”). Domyślnie `osyp`. Dzięki temu jedna oś Y w pasiece zawsze ma jedną jednostkę.
3. **Naturalny osyp:** formularz przyjmuje datę włożenia wkładki, datę wyjęcia wkładki i liczbę roztoczy na wkładce. Data wyjęcia nie może być wcześniejsza niż data włożenia, a pomiar musi obejmować co najmniej jeden dzień. Wynik `osyp dzienny = liczba roztoczy / liczba dni` jest wartością rysowaną na wykresie i zapisywaną w notatce.
4. **Test pudrowy:** formularz przyjmuje datę, liczbę pszczół (300 sztuk / 85 ml albo 400 sztuk / 100 ml) i liczbę roztoczy. Wynik `roztocze na 100 pszczół = ceiling(liczba roztoczy * 100 / liczba pszczół)` jest wartością rysowaną na wykresie i zapisywaną w notatce.
5. **Tylko notatki:** pomiar jest zwykłą notatką w `hives/{hiveId}/notes`. Akcja „Dodaj pomiar warrozy” zapisuje notatkę ze stałym tekstem: `[BeeLog warroza v1]`, `[METODA] osyp|na100pszczol`, surowe dane metody (`[DATA-WSADZENIA]`, `[DATA-WYJECIA]`, `[DNI]`, `[ROZTOCZE]` dla osypu; `[DATA]`, `[PSZCZOLY]`, `[ROZTOCZE]` dla testu pudrowego) i `[WYNIK]`. Dokument notatki dostaje pomocnicze pola `varroaMeasurement: true`, `varroaDate`, `varroaMethod`, `varroaResult` oraz surowe dane, aby wykres mógł pobrać tylko notatki pomiarowe bez nowej kolekcji. Tekst notatki pozostaje źródłem prawdy dla parsera.
6. **Zakres wpisywania:** panel pomiaru jest dostępny w podwidoku „Monitorowanie warrozy” i pozwala wybrać wyłącznie ul z włączonym monitorowaniem w bieżącej pasiece. Formularz nie tworzy osobnego dokumentu pomiaru, nie zapisuje szkicu i nie modyfikuje notatek innych typów. Widok szczegółów ula zawiera tylko checkbox włączający monitorowanie.
7. **Warunkowa zakładka:** podwidok „Monitorowanie warrozy” jest widoczny wyłącznie dla pasieki towarowej, gdy globalne ustawienie jest włączone i co najmniej jeden ul tej pasieki ma włączone monitorowanie. Gdy warunek przestaje być spełniony, widok wraca do „Ule”.
8. **Wykres wieloseryjny:** każdy ul to osobna seria o stałym kolorze z palety, z punktami pomiarowymi i wykładniczą linią trendu. Oś X pokazuje daty, oś Y obliczony wynik w jednostce metody. Puste serie i ule bez pomiarów są pokazywane w legendzie jako nieaktywne, bez wymyślania punktów.
9. **Trend wykładniczy:** dla każdego ula trend jest dopasowaniem wykładniczym do dodatnich wyników (regresja liniowa na `ln(wartość)` względem dni). Etykieta trendu podaje wyliczony czas podwojenia. Przy mniej niż dwóch dodatnich punktach nie rysujemy dopasowanej linii, tylko pasmo odniesienia. Wartości zerowe pozostają widoczne jako punkty, ale nie wchodzą do logarytmicznego dopasowania.
10. **Pasmo 3–4 tygodni:** po wybraniu jednego ula wykres pokazuje delikatne pasmo odniesienia między krzywą podwajania co 3 tygodnie i co 4 tygodnie, zakotwiczone w pierwszym dodatnim pomiarze tego ula. W widoku wszystkich uli pasmo jest ukryte, aby nie zaciemniało serii; informacja o oczekiwanym zakresie pozostaje w opisie wykresu.
11. **Legenda filtrująca:** legenda pod wykresem zawiera wyłącznie nazwy uli i próbki kolorów. Kliknięcie nazwy wybiera jeden ul i pokazuje jego punkty, trend oraz pasmo 3–4 tygodni. Ponowne kliknięcie tej samej nazwy albo pozycja „Wszystkie” przywraca wszystkie serie. Wybór jest stanem sesyjnym i resetuje się przy wejściu do innej pasieki.
12. **Zmiana metody:** po zmianie metody pasieki stare pomiary pozostają w notatkach, ale są pomijane, jeśli ich `[METODA]` różni się od bieżącej. Widok pokazuje liczbę pominiętych pomiarów i wyjaśnienie, że można je zobaczyć po przywróceniu poprzedniej metody. Nie następuje automatyczna konwersja jednostek.
13. **Brak nowych kolekcji i reguł:** dane pozostają w `users/{uid}`, `pasieczyska/{apiaryId}`, `hives/{hiveId}` i `hives/{hiveId}/notes`. Nowe pola notatek są objęte istniejącymi regułami właściciela. Brak Cloud Functions, publicznego dostępu i nowych indeksów złożonych.
14. **Poza zakresem:** ule weselne, automatyczne rekomendacje leczenia, progi alertów, eksport CSV, edycja pomiarów poza edycją notatki, rozpoznawanie znacznika wpisanego ręcznie w dowolnej notatce (wykres pobiera tylko notatki utworzone akcją pomiaru), prognozy poza dopasowaniem wykładniczym.
15. **Uwspólnienie ze starszą propozycją:** zmiana `monitorowanie-warrozy-ule-towarowe` wnosiła metody test pudrowy i naturalny osyp oraz obliczanie ich wyników. Te wymagania są włączone do tej zmiany jako `na100pszczol` i `osyp`. Różnica jest świadoma: metoda jest przypisana do pasieki, a pomiar i wykres znajdują się w podwidoku pasieki, nie w karcie ula. Starsza zmiana zostaje oznaczona jako zastąpiona i nie jest implementowana równolegle.

## Impact

- Nowe/zmienione specyfikacje: `varroa-monitoring` (nowa), `settings-and-user`, `ui-ux-commercial-hive-list`.
- Starsza zmiana `monitorowanie-warrozy-ule-towarowe` zostaje oznaczona jako zastąpiona; jej metody i obliczenia są włączone do `varroa-monitoring`.
- Kod: `frontend/src/Types/Core.elm` (flagi, metoda, typy pomiarów i podwidoku), `frontend/src/Types/Decoders.elm` (domyślne wartości), `frontend/src/Main.elm` (komunikaty, walidacja, zapis notatki, ładowanie pomiarów, przełącznik podwidoku), `frontend/src/Views/Settings.elm` (globalny przełącznik), `frontend/src/Views/HiveDetail.elm` (checkbox monitorowania), `frontend/src/Views/PasieczyskoTowarowe.elm` (podwidoki, panel pomiaru i wykres), nowy moduł czystego parsowania/trendu (np. `frontend/src/Varroa/Chart.elm`), `frontend/src/I18n.elm` (PL/EN), `frontend/src/index.js` (porty zapisu i odczytu notatek pomiarowych), testy `frontend/tests/` i `e2e/`.
- Bez zmian: `firestore.rules`, `firestore.indexes.json`, Cloud Functions, publiczne widoki.
- Wymagane testy: `make elm_test`, `make e2e_test`, `make rules_test`, `make test_openspec`. Testy reguł potwierdzają, że nowe pola notatek nie rozszerzają dostępu poza istniejące uprawnienia właściciela.
