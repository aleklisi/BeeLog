# apiary-and-series-performance Specification

## Purpose
Widok analizy wydajności trutowisk oraz serii hodowlanych obliczany lokalnie na danych w pamięci, z filtrowaniem po okresie, oznaczaniem częściowych danych oraz eksportem CSV.

## Requirements

### Requirement: Widok wydajności i nawigacja
Aplikacja SHALL udostępniać widok `PerformanceView` z zakładkami „Pasieczyska” i „Serie hodowlane”, dostępny z menu głównego dla każdego zalogowanego użytkownika, z nagłówka trutowiska oraz z nagłówka hodowli matek. Pasieki towarowe SHALL NOT udostępniać akcji wydajności w nagłówku.

#### Scenario: Wejście z menu głównego
- **WHEN** zalogowany użytkownik otworzy menu główne
- **THEN** widzi pozycję „Wydajność” (EN: „Performance”)
- **AND** pozycja jest widoczna niezależnie od tego, czy moduły pasieczysk towarowych, trutowisk i hodowli matek są włączone
- **AND** wybór pozycji otwiera `PerformanceView` na zakładce „Pasieczyska” z domyślnym filtrem 90 dni

#### Scenario: Wejście z nagłówka trutowiska
- **WHEN** użytkownik otworzy widok trutowiska i wybierze akcję „Wydajność unasienniania” (EN: „Mating performance”)
- **THEN** aplikacja otwiera `PerformanceView` na zakładce „Pasieczyska”
- **AND** tabela zawiera wyłącznie to trutowisko, z którego nastąpiło wejście

#### Scenario: Brak akcji w nagłówku pasieki towarowej
- **WHEN** użytkownik otworzy widok pasieki towarowej
- **THEN** nagłówek nie zawiera akcji „Wydajność” ani „Wydajność unasienniania”
- **AND** widok wydajności pozostaje dostępny z menu głównego

#### Scenario: Wejście z nagłówka hodowli matek
- **WHEN** użytkownik otworzy widok hodowli matek i wybierze akcję „Wydajność”
- **THEN** aplikacja otwiera `PerformanceView` na zakładce „Serie hodowlane”
- **AND** nie zmienia bieżącego filtra okresu poza domyślnym 90 dni, jeśli widok nie był wcześniej otwarty

#### Scenario: Przełączanie zakładek
- **WHEN** użytkownik przełączy zakładkę między „Pasieczyska” a „Serie hodowlane”
- **THEN** aplikacja prezentuje metryki odpowiednie dla wybranej zakładki
- **AND** zachowuje wybrany filtr okresu
- **AND** nie wykonuje nowych odczytów Firestore

#### Scenario: Powrót z widoku wydajności
- **WHEN** użytkownik wybierze powrót lub otworzy inny widok z menu
- **THEN** aplikacja opuszcza `PerformanceView` bez zapisywania stanu w Firestore
- **AND** dotychczasowe dane i filtry innych widoków pozostają bez zmian

#### Scenario: Aktualizacja specyfikacji nawigacji
- **WHEN** zmiana zostanie zarchiwizowana
- **THEN** specyfikacja `main-navigation` zawiera pozycję „Wydajność” jako zawsze widoczną dla zalogowanych
- **AND** nie jest ona traktowana jako moduł opcjonalny

---

### Requirement: Filtr okresu analizy
Widok wydajności SHALL udostępniać filtr okresu z opcjami ostatnie 30 dni, ostatnie 90 dni, bieżący sezon i cały czas, domyślnie ustawiony na 90 dni.

#### Scenario: Domyślny filtr
- **WHEN** użytkownik otworzy widok wydajności po raz pierwszy
- **THEN** wybrany jest filtr „Ostatnie 90 dni”
- **AND** metryki czasowe obejmują okres od początku dnia 90 dni wstecz do dnia dzisiejszego włącznie

#### Scenario: Zmiana na 30 dni
- **WHEN** użytkownik wybierze „Ostatnie 30 dni”
- **THEN** metryki czasowe obejmują okres od początku dnia 30 dni wstecz do dnia dzisiejszego włącznie
- **AND** metryki bieżącego stanu (liczby uli i ulików, rozkład stanów) pozostają aktualne i nie są filtrowane

#### Scenario: Bieżący sezon
- **WHEN** użytkownik wybierze „Bieżący sezon”
- **THEN** okres obejmuje bieżący rok kalendarzowy w lokalnej strefie czasowej użytkownika
- **AND** etykieta pokazuje rok, np. „Sezon 2026”

