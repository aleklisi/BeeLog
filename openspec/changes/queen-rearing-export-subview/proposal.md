# Proposal: Podwidok „Eksport” w hodowli matek

## Why

Sekcja eksportu CSV jest teraz wyświetlana nad całym widokiem hodowli matek, także nad listą serii, kalendarzem, zestawieniami i szczegółami serii. Zajmuje miejsce w każdym z tych kontekstów, mimo że eksport jest osobną czynnością wykonywaną okazjonalnie. Przeniesienie go do czwartego podwidoku porządkuje nawigację i upodabnia eksport do pozostałych sekcji modułu.

## What Changes

- Do przełącznika podwidoków hodowli matek dodany zostaje czwarty przycisk „Eksport”, umieszczony po „Zestawieniach”.
- Sekcja „Eksport” z akcjami „Serie matek CSV” i „Zasoby hodowlane CSV” oraz jej opisem zostaje przeniesiona do nowego podwidoku i renderowana tylko w nim.
- Sekcja eksportu przestaje być wyświetlana nad przełącznikiem podwidoków oraz w widoku szczegółów serii.
- Zachowanie eksportu pozostaje bez zmian: te same pliki CSV, nazwy plików, wyłączanie akcji przy braku danych, dostępność klawiaturowa i tryb ciemny.
- Wejście w podwidok „Eksport” wysyła zdarzenie analityczne `feature_used` z `section: "queen_rearing"` i `action: "view_export"`, spójnie z „Kalendarzem prac” i „Zestawieniami”.

## Capabilities

### New Capabilities

Brak.

### Modified Capabilities

- `queen-rearing-csv-export`: sekcja eksportu CSV jest dostępna wyłącznie w nowym podwidoku „Eksport” wybieranym z przełącznika podwidoków hodowli matek.
- `firebase-usage-analytics`: śledzenie wejścia w podwidok „Eksport” jako akcji `view_export` w sekcji `queen_rearing`.

## Decisions

1. **Czwarty podwidok zamiast sekcji nad treścią:** eksport jest wybierany przyciskiem „Eksport” w istniejącym przełączniku podwidoków, po „Zestawieniach”; nie powstaje osobny widok ani nowa pozycja w nawigacji głównej.
2. **Eksport tylko w swoim podwidoku:** sekcja eksportu nie jest już wyświetlana nad przełącznikiem ani w szczegółach serii. Domyślnym podwidokiem po wejściu w hodowlę matek pozostaje „Lista serii”.
3. **Bez zmian w działaniu eksportu:** generator CSV, nazwy plików, tłumaczenia, stany braku danych i pobieranie po stronie klienta pozostają takie same; zmienia się wyłącznie miejsce prezentacji akcji.
4. **Telemetria spójna z podwidokami:** wybór „Eksport” emituje `feature_used` z `action: "view_export"`; kliknięcia samych przycisków CSV nie dostają osobnych zdarzeń.
5. **Pozostałe akcje bez zmian:** przyciski „Zasoby” i „Wydajność” w nagłówku modułu oraz eksport serii do Trello w szczegółach serii pozostają bez zmian.

## Impact

- Kod: `frontend/src/Types/Core.elm` (nowy wariant podwidoku), `frontend/src/Main.elm` (telemetria `view_export`), `frontend/src/Views/QueenRearing.elm` (przycisk i renderowanie podwidoku).
- Testy: `e2e/queen-rearing.spec.js` (nawigacja do eksportu, brak sekcji w innych podwidokach, dostępność akcji) oraz `e2e/firebase-usage-analytics.spec.js` (zdarzenie `view_export`).
- Brak zmian w modelu danych, Firestore, regułach bezpieczeństwa, Cloud Functions i zależnościach.
