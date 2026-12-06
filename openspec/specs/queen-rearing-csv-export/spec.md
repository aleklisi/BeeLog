# Queen Rearing CSV Export Specification

## Purpose

Umożliwia pszczelarzom eksportowanie serii hodowlanych i zasobów do plików CSV, aby analizować je poza aplikacją, archiwizować sezon i przekazywać dane współpracownikom.

## Requirements

### Requirement: Sekcja eksportu z dwiema akcjami CSV
Widok Hodowli matek SHALL zawierać podwidok „Eksport”, wybierany czwartym przyciskiem przełącznika podwidoków po „Zestawieniach”, z dwiema osobnymi akcjami: „Serie matek” i „Zasoby hodowlane”. Sekcja eksportu SHALL być renderowana wyłącznie w tym podwidoku. Każda akcja SHALL generować odrębny plik CSV.

#### Scenario: Widoczność przycisku podwidoku eksportu
- **WHEN** użytkownik otworzy widok Hodowli matek
- **THEN** widzi przełącznik z czterema podwidokami: „Lista serii”, „Kalendarz prac”, „Zestawienia” i „Eksport”
- **AND** przycisk „Eksport” znajduje się po „Zestawieniach”

#### Scenario: Widoczność sekcji eksportu w podwidoku eksportu
- **WHEN** użytkownik wybierze podwidok „Eksport”
- **THEN** widzi sekcję „Eksport” z dwiema akcjami CSV i krótkim opisem ich zakresu

#### Scenario: Brak sekcji eksportu poza podwidokiem eksportu
- **WHEN** użytkownik przebywa w podwidoku „Lista serii”, „Kalendarz prac”, „Zestawienia” albo w szczegółach serii
- **THEN** sekcja „Eksport” i jej akcje CSV nie są renderowane

#### Scenario: Eksport serii matek
- **WHEN** użytkownik wybierze „Serie matek”, a dane serii są dostępne
- **THEN** aplikacja generuje i pobiera plik CSV zawierający wyłącznie serie hodowlane

#### Scenario: Eksport zasobów hodowlanych
- **WHEN** użytkownik wybierze „Zasoby hodowlane”, a dane zasobów są dostępne
- **THEN** aplikacja generuje i pobiera plik CSV zawierający matki reproduktorki, startery, finishery i ramki hodowlane

#### Scenario: Brak eksportu zbiorczego
- **WHEN** użytkownik korzysta z podwidoku „Eksport”
- **THEN** aplikacja nie wymaga archiwum ZIP ani zewnętrznej biblioteki do pakowania plików

### Requirement: Format i kodowanie CSV
Wygenerowany plik SHALL być kodowany w UTF-8 z BOM, SHALL używać średnika `;` jako separatora pól, cytowania zgodnego z RFC 4180 oraz końców linii CRLF. Nagłówki SHALL być tłumaczone na aktywny język, a kolejność kolumn SHALL być stała.

#### Scenario: Poprawne otwarcie w polskim Excelu
- **WHEN** użytkownik otworzy wygenerowany plik w arkuszu kalkulacyjnym
- **THEN** polskie znaki są czytelne, a kolumny są rozdzielone średnikiem

#### Scenario: Pole zawierające separator
- **WHEN** wartość pola zawiera średnik
- **THEN** pole jest ujęte w cudzysłowy, aby nie rozdzieliło kolumny

#### Scenario: Pole zawierające cudzysłów
- **WHEN** wartość pola zawiera znak `"`
- **THEN** pole jest ujęte w cudzysłowy, a każdy wewnętrzny cudzysłów jest podwojony

#### Scenario: Pole zawierające znak nowej linii
- **WHEN** wartość pola zawiera CR lub LF
- **THEN** pole jest ujęte w cudzysłowy, a rekord nie rozpada się na dodatkowe wiersze

#### Scenario: Puste pole
- **WHEN** wartość jest nieobecna
- **THEN** w pliku występuje puste pole, bez tekstu „null”, „undefined” ani „-”

#### Scenario: Nagłówki w języku angielskim
- **WHEN** aktywnym językiem jest angielski
- **THEN** nagłówki kolumn są wyświetlane po angielsku, a kolejność kolumn pozostaje taka sama jak po polsku

