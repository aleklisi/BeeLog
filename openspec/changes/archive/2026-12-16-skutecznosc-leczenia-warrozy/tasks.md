# Tasks

- [x] 1. Domknąć przegląd Grill me po zaimplementowaniu `zwalczanie-warrozy-ule-towarowe`, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`.
- [x] 2. Zdefiniować i zaimplementować odnotowywanie zabiegów leczenia warrozy (zabiegi jednodniowe oraz okresowe od–do) w osobnej zmianie OpenSpec (`zwalczanie-warrozy-ule-towarowe`, zarchiwizowane 2026-12-16).
- [x] 3. Usunąć formularz 2 pomiarów (przed i po zabiegu) z `Views/VarroaPanel.elm`, `Update/Varroa.elm`, `Types/Core.elm` i nieużywane etykiety z `I18n/HiveDetail.elm`, zachowując odczyt historycznych notatek `[BeeLog warroza v1]` z linią `[LECZENIE]` jako zwykłych pomiarów.
- [x] 4. Dodać w `Varroa/Treatment.elm` dobór najbliższego pomiaru przed i po zabiegu (dla zabiegu jednodniowego oraz okresowego) z wymogiem tej samej metody (`osyp` albo `na100pszczol`) i wyliczanie skuteczności leczenia.
- [x] 5. Wyświetlić listę zabiegów z wyliczoną skutecznością w zakładce „Monitorowanie warrozy” w karcie ula (`Views/VarroaPanel.elm`).
- [x] 6. Zaznaczyć zabiegi jednodniowe i wielodniowe na wykresie monitorowania warrozy w `Varroa/Chart.elm` (wraz z legendą i obsługą trybu jasnego/ciemnego oraz PL/EN).
- [x] 7. Zaktualizować testy jednostkowe Elm (`frontend/tests/VarroaTest.elm`) oraz E2E (`e2e/views/commercial/varroa.spec.js`) i uruchomić `make elm_test`, `make e2e_test`, `make test_openspec`.
- [x] 8. Zaktualizować `CHANGELOG.md`, `README.md` oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.
