# Tasks: Moduł karmienia i zimowli (`feeding-and-wintering`)

## 1. Model i czysta logika Elm

- [x] 1.1 Utworzyć `frontend/src/Feeding/Record.elm` z typami `FeedingRecord`, `WinteringRecord`, parserami/formatterami `[BeeLog karmienie v1]` i `[BeeLog zimowla v1]` oraz funkcjami agregacji (`totalLiters`, `totalKg`, `lossPercent`).
- [x] 1.2 Dodać stan sesyjny formularzy i filtrów sezonu do odpowiednich plastrów modelu oraz wiadomości `Update`.
- [x] 1.3 Dodać tłumaczenia PL/EN w `frontend/src/I18n/CommercialHives.elm` (i pokrewnych).

## 2. Karta ula towarowego

- [x] 2.1 Dodać zakładkę „Karmienie i zimowla” w `Views/HiveDetail.elm` z formularzem karmienia, walidacją (`ilosc > 0`), sumą sezonu i historią wpisów.
- [x] 2.2 Dodać sekcję zimowli z wyborem statusu, siły (1–5), daty oblotu, opcjonalnej przyczyny straty i historią sezonów.
- [x] 2.3 Po zapisaniu `strata_zimowa` wyświetlić opcjonalną podpowiedź z akcją przełączenia `isActive = false`.

## 3. Podsumowanie pasieki i eksport

- [x] 3.1 Dodać podwidok „Karmienie i zimowla” (tylko do odczytu) w `Views/PasieczyskoTowarowe.elm` z leniwym ładowaniem notatek pasieki, filtrem sezonu/dat, podsumowaniem dawek (`l`/`kg`) oraz metrykami zimowli (`Przezimowało`, `Straty`, `% strat`).
- [x] 3.2 Dodać eksport CSV podsumowania karmienia i zimowli pasieki.

## 4. Testy i weryfikacja

- [x] 4.1 Dodać testy jednostkowe Elm (`FeedingRecordTest.elm`) pokrywające parsery, agregację jednostek, `% strat` i przypadki brzegowe.
- [x] 4.2 Dodać testy E2E Playwright (`e2e/views/commercial/feeding-wintering.spec.js`).
- [x] 4.3 Zweryfikować `make all_test` i zgodność z `ui-visual-consistency`.