### Requirement: Zawartość eksportu serii matek
Eksport serii SHALL zawierać w stałej kolejności: numer serii, status, rasę/linię, numer ula matki reproduktorki, numer ramki hodowlanej, starter, finishera, datę przełożenia larw, datę transferu do startera, datę izolacji, datę wygryzienia, `graftCount`, `acceptedCount`, `emergedCount`, numer listwy w cieplarce oraz link do karty Trello.

#### Scenario: Wiersz kompletnej serii
- **WHEN** seria ma przypisaną reproduktorkę, ramkę, startera i finishera oraz zapisane terminy i liczniki
- **THEN** jej wiersz CSV zawiera wszystkie te wartości w ustalonej kolejności kolumn

#### Scenario: Seria bez przypisanego startera lub finishera
- **WHEN** seria nie ma przypisanego startera albo finishera
- **THEN** odpowiednie pole w wierszu pozostaje puste, a pozostałe dane serii są eksportowane

#### Scenario: Status serii w aktywnym języku
- **WHEN** seria ma status `W_STARTERZE` lub inny status cyklu
- **THEN** w CSV znajduje się czytelna etykieta statusu w aktywnym języku, a nie surowy identyfikator

#### Scenario: Seria bez karty Trello
- **WHEN** seria nie ma linku do karty Trello
- **THEN** kolumna linku Trello pozostaje pusta

#### Scenario: Data w formacie lokalnym
- **WHEN** seria ma zapisane daty etapów
- **THEN** daty są eksportowane jako lokalne stringi `YYYY-MM-DD` bez przesunięcia UTC

### Requirement: Zawartość eksportu zasobów hodowlanych
Eksport zasobów SHALL zawierać w stałej kolejności: typ zasobu, identyfikator, numer ula, nazwę, rasę, linię, kolor opalitka, numer opalitka, status aktywności, dostępność, liczbę ukończonych serii, aktywną serię, numer ramki, liczbę larw, kod NFC oraz link NFC.

#### Scenario: Wiersz matki reproduktorki
- **WHEN** eksportowane są matki reproduktorki
- **THEN** każda matka ma wypełnione pola typu, identyfikatora, numeru ula, rasy, linii, koloru, numeru opalitka i statusu aktywności, także gdy jest nieaktywna

#### Scenario: Wiersz startera lub finishera
- **WHEN** eksportowane są startery lub finishery
- **THEN** każdy zasób ma wypełnione pola typu, nazwy, numeru ula, dostępności, liczby ukończonych serii i aktywnej serii
- **AND** kolumna statusu aktywności pozostaje pusta dla zasobów bez tego stanu

#### Scenario: Wiersz ramki hodowlanej
- **WHEN** eksportowane są ramki hodowlane
- **THEN** każda ramka ma wypełnione pola typu, identyfikatora, numeru ramki, liczby larw, kodu NFC i linku NFC
- **AND** kolumna statusu aktywności pozostaje pusta dla ramki
- **AND** kolumny nieistotne dla ramki pozostają puste

#### Scenario: Dostępność zasobu w aktywnym języku
- **WHEN** zasób ma dostępność `PUSTY` lub `ZAJETY`
- **THEN** w CSV znajduje się czytelna etykieta dostępności w aktywnym języku

#### Scenario: Status aktywności matki reproduktorki
- **WHEN** eksportowana jest aktywna lub nieaktywna matka reproduktorka
- **THEN** kolumna statusu aktywności zawiera przetłumaczoną wartość

### Requirement: Nazwy plików i pobieranie po stronie klienta
Aplikacja SHALL nazywać pliki `beelog-hodowla-matek-serie-YYYY-MM-DD.csv` oraz `beelog-hodowla-matek-zasoby-YYYY-MM-DD.csv`, gdzie data jest lokalną datą wygenerowania. Pobieranie SHALL odbywać się po stronie klienta przez `Blob` i link `download`, bez udziału serwera.

#### Scenario: Nazwa pliku serii
- **WHEN** użytkownik wyeksportuje serie w dniu 2026-12-04
- **THEN** pobrany plik nazywa się `beelog-hodowla-matek-serie-2026-12-04.csv`

#### Scenario: Nazwa pliku zasobów
- **WHEN** użytkownik wyeksportuje zasoby w dniu 2026-12-04
- **THEN** pobrany plik nazywa się `beelog-hodowla-matek-zasoby-2026-12-04.csv`

