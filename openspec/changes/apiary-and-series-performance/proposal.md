# Proposal: Analiza wydajności pasieczysk i serii hodowlanych

## Why
Pszczelarze prowadzący wiele pasieczysk oraz serii hodowlanych potrzebują zbiorczego podglądu wydajności i skuteczności, aby porównywać lokalizacje oraz serie między sobą i podejmować lepsze decyzje hodowlane i gospodarcze. Obecne dane są rozproszone po widokach pasieczysk, uli i hodowli matek; brakuje jednego miejsca z metrykami, filtrem okresu i eksportem podsumowania.

## What Changes
- Dodanie widoku `PerformanceView` z dwiema zakładkami: „Pasieczyska” i „Serie hodowlane”.
- Wejście do widoku z menu głównego (zawsze dla zalogowanych) oraz z nagłówków pasieczyska i hodowli matek.
- Metryki pasieczysk: liczby uli/ulików, rozkład stanów hodowlanych, liczba wymagających uwagi, notatki i przeglądy w okresie, data ostatniego przeglądu, skuteczność unasiennienia, średnia notatek na ul; dla pasieczysk towarowych: liczba uli, korpusów, obecność matki i zaległe przeglądy.
- Metryki serii hodowlanych: liczba serii, sumy larw/przyjętych/wygryzionych, skuteczność, rozkład statusów, średni czas trwania, terminowość, wykorzystanie starterów/finiszerów i najlepsze linie.
- Filtr okresu: ostatnie 30 dni, ostatnie 90 dni, bieżący sezon, cały czas; domyślnie 90 dni.
- Obliczenia wyłącznie na danych już wczytanych do pamięci; bez nowych odczytów Firestore, z memoizacją po wersji danych.
- Proste wizualizacje CSS (słupki/tabele), bez biblioteki wykresów; responsywność, `dark:`, i18n PL/EN.
- Opcjonalny eksport CSV podsumowania przez wspólne narzędzie z `queen-rearing-csv-export`; bez niego eksport jest odroczony.
- Testy jednostkowe metryk na fixture'ach i testy E2E widoku/filtra. Bez persistence i bez nowych kolekcji.

## Decisions

### Nawigacja i struktura widoku
- Nowy `ViewState.PerformanceView` z podstanem `PerformanceTab = PerformanceApiaries | PerformanceSeries`.
- Widok jest dostępny z menu głównego **zawsze** dla zalogowanego użytkownika, niezależnie od tego, czy moduły „Pasieczyska towarowe”, „Trutowiska” i „Hodowla matek” są włączone. Pozwala to korzystać z metryk nawet przy wyłączonym module, o ile dane istnieją.
- Menu główne otrzymuje pozycję „Wydajność” (EN: „Performance”). Wejście domyślnie otwiera zakładkę „Pasieczyska” z filtrem 90 dni.
- W nagłówku widoku pasieczyska (towarowego i trutowiska) pojawia się akcja „Wydajność”, która otwiera `PerformanceView` na zakładce „Pasieczyska” z podświetlonym lub wstępnie wybranym tym pasieczyskiem.
- W nagłówku hodowli matek pojawia się akcja „Wydajność”, która otwiera zakładkę „Serie hodowlane”.
- Zmiana zakładki i filtra odbywa się w pamięci widoku; nie wymaga nowego route'a ani zapisu w Firestore. Opcjonalnie można odzwierciedlić stan w `#performance/...`, ale nie jest to wymagane w MVP.
- `main-navigation` musi zostać zaktualizowane przy archiwizacji zmiany: pozycja „Wydajność” jest zawsze widoczna dla zalogowanych, obok Settings i Logout, i nie znika po wyłączeniu modułów.

### Filtr okresu
- Opcje: `last30`, `last90`, `currentSeason`, `allTime`; domyślnie `last90`.
- „Bieżący sezon” oznacza bieżący rok kalendarzowy w lokalnej strefie czasowej użytkownika (1 stycznia–31 grudnia). Etykieta pokazuje rok, np. „Sezon 2026”. Decyzja jest prosta i testowalna; sezon biologiczny (np. marzec–październik) można dodać później.
- Zakres dat liczony jest od początku dnia `currentDate` wstecz o 30/90 dni (włącznie z dniem dzisiejszym).
- Filtr wpływa na metryki zależne od czasu: notatki/przeglądy, serie (po `graftedAt`). Metryki będące bieżącym stanem (liczba uli, korpusów, rozkład stanów) są zawsze aktualne i nie są filtrowane.
- „Data ostatniego przeglądu” jest zawsze ostatnią znaną datą, niezależnie od filtra; interfejs oznacza ją jako zaległą, jeśli jest starsza niż 30 dni.
- Brak danych w wybranym okresie nie jest błędem: metryki pokazują „—”, „brak danych” lub 0 zgodnie z definicją metryki.

