# Zadania: Zwalczanie warrozy w ulu towarowym

- [x] 1. Domknąć przegląd Grill me, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`.
- [x] 2. Dodać zakładkę `VarroaTreatmentTab` („Zwalczanie Warrozy” / „Varroa Treatment”) w `Types/Core.elm`, `Hive/DetailTabs.elm`, `Views/HiveDetail.elm` i `I18n/HiveDetail.elm` (zgodnie z ustaloną widocznością i kolejnością).
- [x] 3. Dodać moduł formularza i formatowania/parsowania notatek zabiegów (np. `Varroa/TreatmentForm.elm`) obsługujący 4 rodzaje zabiegów (`Odymianie Apiwarolem`, `Sublimacja kwasu szczawiowego`, `Odparowywanie kwasu mrówkowego`, `Zastosowanie pasków`), dynamiczne pola oraz walidację.
- [x] 4. Podpiąć zapis formularza „Zabieg” jako notatki w `hives/{hiveId}/notes` z tagiem `leczenie` (oraz ustalonym markerem / polem pomocniczym) i odświeżaniem listy notatek.
- [x] 5. Dodać widok formularza „Zabieg” (z obsługą trybu jasnego/ciemnego i mobile) oraz odfiltrowaną listę notatek leczenia w zakładce „Zwalczanie Warrozy” wraz z przyciskiem jednego kliknięcia „Odnotuj wyjęcie pasków” (`stripsRemoved`, `stripsRemovedDate`).
- [x] 6. Dodać regułę krytycznego alertu `(!)` w `Todo/HiveRules.elm` dla zabiegów „Zastosowanie pasków” po terminie (`currentDate > dataDo` i `not stripsRemoved`).
- [x] 7. Dodać testy jednostkowe Elm (`make elm_test`) i testy E2E Playwright (`make e2e_test`).
- [x] 8. Zaktualizować `CHANGELOG.md`, `README.md` (jeśli wymagane) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (w tym odblokowanie `skutecznosc-leczenia-warrozy` po wdrożeniu), a następnie uruchomić `make test_all`.
