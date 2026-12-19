# Zadania: Kolory opalitków z emotkami, kolor czarny i "❗Brak matki"

> Plan wdrożenia zmiany OpenSpec. Pozycje implementacyjne są do wykonania po przeglądzie Grill me i zatwierdzeniu specyfikacji.

- [x] 1. Przeprowadzić przegląd Grill me (zapis w `notes_and_questions.md`), potwierdzić decyzje w `proposal.md`, zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi.
- [x] 2. Dodać mapy kolorów z emotkami i etykietę "❗Brak matki" / "❗ No queen" do `I18n.Common` (gałęzie PL i EN) w `frontend/src/I18n/Common.elm`.
- [x] 3. Zaktualizować `I18n.HiveDetail` (EN): "Nie / Czarny opalitek" → "❗ No queen" w `frontend/src/I18n/HiveDetail.elm`.
- [x] 4. Dodać opcję "Czarny" do selektorów koloru opalitka w `frontend/src/Views/HiveDetail.elm`, `frontend/src/Views/UlikDetail.elm` i `frontend/src/Views/Modals.elm`.
- [x] 5. Rozszerzyć `markingColorLabel` o "black"/"czarny" i lowercase PL oraz dodać "black" do opcji selektora w `frontend/src/Views/QueenRearingResources.elm`.
- [x] 6. Dodać emotkę przy kolorze w `opalitText` w `frontend/src/Hive/Snapshot.elm`.
- [x] 7. Zaktualizować `frontend/tests/LanguageTest.elm`: mapy common (PL/EN) i hiveDetail (EN).
- [x] 8. Zaktualizować asercje E2E: `e2e/cross-cutting/cross-view-data-sync.spec.js` ("Opalitek 🟡 Żółty #17") i `e2e/views/mating/ulik-detail.spec.js` ("Opalitek: 🟡 Żółty #123").
- [x] 9. Uruchomić `make elm_test` i `make test_openspec` (strict); naprawić ewentualne błędy.
- [x] 10. Uruchomić `make e2e_test` jeśli Playwright jest dostępne w środowisku.
- [x] 11. Zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja w kolejce, lokalnie, plik nie jest commitowany), `CHANGELOG.md` oraz przejrzeć `README.md`.