### Metryki pasieczysk
Dla każdego pasieczyska:
- `hiveCount` — liczba uli towarowych (`apiary.hives`).
- `ulikCount` — liczba ulików weselnych (`apiary.uliki`).
- `matingStateDistribution` — liczby ulików w stanach: B (bezmatek), M (matecznik), N (matka nieunasienniona / wygryziona), UNC (matka unasienniona czerwiąca). Stan P (pusty ulik) jest liczony osobno i prezentowany jako dodatkowa wartość, aby nie zniekształcać rozkładu hodowlanego.
- `attentionCount` — liczba ulików w stanach B lub M (wymagają interwencji). Dla pasieczyska towarowego analogicznie liczona jest liczba uli z zaległym przeglądem (patrz niżej).
- `notesInPeriod` — liczba notatek w wybranym okresie, wyliczona z notatek aktualnie wczytanych do pamięci.
- `lastInspectionDate` — najpóźniejszy znany timestamp notatki wśród uli pasieczyska; „—” gdy brak wczytanych notatek, „brak” gdy wczytano i nie ma żadnej.
- `matingSuccessRate` — `UNC / ulikCount` (wszystkie uliki, łącznie z P), prezentowany jako procent z jednym miejscem po przecinku; „—” gdy `ulikCount == 0`.
- `averageNotesPerHive` — suma wczytanych notatek / liczba uli, dla których notatki są wczytane; „—” gdy brak takich uli.
- Dla pasieczyska towarowego dodatkowo:
  - `korpusCount` — suma długości `korpusy` wszystkich uli;
  - `queenPresenceCount` — liczba uli, w których co najmniej jeden korpus ma `hasQueen == true`;
  - `overdueInspectionCount` — liczba uli, których ostatnia znana notatka jest starsza niż 30 dni; liczone wyłącznie dla uli z wczytanymi notatkami, z wyraźnym oznaczeniem „dane częściowe”.
- „Uwaga” w tabeli zbiera `attentionCount` (uliki B/M) oraz `overdueInspectionCount` (ule towarowe), z rozbiciem w tooltipie/legendzie.
- Brak modułu (np. brak trutowisk) nie ukrywa pasieczyska towarowego; pokazuje 0 ulików i „—” dla metryk niemających danych.

### Metryki serii hodowlanych
Dla wybranego okresu (po `graftedAt`) i wszystkich serii, jeśli filtr to „cały czas”:
- `batchCount` — liczba serii w okresie.
- `totalGrafted` — suma `graftCount`.
- `totalAccepted` — suma `acceptedCount` dla serii, gdzie wartość jest znana.
- `totalEmerged` — suma `emergedCount` dla serii, gdzie wartość jest znana.
- `acceptanceRate` — `sum(acceptedCount dla znanych) / sum(graftCount serii z znanym acceptedCount)`; „—” gdy mianownik wynosi 0 lub brak danych o przyjętych.
- `emergenceRate` — `sum(emergedCount dla znanych) / sum(graftCount serii z znanym emergedCount)`; „—” gdy mianownik wynosi 0 lub brak danych o wygryzionych.
- `statusDistribution` — liczby serii w statusach `Planned`, `InStarter`, `InFinisher`, `InIncubator`, `Completed`.
- `averageDurationDays` — średnia liczba dni od `graftedAt` do `emergenceAt` dla zakończonych serii z obiema datami; „—” gdy brak takich serii.
- `onTimeCompletionRate` — procent zakończonych serii, których `emergenceAt` nie jest późniejsze niż planowana data `graftedAt + emergenceDay`; „—” gdy brak zakończonych serii z datami.
- `starterUtilization` i `finisherUtilization` — liczba unikalnych starterów/finiszerów użytych w seriach okresu, podzielona przez liczbę wszystkich starterów/finiszerów; dodatkowo średnia liczba serii na użyty zasób. „—” gdy brak zasobów.
- `topLines` — do 5 linii hodowlanych (`breederQueen.line`) posortowanych malejąco po sumie `emergedCount`, a następnie po liczbie serii; linie bez wygryzionych nadal mogą się pojawić, jeśli mają serie.
- Serie bez `acceptedCount`/`emergedCount` nie są traktowane jako 0; są pomijane w licznikach i obniżają kompletność danych, co interfejs sygnalizuje.
- „Skuteczność” w tabeli jest zawsze opisana etykietą (przyjęte vs wygryzione), aby uniknąć niejednoznaczności.