#### Scenario: Cały czas
- **WHEN** użytkownik wybierze „Cały czas”
- **THEN** metryki czasowe obejmują wszystkie dostępne dane w pamięci
- **AND** metryki nadal respektują brakujące lub nieznane wartości

#### Scenario: Granica okresu
- **WHEN** notatka lub seria ma datę dokładnie na początku wybranego okresu
- **THEN** jest wliczana do metryk okresu
- **AND** rekord z datą o jeden dzień wcześniejszą nie jest wliczany

#### Scenario: Zmiana roku w bieżącym sezonie
- **WHEN** zmieni się rok kalendarzowy
- **THEN** „Bieżący sezon” wskazuje nowy rok
- **AND** dane z poprzedniego roku nie są wliczane do sezonu, ale pozostają dostępne w „Cały czas”

---

### Requirement: Metryki trutowisk
Zakładka „Pasieczyska” SHALL prezentować wyłącznie trutowiska. Dla każdego trutowiska SHALL pokazywać liczby uli i ulików, rozkład stanów B/M/N/UNC/P, liczbę wymagających uwagi, skuteczność unasiennienia oraz częściowe metryki notatek już wczytanych dla jego ulików.

#### Scenario: Rozkład stanów ulików
- **WHEN** trutowisko zawiera uliki w stanach B, M, N, UNC i P
- **THEN** tabela pokazuje liczbę ulików w każdym stanie
- **AND** skróty B/M/N/UNC/P są wyjaśnione w legendzie
- **AND** suma rozkładu jest równa liczbie ulików trutowiska

#### Scenario: Liczba wymagających uwagi
- **WHEN** trutowisko ma 3 uliki w stanie B i 2 w stanie M
- **THEN** `attentionCount` wynosi 5
- **AND** uliki w stanach N, UNC i P nie są wliczane do tej liczby

#### Scenario: Skuteczność unasiennienia
- **WHEN** trutowisko ma 10 ulików, w tym 4 w stanie UNC
- **THEN** `matingSuccessRate` wynosi 40,0%
- **AND** mianownikiem jest łączna liczba ulików, łącznie z P
- **AND** dla trutowiska bez ulików wartość wynosi „—”, a nie 0%

#### Scenario: Notatki w okresie trutowiska
- **WHEN** w pamięci znajdują się notatki z różnych dni dla ulików trutowiska
- **THEN** `notesInPeriod` liczy wyłącznie notatki w wybranym okresie
- **AND** notatki poza okresem nie są wliczane
- **AND** jeżeli notatki nie są wczytane dla części ulików, tabela oznacza metrykę jako „dane częściowe”
- **AND** pasieki towarowe nie są prezentowane ani wliczane

#### Scenario: Data ostatniej notatki
- **WHEN** trutowisko ma wczytane notatki
- **THEN** `lastNoteDate` pokazuje najpóźniejszą znaną datę notatki
- **AND** jeżeli nie ma wczytanej daty notatki, wartość wynosi „—”, a nie data bieżąca

#### Scenario: Średnia notatek na ulik trutowiska
- **WHEN** notatki są wczytane dla 4 ulików trutowiska i łącznie zawierają 12 notatek
- **THEN** `averageNotesPerHive` wynosi 3,0
- **AND** uliki bez wczytanych notatek nie są wliczane do mianownika
- **AND** przy braku ulików z wczytanymi notatkami wartość wynosi „—”

#### Scenario: Trutowisko bez danych
- **WHEN** trutowisko nie ma uli, ulików ani wczytanych notatek
- **THEN** liczniki pokazują 0
- **AND** metryki procentowe i średnie pokazują „—”
- **AND** widok nie zgłasza błędu

### Requirement: Zakres raportu trutowisk
Tabela i eksport CSV SHALL zawierać wyłącznie trutowiska. Tabela SHALL NOT zawierać kolumn „Korpusy” oraz „Ule z matką”.

#### Scenario: Pasieki towarowe poza raportem
- **WHEN** użytkownik ma zarówno trutowiska, jak i pasieki towarowe, i otworzy zakładkę „Pasieczyska”
- **THEN** tabela zawiera wyłącznie trutowiska
- **AND** pasieki towarowe nie pojawiają się w tabeli ani w eksporcie CSV
- **AND** tabela nie zawiera kolumn „Korpusy” i „Ule z matką”

