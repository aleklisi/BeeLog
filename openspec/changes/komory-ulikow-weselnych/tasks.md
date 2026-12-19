# Zadania: Komory ulików weselnych (1-4 komory A-D jako zakładki)

> To jest plan wdrożenia dla zmiany OpenSpec. Na tym etapie utworzono wyłącznie artefakty proponujące (propozycja, design, spec, tasks, notatki); kod aplikacji nie został zmieniony. Pozycje implementacyjne pozostają niezaznaczone.

- [ ] 1. Domknąć przegląd Grill me, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi.
- [ ] 2. Dodać strukturę komór do `Types.Ulik.elm` (komory A-D z niezależnymi stanami i matkami) oraz domyślną jedną komorę „Komora A".
- [ ] 3. Dodać ustawienie liczby komór uлика weselnego (1-4, domyślnie 1) do `Types.Core.elm` (`UserSettings` lub model) i widoku Ustawienia → Trutowiska (`Views.Settings.elm`).
- [ ] 4. Dodać pasek zakładek komór w `Views.UlikDetail.elm` (ukryty przy jednej komorze, zakładki A-D przy wielu) z przełączaniem stanem sesyjnym.
- [ ] 5. Zaimplementować niezależne stany komór (matka, stan, termin wygryzienia, unasiennienia, historia) jak osobne uliki weselne w jednym widoku.
- [ ] 6. Zaktualizować modal tworzenia ulika weselnego w `Views.Modals.elm` o wybór liczby komór (1-4).
- [ ] 7. Dodać etykiety PL/EN dla zakładek komór, ustawienia liczby komór i komunikatów w `I18n.*`.
- [ ] 8. Dodać testy Elm i E2E: jedna komora bez zakładek, wiele komór z zakładkami A-D, niezależne stany, ustawienie liczby komór w Ustawieniach → Trutowiska.
- [ ] 9. Zweryfikować brak nowych kolekcji/indeksów/reguł Firestore oraz zapis przez istniejące ścieżki.
- [ ] 10. Zaktualizować `CHANGELOG.md`, `README.md` (jeśli wymagane) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja, zależności, rekomendowana kolejność, ścieżka krytyczna); plik kolejki jest lokalny i nie jest commitowany.
- [ ] 11. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` (oraz `make all_test` po implementacji) i domknąć przegląd Grill me.
