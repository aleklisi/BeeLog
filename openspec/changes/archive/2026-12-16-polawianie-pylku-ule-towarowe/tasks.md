# Zadania: Poławianie pyłku w ulu towarowym

- [x] 1. Domknąć przegląd Grill me i zdjąć `#TO_REVIEW` ze `spec.md`.
- [x] 2. Rozszerzyć `Notes/Tags.elm`, `styles.css`, `I18n/*` oraz zaktualizować testy jednostkowe o nowy tag `pylek` („Pyłek” / „Pollen”, fioletowy, `maxNoteTags = 7`).
- [x] 3. Dodać pola konfiguracji interwałów poławiacza dennicowego (domyślnie `2`) i powałkowego (domyślnie `7`) do `Apiary`, dekoderów, `Ports.elm`, `apiaries.mjs` oraz modala edycji pasieki (`Views/Modals.elm`), a także `pollenTrapSince` na `Hive`.
- [x] 4. Dodać szybką akcję „Pobrano pyłek” (widoczna przy `pollenTrap /= "brak"`, zapis z dzisiejszą datą i `100 g`, marker `[BeeLog pylek v1]`, `pollenCollection = true`, tag `pylek`) w `Types/Core.elm`, `Update/HiveActions.elm`, `I18n/HiveActions.elm` i `Views/HiveDetail.elm`.
- [x] 5. Zastąpić placeholder w zakładce „Poławianie pyłku” formularzem pobrania pyłku (data, szacowana ilość w gramach `>= 0`) i odfiltrowaną listą notatek pyłkowych (stany ładowania, błędu, pusty).
- [x] 6. Zaimplementować logikę alertu `(!)` o konieczności opróżnienia poławiacza oraz jego wyświetlanie na karcie ula w `PasieczyskoTowarowe.elm` i w `Todo/HiveRules.elm` (`TodoView`).
- [x] 7. Dodać podwidok „Poławianie pyłku” w `Views/PasieczyskoTowarowe.elm` obok „Monitorowanie warrozy” z wykresem (`Pollen/Chart.elm`: gramy pyłku w datach, zakres Od/Do, „Cały sezon” `03-01`..`09-30`, selektor `<select>` wszystkie ule / per ul).
- [x] 8. Dodać testy Elm (`make elm_test`) i E2E (`make e2e_test`), zaktualizować `CHANGELOG.md`, `README.md` oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`, uruchomić `make test_all`.
