# Zadania: Zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

- [x] 1. Przeprowadzić przegląd Grill me (decyzje w `proposal.md`, `notes_and_questions.md`), usunąć `#TO_REVIEW` ze `spec.md`.
- [x] 2. Dodać pole `trutowskActiveTab : String` do modelu w `Types/Core.elm` i zainicjalizować je na `"trutowiska"` w `Main.elm`.
- [x] 3. Dodać wiadomość `SetTrutowskActiveTab String` w `Update/Ulik.elm` oraz obsługę w `update`; usunąć nieużywane `ToggleZapotrzebowanieSection` / `zapotrzebowanieExpanded`.
- [x] 4. Przebudować `Views/Trutowisko.elm`: pasek zakładek „Trutowiska” / „Zapotrzebowanie”, warunkowe renderowanie listy pasieczysk (zakładka trutowiska) i `zapotrzebowanieSection` (zakładka zapotrzebowanie bez otoczki `collapsibleSection`), testid-y zakładek.
- [x] 5. Zaktualizować `Views/ApiaryList.elm`: renderowanie paska zakładek plus zawartości zależnej od aktywnej zakładki (lista pasieczysk lub formularz zapotrzebowania).
- [x] 6. Wykorzystać istniejące etykiety PL/EN z `I18n/ApiaryList.elm` (`matingApiariesHeading`, `zapotrzebowanie`) — bez nowych kluczy.
- [x] 7. Usunięto nieużywane `ToggleZapotrzebowanieSection` / `zapotrzebowanieExpanded`.
- [x] 8. Dodać testy Elm (`frontend/tests/TrutowskoTabsTest.elm`) i zaktualizować E2E (`e2e/views/mating/mating-demand.spec.js`) o przełączanie zakładek, widoczność kart/formularza i trwałość wyników.
- [x] 9. Zaktualizować główny spec `openspec/specs/trutowsk-zapotrzebowanie/spec.md` i deltę w `openspec/changes/.../specs/` (zakładki zamiast zwijanej sekcji; karty pasieczysk, nie ulików — korekta lokalizacji).
- [x] 10. Uruchomić `make elm_test`, `make e2e_test`, `make test_openspec`; zaktualizować `CHANGELOG.md` oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; sprawdzić `README.md`.
