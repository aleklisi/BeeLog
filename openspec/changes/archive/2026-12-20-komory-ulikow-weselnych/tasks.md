# Zadania: Komory ulików weselnych (1-4 komory A-D jako zakładki)

> Plan wdrożenia dla zmiany OpenSpec. Wszystkie pozycje zaimplementowane i zweryfikowane (kod w repo, testy przechodzą).

- [x] 1. Domknięto przegląd Grill me, decyzje zapisane w `notes_and_questions.md`, `#TO_REVIEW` zdjęte ze `spec.md`; `make test_openspec` (strict) przechodzi.
- [x] 2. Dodano strukturę komór do `Types.Ulik.elm` (komory A-D z niezależnymi stanami i matkami) oraz domyślną jedną komorę „Komora A" (`defaultChambers`).
- [x] 3. Dodano ustawienie liczby komór uлика weselnego (1-4, domyślnie 1) do `Types.Core.elm` (`UserSettings` + model) i widoku Ustawienia → Trutowiska (`Views.Settings.elm`).
- [x] 4. Dodano pasek zakładek komór w `Views.UlikDetail.elm` (ukryty przy jednej komorze, zakładki A-D przy molti) z przełączaniem stanem sesyjnym (`activeUlikChamber`).
- [x] 5. Zaimplementowano niezależne stany komór (matka, stan, termin wygryzienia, unasiennienia, historia) jak osobne uliki weselne w jednym widoku.
- [x] 6. Zaktualizowano modal tworzenia ulika weselnego w `Views.Modals.elm` o wybór liczby komór (1-4) (`newUlikChambers`).
- [x] 7. Dodano etykiety PL/EN dla zakładek komór, ustawienia liczby komór i komunikatów w `I18n.UlikDetail` i `I18n.Settings`.
- [x] 8. Dodano testy Elm i E2E: jedna komora bez zakładek, wiele komór z zakładkami A-D, niezależne stany, ustawienie liczby komór w Ustawieniach → Trutowiska.
- [x] 9. Zweryfikowano brak nowych kolekcji/indeksów/reguł Firestore oraz zapis przez istniejące ścieżki (`jsCreateUlik` z polami `chambers`, `encodeUlikFields` z `Encode.list encodeChamber`).
- [x] 10. Zaktualizowano `CHANGELOG.md` oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (pozycja zaimplementowana, zależności, kolejność, ścieżka krytyczna); plik kolejki jest lokalny i nie jest commitowany.
- [x] 11. Uruchomiono `make elm_test`, `make e2e_test`, `make test_openspec` oraz `make all_test` po implementacji; przegląd Grill me domknięty.
- [x] 12. Refaktoryzowano liczbę komór na per-typ (`UlikType { name, chambers }` w `UserSettings.ulikTypes`) i per-ul (`chambersCount` w `UlikWeselny`), usuwając globalne `defaultUlikChambers`; dodano testy Elm (7 nowych) i zaktualizowano `CHANGELOG.md`.