#### Scenario: Pobieranie bez serwera
- **WHEN** użytkownik uruchomi eksport
- **THEN** plik jest tworzony w przeglądarce i pobierany bez wywołania endpointu serwerowego
- **AND** tymczasowy URL obiektu jest zwalniany po pobraniu

#### Scenario: Data generowania bez UTC
- **WHEN** użytkownik generuje plik późnym wieczorem w swojej strefie czasowej
- **THEN** w nazwie pliku występuje jego lokalna data, a nie data przesunięta przez UTC

### Requirement: Obsługa braku danych
Jeżeli brak jest danych dla danego eksportu, aplikacja SHALL wyłączyć odpowiednią akcję, SHALL wyjaśnić przyczynę w podpowiedzi i SHALL NOT generować pliku z samymi nagłówkami.

#### Scenario: Brak serii
- **WHEN** moduł hodowli matek nie zawiera żadnej serii
- **THEN** akcja „Serie matek” jest nieaktywna, ma `aria-disabled="true"` i podpowiedź o braku danych

#### Scenario: Brak zasobów
- **WHEN** moduł hodowli matek nie zawiera żadnych zasobów
- **THEN** akcja „Zasoby hodowlane” jest nieaktywna i wyjaśnia brak danych

#### Scenario: Dane pojawiają się po wczytaniu
- **WHEN** dane serii lub zasobów zostaną wczytane po otwarciu widoku
- **THEN** odpowiedni przycisk eksportu staje się aktywny bez przeładowania strony

#### Scenario: Brak pliku z nagłówkiem
- **WHEN** użytkownik nie może wyeksportować danych z powodu ich braku
- **THEN** aplikacja nie tworzy ani nie pobiera pliku zawierającego wyłącznie wiersz nagłówków

### Requirement: Spójność interfejsu, i18n i tryb ciemny
Sekcja eksportu SHALL być spójna wizualnie z BeeLog, czytelna w trybie jasnym i ciemnym (`dark:`), w pełni przetłumaczona i dostępna dotykowo oraz z klawiatury.

#### Scenario: Widok w trybie ciemnym
- **WHEN** użytkownik korzysta z trybu ciemnego
- **THEN** przyciski eksportu, opisy i podpowiedzi mają czytelny kontrast oraz widoczne stany hover i focus

#### Scenario: Widok w języku angielskim
- **WHEN** aktywnym językiem jest angielski
- **THEN** nazwa sekcji, etykiety przycisków, opisy i podpowiedzi są wyświetlane po angielsku

#### Scenario: Obsługa dotykowa
- **WHEN** użytkownik korzysta z ekranu dotykowego
- **THEN** każdy przycisk eksportu ma obszar aktywacji co najmniej 44 px i nie nachodzi na sąsiednie akcje

#### Scenario: Obsługa klawiaturą
- **WHEN** użytkownik porusza się klawiaturą po sekcji eksportu
- **THEN** fokus jest widoczny, a aktywny przycisk można uruchomić klawiszem Enter lub Space

#### Scenario: Stan nieaktywny jest czytelny
- **WHEN** przycisk eksportu jest nieaktywny
- **THEN** pozostaje czytelny, ma obniżoną lecz wystarczającą widoczność i nie wygląda jak aktywna akcja

### Requirement: Testy generatora i pobierania
Zmiana SHALL być pokryta testami jednostkowymi generatora CSV oraz testem E2E pobierania i parsowania pliku.

#### Scenario: Testy escapowania i formatu
- **WHEN** uruchomione są testy jednostkowe generatora CSV
- **THEN** pokrywają średnik, cudzysłów, CR/LF, polskie znaki, puste pola, BOM, CRLF i stałą kolejność kolumn

#### Scenario: Testy mapowania danych
- **WHEN** uruchomione są testy jednostkowe zawartości
- **THEN** pokrywają mapowanie serii i zasobów, tłumaczenie statusów i dostępności oraz puste wartości

#### Scenario: Test E2E pobrania
- **WHEN** uruchomiony jest test E2E eksportu
- **THEN** test klika eksport, przechwytuje pobranie, odczytuje plik i weryfikuje nagłówki oraz wybrane wiersze

#### Scenario: Test E2E pustych danych
- **WHEN** uruchomiony jest test E2E przy braku danych
- **THEN** test potwierdza, że przycisk jest nieaktywny i nie następuje pobranie pliku
