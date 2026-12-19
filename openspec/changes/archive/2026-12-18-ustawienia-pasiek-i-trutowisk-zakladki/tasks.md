# Zadania: Zakładki „Ustawienia” i placeholder „Zbor” w pasiekach towarowych oraz „Ustawienia” w trutowiskach

> To jest plan wdrożenia dla zmiany OpenSpec. Zmiana została zaimplementowana 2026-12-18; wszystkie kroki poniżej są ukończone i zweryfikowane testami Elm, E2E oraz `make test_openspec`.

- [x] 1. Domknąć przegląd Grill me, zapisać decyzje i zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi (79 passed, 0 failed).
- [x] 2. Dodać warianty zakładek `CHSubViewSettings` i `CHSubViewZbor` oraz osobny stan paska dla trutowisk (`MatingSubViewUliki`/`MatingSubViewSettings`) w `Types/Core.elm` i `Model`.
- [x] 3. Dodać przekazania i handlery przełączania zakładek bez zapisów; zapewnić reset do „Ule” przy `HiveListView`/`UlikListView` w `Navigation.elm`.
- [x] 4. Zaimplementować zakładkę „Ustawienia” w widoku pasieki towarowej z całą zawartością modala edycji (nazwa, metoda warrozy, przełącznik poławiania + interwały, NFC, Anuluj/Zapisz) i wspólną ścieżką walidacji/zapisu z istniejącym `SubmitUpdateApiary`.
- [x] 5. Zaimplementować zakładkę-placeholder „Zbor” w widoku pasieki towarowej (komunikat PL/EN, bez formularza i zapisu).
- [x] 6. Zaimplementować zakładkę „Ustawienia” w widoku trutowiska: nazwa/NFC + lista ulików z akcją zmiany nazwy używającą istniejącego dialogu/handra; ukryć sekcje warrozy/poławiania.
- [x] 7. Usunąć przycisk ✏️ edycji pasieczyska z `ApiaryList.elm` oraz przycisk ✏️ zmiany nazwy ulika z `Trutowisko.elm`; zachować pozostałe akcje.
- [x] 8. Dodać etykiety PL/EN dla nowych zakładek, placeholdera i komunikatów (zgodnie z konwencją `I18n`), w tym „Settings”, „Harvest”/„Zbor”.
- [x] 9. Dodać testy Elm i E2E: kolejność/warunkowa widoczność zakładek, reset, zapis/anulowanie, interwały, placeholder bez zapisu, brak „Zbor” w trutowisku, zmiana nazwy ulika, brak ołówków.
- [x] 10. Zweryfikować, że przełączanie zakładek i placeholder nie generują zapisów do Firestore ani `localStorage`.
- [x] 11. Zaktualizować `CHANGELOG.md`, `README.md` (sekcję planowane, jeśli wymagane) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja, zależności, rekomendowana kolejność, ścieżka krytyczna, uwagi); plik kolejki jest lokalny i nie jest commitowany.
- [x] 12. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` (oraz `make all_test` po implementacji) i domknąć przegląd Grill me.