### Źródło danych, memoizacja i wydajność
- Źródłem są wyłącznie dane już obecne w modelu: `model.apiaries` (z `hives` i `uliki`), `model.notes` (notatki aktualnie wczytanego ula) oraz `model.queenRearingData` (breederQueens, starterColonies, finisherColonies, breedingFrames, rearingBatches).
- Zmiana **nie** dodaje nowych odczytów Firestore, subskrypcji `onSnapshot`, kolekcji ani zapisów. Nie pobiera notatek wszystkich uli.
- Konsekwencja: metryki oparte na notatkach są kompletne tylko dla uli, których notatki są w pamięci. Interfejs pokazuje „dane częściowe” i nie prezentuje 0 jako braku danych. Docelowo można dodać zbiorczy odczyt notatek w osobnej zmianie.
- Obliczenia są czystymi funkcjami w module `Performance` (np. `frontend/src/Performance.elm`), oddzielonymi od widoku, aby testować je bez DOM.
- Wynik jest memoizowany w modelu po „wersji danych”: skrócie/odcisku obejmującym liczbę i identyfikatory pasieczysk, uli, ulików, notatek oraz serii i ich statusów. Przeliczenie następuje tylko przy zmianie danych, filtra, zakładki lub języka (etykiety).
- Obliczenia muszą być liniowe względem liczby zasobów; brak sortowania całych kolekcji poza `topLines` (do 5 pozycji).

### Wizualizacja i UX
- Bez biblioteki wykresów. Rozkłady stanów i statusów są prezentowane jako poziome słupki CSS z etykietami i liczbami; porównania pasieczysk jako tabela.
- Tabela pasieczysk jest responsywna: na wąskich ekranach przechodzi w karty lub przewijanie poziome z zamrożoną pierwszą kolumną.
- Liczby mają polski format (spacja jako separator tysięcy, przecinek dziesiętny) lub angielski zgodnie z językiem aplikacji.
- Wszystkie teksty PL/EN, `dark:` dla teł, tekstów, słupków i obramowań; kontrast zgodny z resztą aplikacji.
- Stany puste:
  - brak pasieczysk — „Brak pasieczysk do analizy”;
  - brak serii — „Brak serii hodowlanych do analizy”;
  - brak danych w okresie — „Brak danych w wybranym okresie” z sugestią zmiany filtra;
  - pojedyncze pasieczysko/seria — metryki nadal widoczne, bez porównań i bez błędów.
- Legenda wyjaśnia skróty B/M/N/UNC/P oraz sposób liczenia skuteczności i „danych częściowych”.

### Eksport CSV
- Jeżeli zmiana `queen-rearing-csv-export` dostarcza wspólne narzędzie CSV, widok wydajności udostępnia „Eksport CSV” dla aktualnie wybranej zakładki i filtra.
- Eksport zawiera podsumowanie widoczne na ekranie (nagłówki kolumn, wiersze pasieczysk lub serii), w UTF-8 z BOM, z poprawnym escapowaniem przecinków, cudzysłowów i nowych linii.
- Jeżeli wspólne narzędzie nie jest dostępne, przycisk eksportu jest ukryty, a funkcja odroczona do czasu wdrożenia zależności. Nie duplikujemy implementacji CSV.

### Testy
- Testy jednostkowe `frontend/tests/PerformanceTest.elm` na fixture'ach:
  - rozkład stanów B/M/N/UNC/P i `attentionCount`;
  - `matingSuccessRate` z różnymi mianownikami, w tym 0;
  - notatki w okresie 30/90 dni, ostatni przegląd, średnia notatek na ul;
  - korpusy, obecność matki, zaległe przeglądy;
  - sumy i skuteczność serii, pomijanie nieznanych wartości;
  - rozkład statusów, średni czas trwania, terminowość;
  - wykorzystanie starterów/finiszerów i `topLines`;
  - granice okresów (dzień włącznie, zmiana roku, strefa czasowa);
  - puste i częściowe dane.
