# Proposal

## Why
Pszczelarze korzystający z modułu hodowli matek potrzebują wyeksportować dane do pliku CSV, aby analizować je w arkuszu kalkulacyjnym, archiwizować sezon lub przekazać dane współpracownikom. Obecnie dane są dostępne wyłącznie w aplikacji, a ręczne przepisywanie serii i zasobów jest czasochłonne i podatne na błędy.

## What Changes
- Dodanie sekcji „Eksport” w widoku Hodowli matek z dwoma osobnymi akcjami: „Serie matek” i „Zasoby hodowlane”.
- Eksport serii hodowlanych do CSV z pełnym zestawem kolumn opisujących status, linię, zasoby, terminy i liczniki.
- Eksport zasobów hodowlanych do CSV: matki reproduktorki, startery, finishery i ramki hodowlane.
- Wspólny, testowalny generator CSV: UTF-8 z BOM, separator `;`, cytowanie RFC 4180, końce linii CRLF, nagłówki w aktywnym języku.
- Pobieranie pliku po stronie klienta przez `Blob` i link `download`; bez udziału serwera.
- Zachowanie spójności z BeeLog (Elm MVU, tryb jasny/ciemny `dark:`, i18n, testy `make elm_test`, `make e2e_test`).

## Decisions

### Dwa osobne eksporty
- Zamiast jednego archiwum ZIP wprowadzamy dwa niezależne przyciski CSV: „Serie matek” i „Zasoby hodowlane”. Dzięki temu nie potrzebujemy zewnętrznej biblioteki ZIP ani nowej zależności.
- Oba przyciski znajdują się w nowej sekcji „Eksport” w widoku Hodowli matek, obok siebie lub w grupie akcji, z krótkim opisem zakresu danych.
- Wspólny eksport zbiorczy (ZIP) jest poza zakresem tej zmiany i może powstać później jako osobna zmiana.

### Format pliku
- Kodowanie UTF-8 z BOM (`\uFEFF`), aby polskie znaki poprawnie otwierały się w Excelu.
- Separator pól: średnik `;` (domyślny separator polskiego Excela).
- Cytowanie zgodne z RFC 4180: pole zawierające `;`, `"`, CR lub LF jest ujmowane w cudzysłowy, a wewnętrzne cudzysłowy są podwajane.
- Końce linii: CRLF (`\r\n`).
- Nagłówki kolumn są tłumaczone na aktywny język; kolejność kolumn jest stała i niezależna od języka.
- Puste wartości są reprezentowane jako puste pole, bez tekstu „null” ani „-”.

### Zawartość eksportu serii
Stała kolejność kolumn:
1. numer serii,
2. status,
3. rasa/linia,
4. numer ula matki reproduktorki,
5. numer ramki hodowlanej,
6. starter,
7. finisher,
8. data przełożenia larw,
9. data transferu do startera,
10. data izolacji,
11. data wygryzienia,
12. `graftCount`,
13. `acceptedCount`,
14. `emergedCount`,
15. numer listwy w cieplarce,
16. link do karty Trello.

- Wartości statusu są prezentowane jako czytelne etykiety w aktywnym języku, a nie surowe identyfikatory (`W_STARTERZE` itd.).
- Nazwy startera i finishera pochodzą z powiązanych zasobów; przy braku przypisania pole pozostaje puste.
- Link Trello jest eksportowany tylko wtedy, gdy istnieje; w przeciwnym razie pole jest puste.

### Zawartość eksportu zasobów
Stała kolejność kolumn:
1. typ zasobu (matka reproduktorka / starter / finisher / ramka hodowlana),
2. identyfikator,
3. numer ula,
4. nazwa,
5. rasa,
6. linia,
7. kolor opalitka,
8. numer opalitka,
9. status aktywności matki reproduktorki (puste dla pozostałych typów),
10. dostępność,
11. liczba ukończonych serii,
12. aktywna seria,
13. numer ramki,
14. liczba larw,
15. kod NFC,
16. link NFC.