---

### Requirement: Metryki serii hodowlanych
Zakładka „Serie hodowlane” SHALL prezentować liczbę serii, sumy larw/przyjętych/wygryzionych, skuteczność przyjęcia i wygryzienia, rozkład statusów, średni czas trwania, terminowość, wykorzystanie starterów i finiszerów oraz najlepsze linie.

#### Scenario: Sumy i skuteczność
- **WHEN** w okresie są 3 serie z `graftCount` 100, 80 i 50, a znane `acceptedCount` wynosi 60 i 40
- **THEN** `totalGrafted` wynosi 230
- **AND** `totalAccepted` wynosi 100
- **AND** `acceptanceRate` jest liczony jako 100 / 180 (tylko serie z znanym `acceptedCount`)
- **AND** seria bez `acceptedCount` nie jest traktowana jako 0

#### Scenario: Skuteczność wygryzienia
- **WHEN** znane `emergedCount` wynosi łącznie 45, a `graftCount` serii z znanym `emergedCount` wynosi 150
- **THEN** `emergenceRate` wynosi 30,0%
- **AND** przy braku danych o wygryzionych wartość wynosi „—”

#### Scenario: Rozkład statusów
- **WHEN** serie w okresie mają różne statusy
- **THEN** tabela pokazuje liczbę serii w statusach `Planned`, `InStarter`, `InFinisher`, `InIncubator` i `Completed`
- **AND** suma statusów jest równa `batchCount`

#### Scenario: Średni czas trwania
- **WHEN** 2 zakończone serie mają `graftedAt` i `emergenceAt`
- **THEN** `averageDurationDays` jest średnią liczbą dni między tymi datami
- **AND** serie niezakończone lub bez dat nie są wliczane
- **AND** przy braku takich serii wartość wynosi „—”

#### Scenario: Terminowość
- **WHEN** zakończona seria ma `emergenceAt` nie późniejsze niż planowana data `graftedAt + emergenceDay`
- **THEN** jest liczona jako zakończona terminowo
- **AND** `onTimeCompletionRate` jest procentem takich serii wśród zakończonych serii z datami
- **AND** przy braku danych wartość wynosi „—”

#### Scenario: Wykorzystanie starterów i finiszerów
- **WHEN** w okresie użyto 2 z 4 starterów i 1 z 3 finiszerów
- **THEN** `starterUtilization` wynosi 50%, a `finisherUtilization` około 33,3%
- **AND** tabela pokazuje również średnią liczbę serii na użyty zasób
- **AND** przy braku zasobów wartość wynosi „—”

#### Scenario: Najlepsze linie
- **WHEN** serie są powiązane z breeder queens różnych linii
- **THEN** `topLines` pokazuje do 5 linii posortowanych malejąco po sumie `emergedCount`, a następnie po liczbie serii
- **AND** linia bez wygryzionych może być pokazana, jeśli ma serie
- **AND** przy braku serii sekcja pokazuje „brak danych”

#### Scenario: Seria bez powiązanej linii
- **WHEN** seria wskazuje breeder queen, którego nie ma w pamięci
- **THEN** jest wliczana do sum i statusów
- **AND** nie jest przypisywana do żadnej linii w `topLines`
- **AND** widok nie zgłasza błędu

---

### Requirement: Źródło danych, brak nowych odczytów i memoizacja
Widok wydajności SHALL obliczać metryki wyłącznie z danych już obecnych w pamięci i SHALL memoizować wyniki po wersji danych, bez nowych odczytów Firestore i bez zapisu.

#### Scenario: Brak nowych odczytów Firestore
- **WHEN** użytkownik otwiera widok wydajności i zmienia zakładki lub filtr
- **THEN** aplikacja nie wykonuje nowych zapytań `getDocs`, `onSnapshot` ani zapisów
- **AND** korzysta wyłącznie z `model.apiaries`, już wczytanych notatek indeksowanych w `model.notesByHive` i `model.queenRearingData`

#### Scenario: Częściowe dane notatek trutowiska
- **WHEN** notatki są wczytane tylko dla jednego ulika trutowiska
- **THEN** metryki notatek obejmują wyłącznie ten ulik
- **AND** interfejs oznacza je jako „dane częściowe”
- **AND** brak notatek nie jest prezentowany jako 0 dla całego trutowiska
- **AND** pasieki towarowe nie są prezentowane ani wliczane

