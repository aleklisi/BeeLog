# Zadania: Linia matki pszczeliej w ulach towarowych

> Plan wdrożenia dla zmiany OpenSpec. Wszystkie pozycje zostały wykonane 2026-12-18; testy Elm/E2E i walidacja OpenSpec przechodzą.

- [x] 1. Przeprowadzić przegląd Grill me, zapisać decyzje w `proposal.md` i `notes_and_questions.md`, zdjąć `#TO_REVIEW` ze `spec.md`; `make test_openspec` (strict) przechodzi.
- [x] 2. Rozszerzyć `Types.Hive.Queen` o pole `breedLine : String` w `frontend/src/Types/Hive.elm` i uzupełnić wszystkie miejsca konstruujące/dekodujące `Queen` (wskazane przez kompilator Elm).
- [x] 3. Dodać opcjonalne pole `breedLine` do dekodera uła (`frontend/src/Types/Decoders.elm`) z wartością domyślną `""` dla brakujących dokumentów, bez migracji.
- [x] 4. Rozszerzyć `Types.Core.Msg` o przejścia wyboru linii w nowym ulu (`UpdateNewHiveBreedLine`, `UpdateNewHiveCustomBreedLine`) i obsłużyć je w `frontend/src/Update/Hive.elm`.
- [x] 5. Zaimplementować selektor linii matki w modalu tworzenia uła towarowego (`frontend/src/Views/Modals.elm`, `showNewHiveModal`): lista z `model.breedLines` + zawsze dostępna opcja „Własna linia” z polem tekstowym, etykiety i `data-testid` PL/EN.
- [x] 6. Zaktualizować `SubmitCreateHive` w `frontend/src/Update/Hive.elm` aby ładunek `jsCreateHive` zawierał `queen.breedLine` (zaktualizowano `frontend/src/Ports.elm` i `frontend/src/js/hives.mjs`).
- [x] 7. Dodać case `"queen.breedLine"` do `UpdateHiveField` w `frontend/src/Update/Hive.elm` z walidacją (pusta własna linia blokuje zapis).
- [x] 8. Wyświetlić linię matki w karcie uła towarowego (`frontend/src/Views/PasieczyskoTowarowe.elm`, `hiveCardView`) obok istniejącego opalitka, tylko gdy `breedLine /= ""`.
- [x] 9. Dodać etykiety i komunikaty walidacji PL/EN w `I18n` (`I18n.Modals`, `I18n.HiveDetail`, `I18n.CommercialHives`) oraz uzupełnić `translationValues`.
- [x] 10. Dodać testy Elm (`frontend/tests/HiveBreedLineTest.elm`) i E2E (`e2e/views/commercial/hive-breed-line.spec.js`): wybór z listy `breedLines`, wpis własnej linii, walidacja pustej własnej linii, wyświetlanie na karcie uła, dekodowanie brakującego pola.
- [x] 11. Zaktualizować `CHANGELOG.md`, `README.md` (funkcja użytkownika) oraz `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja, zależności, kolejność, ścieżka krytyczna, uwagi); plik kolejki jest lokalny i nie jest commitowany.
- [x] 12. Uruchomić `make elm_test` (575/575), `make test_openspec` (81/81) i `make e2e_test`; E2E `hive-breed-line.spec.js` 3/3. Pełny suite: 215/219 z 4 porażkami w istniejących testach `pollen.spec.js`/`varroa.spec.js` (bulk pollen trap / powder method), niezwiązanymi z tą zmianą; te same 4 testy powtarzają się na dev serverze. Grill me domknięty.