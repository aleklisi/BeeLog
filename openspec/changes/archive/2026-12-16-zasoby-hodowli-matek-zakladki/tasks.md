# Zadania: Zakładki w widoku Zasobów hodowli matek

- [x] 1. Przeprowadzić przegląd Grill me (decyzje w `proposal.md`, `notes_and_questions.md`) i potwierdzić brak pytań blokujących.
- [x] 2. Dodać typ `QueenRearingResourcesTab`, pole `queenRearingResourcesTab` i wiadomość `SetQueenRearingResourcesTab` w `frontend/src/Types/Core.elm`; zainicjalizować domyślną zakładkę w `frontend/src/Main.elm`.
- [x] 3. Obsłużyć `SetQueenRearingResourcesTab` w `frontend/src/Update/QueenRearing.elm` (zmiana pola, `Cmd.none`, bez portów i zapisu).
- [x] 4. Przebudować `frontend/src/Views/QueenRearingResources.elm`: pasek zakładek `qr-resources-view-switcher`, cztery zakładki z licznikami i `data-testid`, warunkowe renderowanie tylko aktywnej treści, usunięcie `sectionCard`, chevronów i `ToggleSettingsSection` z tego widoku.
- [x] 5. Zachować bez zmian formularze, listy, akcje, puste stany, szczegóły zasobu i powrót „← Zasoby” do aktywnej zakładki; zweryfikować etykiety PL/EN.
- [x] 6. Zaktualizować testy E2E `e2e/views/queen-rearing/resources.spec.js` i `e2e/views/queen-rearing/export.spec.js` (kliknięcia zakładek zamiast `qr-resource-toggle-*`, asercje braku zwijanych nagłówków i widoczności tylko aktywnej zakładki).
- [x] 7. Dodać/rozszerzyć testy Elm w `frontend/tests/` dla domyślnej zakładki, przełączania, liczników i warunkowego renderowania.
- [x] 8. Zsynchronizować główną specyfikację `openspec/specs/queen-rearing-resources/spec.md` (zakładki zamiast zwijanych sekcji) po implementacji — przez `openspec sync` lub ręcznie.
- [x] 9. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec` (docelowo `make test_all`); zaktualizować `CHANGELOG.md` i `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; sprawdzić `README.md`.