#### Scenario: Memoizacja wyniku
- **WHEN** dane, filtr i zakładka nie zmieniły się między dwoma renderami
- **THEN** aplikacja używa zapamiętanego wyniku zamiast ponownie liczyć metryki
- **AND** po zmianie danych, filtra lub zakładki wynik jest przeliczany

#### Scenario: Zmiana danych w pamięci
- **WHEN** w pamięci zmieni się liczba uli, ulików, notatek lub serii
- **THEN** wersja danych zmienia się i metryki są przeliczane
- **AND** widok pokazuje aktualne wartości bez odświeżania strony

#### Scenario: Brak zapisu stanu
- **WHEN** użytkownik zmienia filtr lub zakładkę
- **THEN** aplikacja nie zapisuje stanu w Firestore ani w profilu użytkownika
- **AND** po ponownym otwarciu widoku obowiązuje filtr domyślny 90 dni

---

### Requirement: Stany puste i mała liczba danych
Widok wydajności SHALL bezpiecznie prezentować brak danych, pojedyncze rekordy i niepełne wartości bez błędów oraz bez mylącego zera.

#### Scenario: Brak trutowisk
- **WHEN** użytkownik otworzy zakładkę „Pasieczyska”, a lista trutowisk jest pusta
- **THEN** widok pokazuje „Brak trutowisk do analizy”
- **AND** nie renderuje pustej tabeli ani błędów

#### Scenario: Same pasieki towarowe
- **WHEN** użytkownik ma wyłącznie pasieki towarowe
- **THEN** zakładka „Pasieczyska” pokazuje „Brak trutowisk do analizy”
- **AND** pasieki towarowe nie są prezentowane jako wiersze ani metryki

#### Scenario: Brak serii
- **WHEN** użytkownik otworzy zakładkę „Serie hodowlane”, a lista serii jest pusta
- **THEN** widok pokazuje „Brak serii hodowlanych do analizy”
- **AND** filtr okresu pozostaje dostępny

#### Scenario: Brak danych w okresie
- **WHEN** istnieją dane, ale żadna notatka lub seria nie mieści się w wybranym okresie
- **THEN** widok pokazuje „Brak danych w wybranym okresie”
- **AND** sugeruje zmianę filtra na szerszy
- **AND** metryki bieżącego stanu nadal są widoczne

#### Scenario: Pojedyncze trutowisko
- **WHEN** użytkownik ma tylko jedno trutowisko
- **THEN** metryki są widoczne
- **AND** widok nie próbuje tworzyć porównania ani rankingu z jednym elementem

#### Scenario: Niepełne dane serii
- **WHEN** część serii nie ma `acceptedCount` lub `emergedCount`
- **THEN** metryki pokazują wartości dla znanych danych
- **AND** interfejs informuje o niepełnych danych
- **AND** brakujące wartości nie są traktowane jako 0

---

### Requirement: Wizualizacja, responsywność, i18n i tryb ciemny
Widok wydajności SHALL używać prostych wizualizacji CSS bez biblioteki wykresów i SHALL być responsywny, przetłumaczony PL/EN oraz czytelny w trybie jasnym i ciemnym (`dark:`).

#### Scenario: Rozkłady jako słupki CSS
- **WHEN** widok prezentuje rozkład stanów ulików lub statusów serii
- **THEN** używa poziomych słupków CSS z etykietami i liczbami
- **AND** nie ładuje zewnętrznej biblioteki wykresów ani obrazów wykresów

#### Scenario: Tryb jasny i ciemny
- **WHEN** użytkownik przełączy tryb jasny lub ciemny
- **THEN** tła, teksty, słupki, obramowania i stany hover mają wystarczający kontrast
- **AND** kolory stanów B/M/N/UNC/P pozostają rozróżnialne

#### Scenario: Przełączenie języka
- **WHEN** użytkownik zmieni język aplikacji na polski lub angielski
- **THEN** nazwy zakładek, metryk, legendy, filtrów i komunikatów są wyświetlane w wybranym języku
- **AND** liczby są formatowane zgodnie z lokalizacją
- **AND** nie pojawiają się nieprzetłumaczone teksty

#### Scenario: Układ mobilny
- **WHEN** użytkownik otworzy widok wydajności na wąskim ekranie
- **THEN** tabela przechodzi w karty lub przewijanie poziome z czytelnymi nagłówkami
- **AND** filtry i zakładki pozostają dostępne dotykowo
- **AND** nie występuje poziome przewijanie całej strony