- Kolumny nieistotne dla danego typu zasobu pozostają puste (np. ramka hodowlana nie ma dostępności).
- Wartość dostępności jest tłumaczona (`PUSTY`/`ZAJETY`) na aktywny język.
- Ramki hodowlane są eksportowane z numerem, liczbą larw oraz kodem i linkiem NFC.

### Nazwy plików i pobieranie
- Serie: `beelog-hodowla-matek-serie-YYYY-MM-DD.csv`.
- Zasoby: `beelog-hodowla-matek-zasoby-YYYY-MM-DD.csv`.
- `YYYY-MM-DD` to lokalna data wygenerowania pliku (`model.currentDate`), bez konwersji UTC.
- Pobieranie odbywa się w całości po stronie klienta: `Blob` z typem `text/csv;charset=utf-8`, tymczasowy URL i ukryty link `download`; URL jest zwalniany po pobraniu.
- Nie dodajemy endpointu serwerowego, Cloud Function ani zapisu pliku w Firestore.

### Puste dane
- Jeżeli brak jest danych dla danego eksportu, przycisk jest nieaktywny (`disabled` + `aria-disabled="true"`) i ma podpowiedź wyjaśniającą brak danych.
- Aplikacja nie generuje pliku zawierającego wyłącznie nagłówki.
- Po pojawieniu się danych przycisk automatycznie staje się aktywny bez przeładowania widoku.

### Spójność interfejsu
- Sekcja „Eksport” jest czytelna w trybie jasnym i ciemnym (`dark:`), w pełni przetłumaczona (PL/EN) i dostępna dotykowo (min. 44 px).
- Przyciski eksportu korzystają z istniejącej roli głównej lub drugorzędnej; nie wprowadzamy nowych kolorów semantycznych.
- Komunikaty o braku danych i ewentualnym błędzie generowania są dostępne dla czytników ekranu.

### Testy
- Testy jednostkowe generatora CSV: escapowanie `;`, `"`, CR/LF, polskich znaków, pustych pól, BOM i CRLF, stała kolejność kolumn.
- Testy jednostkowe zawartości: mapowanie serii i zasobów na wiersze, tłumaczenie statusów/dostępności, puste wartości.
- Test E2E: kliknięcie eksportu, przechwycenie pobrania, odczyt pliku i weryfikacja nagłówków oraz wybranych wierszy; test nieaktywnego przycisku przy braku danych.

## Capabilities

### New Capabilities

- `queen-rearing-csv-export`: Client-side CSV exports for queen-rearing series and breeding resources.

### Modified Capabilities

None.

## Impact
- Affected specs: `queen-rearing-csv-export`; pośrednio `queen-rearing` (sekcja eksportu) i `ui-component-standards` (spójność akcji).
- Affected code: nowy moduł generatora CSV (czysty Elm), `Views/QueenRearing.elm` (sekcja „Eksport”), `Main.elm` (obsługa komunikatu pobrania/portu lub `Blob`), `I18n.elm`, style Tailwind `dark:`, testy `make elm_test` i `make e2e_test`.

## Pytania i odpowiedzi

- Czy w eksporcie serii kolumna „rasa/linia” ma być jedną połączoną wartością, czy dwiema osobnymi kolumnami? Przyjęto jedną połączoną etykietę spójną z widokiem, ale Excel może preferować rozdzielenie.
- Czy eksport zasobów powinien zawierać także nieaktywne matki reproduktorki? Tak — eksport archiwalny zawiera osobną przetłumaczoną kolumnę statusu aktywności.
- Czy potrzebny jest eksport uwzględniający bieżące filtry listy serii (wyszukiwanie/status), czy zawsze pełny zestaw? Przyjęto pełny zestaw, aby uniknąć nieporozumień; można dodać później osobny wariant.