- Testy E2E `e2e/performance.spec.js`: wejście z menu, przejście między zakładkami, zmiana filtra, wejście z nagłówka pasieczyska i hodowli matek, stany puste, tryb ciemny, język.
- Testy nie wymagają nowych danych w Firestore; korzystają z istniejącego mechanizmu `__E2E__` i fixture'ów.
- Brak testów reguł Firestore, ponieważ zmiana nie dodaje kolekcji ani zapisów.

## Capabilities

### New Capabilities
- `apiary-and-series-performance`: cached performance metrics and summaries for apiaries and queen-rearing batches.

### Modified Capabilities
- None.

## Impact
- Affected specs: `apiary-and-series-performance` (nowa zdolność), `main-navigation` (pozycja „Wydajność” zawsze widoczna), `queen-rearing` (wejście z nagłówka), `apiary-views` (wejście z nagłówka pasieczyska).
- Affected code: `frontend/src/Types/Core.elm` (`PerformanceView`, `PerformanceTab`), `frontend/src/Main.elm` (nawigacja, filtr, memoizacja), nowy `frontend/src/Performance.elm` (czyste metryki), nowy `frontend/src/Views/Performance.elm`, `frontend/src/I18n.elm`, `frontend/src/Ui/Components.elm`, `frontend/tests/PerformanceTest.elm`, `e2e/performance.spec.js`.
- Brak nowych zależności npm i brak zmian w `firestore.rules`.
- Ryzyko: metryki notatek są częściowe przez brak globalnego wczytania notatek — mitygowane oznaczeniem „dane częściowe” i osobną przyszłą zmianą.
- Ryzyko: rozbieżność definicji „sezonu” — mitygowane jawną decyzją o roku kalendarzowym i etykietą z rokiem.

## Pytania i odpowiedzi

1. **Czy „bieżący sezon” ma być rokiem kalendarzowym, czy sezonem biologicznym (np. marzec–październik)?** Decyzja MVP: rok kalendarzowy — prosty, testowalny i zrozumiały. Jeśli pszczelarze oczekują sezonu biologicznego, można dodać drugą opcję bez zmiany reszty metryk.
2. **Czy mianownik skuteczności unasiennienia powinien wykluczać P (puste uliki)?** Zgodnie z decyzją: `UNC / wszystkie uliki`, łącznie z P. Ma to tę wadę, że puste uliki obniżają wskaźnik. Alternatywa: `UNC / (B+M+N+UNC)`. Do potwierdzenia z użytkownikami; zmiana jest lokalna w funkcji metryki.
3. **Czy „zaległy przegląd” ma być liczony tylko dla uli z wczytanymi notatkami, czy wymaga przyszłego globalnego odczytu notatek?** MVP: tylko wczytane, oznaczone „dane częściowe”. Docelowo osobna zmiana może dodać zbiorczy odczyt notatek lub pole `lastInspectionAt` w ulu.
4. **Czy widok ma być adresowalny URL-em (np. `#performance/series`)?** MVP: nie, stan w pamięci. To upraszcza implementację, ale uniemożliwia linkowanie do konkretnej zakładki. Do potwierdzenia, jeśli potrzebne są deep linki.
5. **Czy eksport CSV ma obejmować obie zakładki naraz, czy tylko aktualną?** Decyzja MVP: tylko aktualna zakładka i filtr. Eksport „wszystko” można dodać później.
6. **Czy metryki towarowe mają korzystać z `hive.queen` (opalitek/numer) czy z `korpusy[].hasQueen`?** Decyzja MVP: `korpusy[].hasQueen`, bo to bezpośredni znacznik obecności matki w korpusie. `hive.queen` opisuje oznaczenie matki, nie jej obecność.

7. **Timestampy notatek:** zachować timestamp liczbowy przy dekodowaniu zamiast parsować zlokalizowany tekst; bez dodatkowych odczytów.
8. **Zakres notatek:** w MVP liczyć tylko już wczytane notatki i oznaczać metryki jako częściowe; nie dodawać osobnego indeksu `notesByHive` ani nowych odczytów.
