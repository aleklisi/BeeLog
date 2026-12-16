# Tasks

> **Status: ZABLOKOWANA** — zadania implementacyjne poniżej są zablokowane do czasu zdefiniowania i zaimplementowania osobnej specyfikacji odnotowywania zabiegów leczenia warrozy.

- [ ] [BLOCKED] Zdefiniować i zaimplementować w osobnej zmianie OpenSpec odnotowywanie zabiegów leczenia warrozy (zabiegi jednodniowe oraz okresowe od–do).
- [ ] [BLOCKED] Usunąć formularz 2 pomiarów (przed i po zabiegu) z `Views/VarroaPanel.elm`, `Update/Varroa.elm`, `Types/Core.elm` i nieużywane etykiety z `I18n/HiveDetail.elm`, zachowując odczyt historycznych notatek `[BeeLog warroza v1]` z linią `[LECZENIE]` jako zwykłych pomiarów.
- [ ] [BLOCKED] Dodać w `Varroa/Treatment.elm` dobór najbliższego pomiaru przed i po zabiegu (dla zabiegu jednodniowego oraz okresowego) z wymogiem tej samej metody (`osyp` albo `na100pszczol`) i wyliczanie skuteczności leczenia.
- [ ] [BLOCKED] Wyświetlić listę zabiegów z wyliczoną skutecznością w zakładce „Monitorowanie warrozy” w karcie ula (`Views/VarroaPanel.elm`).
- [ ] [BLOCKED] Zaznaczyć zabiegi jednodniowe i wielodniowe na wykresie monitorowania warrozy w `Varroa/Chart.elm` (wraz z legendą i obsługą trybu jasnego/ciemnego oraz PL/EN).
- [ ] [BLOCKED] Zaktualizować testy jednostkowe Elm (`frontend/tests/VarroaTest.elm`) oraz E2E (`e2e/views/commercial/varroa.spec.js`) i uruchomić `make elm_test`, `make e2e_test`, `make test_openspec`.
