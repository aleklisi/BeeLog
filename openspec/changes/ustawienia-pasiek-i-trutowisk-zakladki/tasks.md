# Zadania: Zakładki „Ustawienia” i placeholder „Zbor” w pasiekach towarowych oraz „Ustawienia” w trutowiskach

> To jest plan wdrożenia dla zmiany OpenSpec. Na tym etapie utworzono wyłącznie artefakty proponujące (propozycja, design, spec, tasks, notatki); kod aplikacji nie został zmieniony. Pozycje implementacyjne pozostają niezaznaczone.

- [x] 1. Domknąć przegląd Grill me, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi (79 passed, 0 failed).
- [ ] 2. Dodać warianty zakładek `CHSubViewSettings` i `CHSubViewZbor` oraz osobny stan paska dla trutowisk (`MatingSubViewUliki`/`MatingSubViewSettings`) w `Types/Core.elm` i `Model`.
- [ ] 3. Dodać przekazania i handlery przełączania zakładek bez zapisów; zapewnić reset do „Ule” przy `HiveListView`/`UlikListView` w `Navigation.elm`.
- [ ] 4. Zaimplementować zakładkę „Ustawienia” w widoku pasieki towarowej z całą zawartością modala edycji (nazwa, metoda warrozy, przełącznik poławiania + interwały, NFC, Anuluj/Zapisz) i wspólną ścieżką walidacji/zapisu z istniejącym `SubmitUpdateApiary`.
- [ ] 5. Zaimplementować zakładkę-placeholder „Zbor” w widoku pasieki towarowej (komunikat PL/EN, bez formularza i zapisu).
- [ ] 6. Zaimplementować zakładkę „Ustawienia” w widoku trutowiska: nazwa/NFC + lista ulików z akcją zmiany nazwy używającą istniejącego dialogu/handra; ukryć sekcje warrozy/poławiania.
- [ ] 7. Usunąć przycisk ✏️ edycji pasieczyska z `ApiaryList.elm` oraz przycisk ✏️ zmiany nazwy ulika z `Trutowisko.elm`; zachować pozostałe akcje.
- [ ] 8. Dodać etykiety PL/EN dla nowych zakładek, placeholdera i komunikatów (zgodnie z konwencją `I18n`), w tym „Settings”, „Harvest”/„Zbor”.
- [ ] 9. Dodać testy Elm i E2E: kolejność/warunkowa widoczność zakładek, reset, zapis/anulowanie, interwały, placeholder bez zapisu, brak „Zbor” w trutowisku, zmiana nazwy ulika, brak ołówków.
- [ ] 10. Zweryfikować, że przełączanie zakładek i placeholder nie generują zapisów do Firestore ani `localStorage`.
- [ ] 11. Zaktualizować `CHANGELOG.md`, `README.md` (sekcję planowane, jeśli wymagane) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja, zależności, rekomendowana kolejność, ścieżka krytyczna, uwagi); plik kolejki jest lokalny i nie jest commitowany.
- [ ] 12. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` (oraz `make all_test` po implementacji) i domknąć przegląd Grill me.