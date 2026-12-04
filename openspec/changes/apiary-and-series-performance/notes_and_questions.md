# Notatki i pytania — analiza wydajności pasieczysk i serii hodowlanych

## Potwierdzone decyzje

- Nowy `ViewState.PerformanceView` z zakładkami `PerformanceApiaries` i `PerformanceSeries`.
- Wejście z menu głównego **zawsze** dla zalogowanych, niezależnie od włączonych modułów; dodatkowo z nagłówków pasieczyska (zakładka pasieczysk, wskazane pasieczysko) i hodowli matek (zakładka serii).
- Domyślny filtr: ostatnie 90 dni. Opcje: 30 dni, 90 dni, bieżący sezon (rok kalendarzowy w lokalnej strefie), cały czas.
- Filtr wpływa na metryki czasowe (notatki, serie po `graftedAt`); liczby uli/korpusów/stanów są bieżącym stanem i nie są filtrowane.
- Metryki pasieczysk: liczby uli/ulików, rozkład B/M/N/UNC + P osobno, `attentionCount` = B + M, skuteczność `UNC / wszystkie uliki` (łącznie z P). Tylko dla pasieczysk weselnych liczone są częściowe metryki notatek już wczytanych dla ich ulików. Dla towarowych: korpusy i obecność matki (dowolny korpus `hasQueen`); metryki notatek i zaległych przeglądów są pominięte.
- Metryki serii: liczba serii, sumy grafted/accepted/emerged, skuteczność przyjęcia i wygryzienia (mianownik tylko serie z znaną wartością), rozkład statusów, średni czas trwania (zakończone z datami), terminowość (`emergenceAt <= graftedAt + emergenceDay`), wykorzystanie starterów/finiszerów, top 5 linii.
- Źródło danych: wyłącznie `model.apiaries`, `model.notes`, `model.queenRearingData`. **Bez nowych odczytów Firestore, subskrypcji i zapisów.**
- Notatki są dostępne tylko dla aktualnie wczytanych uli; przechowujemy załadowane notatki z identyfikatorem pasieczyska i ula, ale nie pobieramy ich dodatkowo. Metryki notatek są pokazywane wyłącznie w pasieczyskach weselnych i oznaczone jako „dane częściowe”; brak danych to „—”, nie 0.
- Memoizacja po wersji danych (fingerprint liczb/id/statusów) + filtr + zakładka + język.
- Wizualizacje: słupki CSS i tabele, bez biblioteki wykresów.
- Eksport CSV tylko przez wspólne narzędzie z `queen-rearing-csv-export`; bez niego przycisk ukryty.
- Brak persistence, nowych kolekcji i zmian w regułach Firestore.

## Rozstrzygnięte pytania

1. **Czy „bieżący sezon” ma być rokiem kalendarzowym, czy sezonem biologicznym (np. marzec–październik)?** Decyzja MVP: rok kalendarzowy — prosty, testowalny i zrozumiały. Jeśli pszczelarze oczekują sezonu biologicznego, można dodać drugą opcję bez zmiany reszty metryk.
2. **Czy mianownik skuteczności unasiennienia powinien wykluczać P (puste uliki)?** Zgodnie z decyzją: `UNC / wszystkie uliki`, łącznie z P. Ma to tę wadę, że puste uliki obniżają wskaźnik. Alternatywa: `UNC / (B+M+N+UNC)`. Do potwierdzenia z użytkownikami; zmiana jest lokalna w funkcji metryki.
3. **Zakres notatek w metrykach:** decyzja użytkownika: notatki liczyć wyłącznie per pasieczysko weselne. Wdrożenie zachowa identyfikatory pasieczyska i ula dla już pobranych notatek; nie doda odczytów. Komercyjne pasieczyska nie pokażą notatek ani zaległych przeglądów.
4. **Czy widok ma być adresowalny URL-em (np. `#performance/series`)?** MVP: nie, stan w pamięci. To upraszcza implementację, ale uniemożliwia linkowanie do konkretnej zakładki. Do potwierdzenia, jeśli potrzebne są deep linki.
5. **Czy eksport CSV ma obejmować obie zakładki naraz, czy tylko aktualną?** Decyzja MVP: tylko aktualna zakładka i filtr. Eksport „wszystko” można dodać później.
6. **Czy metryki towarowe mają korzystać z `hive.queen` (opalitek/numer) czy z `korpusy[].hasQueen`?** Decyzja MVP: `korpusy[].hasQueen`, bo to bezpośredni znacznik obecności matki w korpusie. `hive.queen` opisuje oznaczenie matki, nie jej obecność.

7. **Timestampy notatek:** zachować timestamp liczbowy przy dekodowaniu zamiast parsować zlokalizowany tekst; bez dodatkowych odczytów.
8. **Zakres notatek:** w MVP liczyć tylko już wczytane notatki dla pasieczysk weselnych i oznaczać metryki jako częściowe; zachować indeks po ulu do poprawnego agregowania notatek w obrębie pasieczyska.

## Notatki implementacyjne

- Nowy moduł czystych funkcji: `frontend/src/Performance.elm` (nazwa robocza), bez importów DOM i portów. Typy wejściowe powinny być rekordami lub aliasami z `Types.Core` i `Types.QueenRearing`, aby testy mogły budować fixture'y bez całego `Model`.
- Sugerowane API:
  - `type Period = Last30 | Last90 | CurrentSeason | AllTime`
  - `type Tab = ApiariesTab | SeriesTab`
  - `apiaryMetrics : { today : Date, period : Period, notes : List Note, apiaries : List Apiary } -> List ApiaryMetrics`
  - `seriesMetrics : { today : Date, period : Period, data : QueenRearingData } -> SeriesMetrics`
  - `performanceDataVersion : Model -> Int` lub `String` — fingerprint do memoizacji.
