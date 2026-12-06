# Tasks

## 1. Model i podwidok

- [x] 1.1 Dodać wariant `QRSubViewExport` do `QueenRearingSubView` w `frontend/src/Types/Core.elm` i potwierdzić, że `make elm_test` kompiluje wszystkie `case` po typie.
- [x] 1.2 Wydzielić obecną sekcję eksportu z `frontend/src/Views/QueenRearing.elm` do lokalnego `exportSection` i renderować ją wyłącznie dla `QRSubViewExport`.
- [x] 1.3 Dodać czwarty przycisk „Eksport” / „Export” z `data-testid` `qr-view-export` po „Zestawieniach”, z tymi samymi klasami trybu jasnego/ciemnego i stanu aktywnego co istniejące podwidoki; potwierdzić wizualnie cztery stany aktywne w `make e2e_test`.

## 2. Telemetria

- [x] 2.1 Obsłużyć `QRSubViewExport` w `SetQueenRearingSubView` w `frontend/src/Main.elm` przez `trackFeatureUsedCmd "queen_rearing" "view_export"`.
- [x] 2.2 Rozszerzyć `e2e/firebase-usage-analytics.spec.js` o kliknięcie `qr-view-export` i asercję zdarzenia `{ section: 'queen_rearing', action: 'view_export' }`; potwierdzić `make e2e_test PLAYWRIGHT_ARGS="e2e/firebase-usage-analytics.spec.js"`.

## 3. Testy E2E hodowli matek

- [x] 3.1 Zaktualizować `e2e/queen-rearing.spec.js`, aby przed użyciem `qr-export-series` i `qr-export-resources` klikać `qr-view-export`; potwierdzić, że pobieranie i parsowanie obu CSV nadal przechodzi.
- [x] 3.2 Dodać asercje, że `qr-view-export` jest widoczny, a sekcja eksportu nie jest renderowana w „Liście serii”, „Kalendarzu prac”, „Zestawieniach” ani w szczegółach serii; potwierdzić `make e2e_test PLAYWRIGHT_ARGS="e2e/queen-rearing.spec.js"`.
- [x] 3.3 Potwierdzić, że test pustych danych nadal sprawdza nieaktywne przyciski i brak pobrania po wejściu w podwidok eksportu.

## 4. Weryfikacja i dokumentacja

- [x] 4.1 Uruchomić `make all_test` (testy Elm, E2E, walidacja OpenSpec w trybie strict) i doprowadzić do zielonego wyniku.
- [x] 4.2 Dopisać wpis do `CHANGELOG.md` w formacie `## [YYYY-MM-DD] <tytuł>` z jednozdaniowym opisem przeniesienia eksportu CSV do podwidoku.
- [x] 4.3 Sprawdzić `README.md`; zaktualizować tylko wtedy, gdy zmiana wpływa na opis funkcji lub nawigacji, a w podsumowaniu potwierdzić wynik przeglądu.

## Workflow follow-up

- [x] Po zakończeniu implementacji i przeglądu archiwizować zmianę zgodnie z wymaganiami projektu.