#### Scenario: Legenda metryk
- **WHEN** użytkownik nie zna skrótów B/M/N/UNC/P
- **THEN** widzi legendę wyjaśniającą stany oraz sposób liczenia skuteczności i „danych częściowych”
- **AND** legenda jest dostępna w obu językach

---

### Requirement: Opcjonalny eksport CSV podsumowania
Widok wydajności SHALL udostępniać eksport CSV aktualnej zakładki i filtra wyłącznie przez wspólne narzędzie CSV, bez duplikowania implementacji. W zakładce „Pasieczyska” eksport SHALL obejmować wyłącznie trutowiska.

#### Scenario: Eksport dostępny
- **WHEN** wspólne narzędzie CSV z `queen-rearing-csv-export` jest dostępne
- **THEN** widok pokazuje akcję „Eksport CSV”
- **AND** eksport zawiera podsumowanie aktualnie wybranej zakładki i filtra
- **AND** plik jest kodowany w UTF-8 z BOM i poprawnie escapuje przecinki, cudzysłowy oraz nowe linie

#### Scenario: Eksport bez pasiek towarowych
- **WHEN** użytkownik ma trutowiska i pasieki towarowe i wyeksportuje zakładkę „Pasieczyska”
- **THEN** plik CSV zawiera wyłącznie wiersze trutowisk
- **AND** nie zawiera wierszy ani kolumn właściwych pasiekom towarowym

#### Scenario: Eksport niedostępny
- **WHEN** wspólne narzędzie CSV nie jest jeszcze wdrożone
- **THEN** akcja „Eksport CSV” jest ukryta
- **AND** pozostałe funkcje widoku działają bez zmian
- **AND** aplikacja nie implementuje lokalnego duplikatu eksportu

#### Scenario: Eksport pustego widoku
- **WHEN** użytkownik uruchomi eksport, a wybrany widok nie ma danych
- **THEN** eksport jest nieaktywny lub generuje plik wyłącznie z nagłówkami
- **AND** aplikacja nie zgłasza błędu

---

### Requirement: Testy metryk i widoku wydajności
Zmiana SHALL być pokryta testami jednostkowymi czystych funkcji metryk oraz testami E2E widoku, filtra i nawigacji.

#### Scenario: Testy jednostkowe metryk trutowisk
- **WHEN** uruchomione zostaną testy Elm
- **THEN** fixture'y obejmują rozkład B/M/N/UNC/P, `attentionCount`, skuteczność unasiennienia, częściowe notatki trutowiska w okresie, ostatnią notatkę i średnią notatek
- **AND** testy obejmują przypadek zerowego mianownika i braku danych
- **AND** testy potwierdzają, że metryki i CSV pomijają pasieki towarowe

#### Scenario: Testy jednostkowe metryk serii
- **WHEN** uruchomione zostaną testy Elm
- **THEN** fixture'y obejmują sumy, skuteczność przyjęcia i wygryzienia, rozkład statusów, średni czas trwania, terminowość, wykorzystanie starterów/finiszerów i `topLines`
- **AND** testy weryfikują pomijanie nieznanych wartości zamiast traktowania ich jako 0

#### Scenario: Testy granic okresu
- **WHEN** uruchomione zostaną testy filtra
- **THEN** obejmują dzień początkowy włącznie, dzień przed okresem, zmianę roku i „cały czas”
- **AND** testy nie zależą od bieżącej daty systemowej — używają wstrzykniętej daty

#### Scenario: Test E2E nawigacji i filtra
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje wejście z menu, przejście między zakładkami, zmianę filtra, wejście z nagłówka trutowiska i hodowli matek, brak akcji w nagłówku pasieki towarowej oraz powrót
- **AND** weryfikuje, że tabela i CSV nie zawierają pasiek towarowych
- **AND** weryfikuje, że widok nie wykonuje nowych odczytów Firestore

#### Scenario: Test E2E stanów pustych i motywów
- **WHEN** uruchomiony zostanie scenariusz E2E
- **THEN** obejmuje brak trutowisk, wyłącznie pasieki towarowe, brak serii, brak danych w okresie, tryb ciemny, język angielski i układ mobilny
- **AND** każdy stan pokazuje czytelny komunikat bez błędów w konsoli