- Daty: użyć istniejącego `model.currentDate` / `currentEpoch` (sprawdzić format) albo przekazać `Date` jawnie, aby testy nie zależały od zegara. Unikać `Time.now` w funkcjach czystych.
- `Note.timestamp` jest sformatowanym stringiem (`toLocaleString`), a `rawTimestamp` jest odrzucany w `NotesDecoded` (`Main.elm`). To utrudnia poprawne liczenie okresu. **Rekomendacja:** rozszerzyć model `Note` o `rawTimestamp : Int` (lub `timestampEpoch`) i zachować go w dekoderze; bez tego metryki notatek będą musiały parsować locale string, co jest kruche. To niewielka zmiana modelu, ale konieczna dla wiarygodnych testów. Jeśli nie chcemy jej wprowadzać, metryki notatek trzeba ograniczyć do porównań tekstowych — niezalecane.
- `model.notes` zawiera notatki tylko ostatnio otwartego ula; nie ma mapy `hiveId -> notes`. Do metryk pasieczyska potrzeba albo mapy notatek per ul, albo świadomego ograniczenia „tylko bieżący ul”. Rekomendacja: dodać w modelu `notesByHive : Dict String (List Note)` aktualizowane przy `NotesDecoded` (zna `hiveId` z kontekstu) — nadal bez nowych odczytów. Jeśli to zbyt inwazyjne, metryki notatek pokazują tylko aktualnie otwarty ul i wyraźnie to komunikują.
- Memoizacja: trzymać w modelu `performanceCache : Maybe { version : String, tab : Tab, period : Period, language : Language, result : ... }`. Przy każdym renderze porównać fingerprint; przy różnicy przeliczyć. Nie używać `Html.Lazy` jako jedynego mechanizmu.
- Nawigacja: dodać konstruktor do `ViewState`, obsługę w głównym `case` widoku w `Main.elm` oraz pozycję w menu. Sprawdzić, czy menu jest budowane z listy pozycji warunkowych — dodać „Wydajność” poza warunkami modułów.
- Nagłówki: dodać akcję w widokach `PasieczyskoTowarowe.elm`, `Trutowisko.elm` i `QueenRearing.elm`; przekazać `OpenPerformance ApiariesTab (Just apiaryId)` / `OpenPerformance SeriesTab Nothing`.
- `main-navigation`: obecna specyfikacja mówi, że menu pokazuje tylko włączone moduły. Przy archiwizacji zmiany zaktualizować `openspec/specs/main-navigation/spec.md`, dodając „Wydajność” jako zawsze widoczną dla zalogowanych. Nie modyfikować tego pliku teraz (poza zakresem tego zadania).
- Wizualizacja: użyć istniejących klas `Ui` i Tailwind; słupki jako `div` z procentową szerokością, z `aria-label` i tekstem liczbowym. Nie polegać wyłącznie na kolorze.
- E2E: istniejący mechanizm `window.__E2E__` i `localStorage.__E2E_STATE__` pozwala ustawić fixture'y pasieczysk, uli, ulików, notatek i serii. Sprawdzić kształt stanu w `frontend/src/index.js` (`getE2EState`).
- Testy jednostkowe: umieścić w `frontend/tests/PerformanceTest.elm`; używać `Test.Describe` i prostych fixture'ów, bez zależności od czasu systemowego.
- Nie dodawać metryk do analityki ani nie wysyłać ich do zewnętrznych usług.

## Grill me — wynik przeglądu przed implementacją

- **Zachowanie i przepływ:** wejście dostępne z menu oraz nagłówków; stan filtrów w pamięci, bez utrwalania.
- **Model danych i Firestore:** implementacja używa danych wczytanych już przez istniejące przepływy. Notatki mają identyfikatory ula/pasieczyska i są agregowane tylko dla pasieczysk weselnych; żadne nowe zapytania ani subskrypcje nie są dodawane.
- **Uprawnienia i prywatność:** widok dostępny tylko po zalogowaniu; metryki pozostają lokalne i nie są wysyłane do analityki.
- **Przypadki brzegowe:** brak danych, nieznane wartości, brak serii i brak powiązanej linii muszą być jawnie obsłużone; brak wartości nie jest zamieniany na zero.
- **Offline, urządzenia i motywy:** obliczenia są lokalne; interfejs ma zachować obsługę mobilną, klawiaturę oraz motyw jasny/ciemny.
- **Wydajność i koszt:** czyste funkcje metryk i fingerprint cache; brak dodatkowych kosztów Firestore.
- **Testy i kryteria akceptacji:** zadania wymagają testów Elm, E2E i ścisłej walidacji OpenSpec przez Make.
- **Weryfikacja repozytorium:** `frontend/src/index.js` już pobiera notatki dla konkretnego `{ apiaryId, hiveId }`, ale odsyła samą listę; `frontend/src/Main.elm` przechowuje tylko `List Note`. Zmiana zachowa kontekst w odpowiedzi istniejącego portu, bez zmiany zapytań.
- **Decyzja użytkownika:** notatki tylko per pasieczysko weselne. Brak pytań blokujących; specyfikacja i propozycja zostały zawężone zgodnie z tą decyzją.
