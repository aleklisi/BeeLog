# Tasks: Refactor modelu Elm — plastry według widoków

## 0. Koordynacja i zamrożenie mapy (przed pierwszą fazą kodu)

- [ ] 0.1 Zaktualizować zmianę `refactor-main-module-split`, aby po jej fazach 0–3 zakaz zmian pól `Model` przestał obowiązywać (decyzja 1 i wymaganie „Behavior-preserving extraction” otrzymują wyjątek wskazujący tę zmianę); zweryfikować, że fazy 0–3 splitu są ukończone i `make elm_test` przechodzi na bieżącym `main`
- [ ] 0.2 Zamrozić mapę pól → plaster z `design.md` jako listę kontrolną (167 pól, każde dokładnie raz); zweryfikować skryptem porównującym listę pól `Model` w `Types/Core.elm` z mapą — brak brakujących i zdublowanych pól

## 1. Faza 1 — fundament: `shell`, `data`, `config`

- [ ] 1.1 Dodać typy `ShellModel`, `DataModel`, `ConfigModel` w `Types/Core.elm` i przełożyć `Model` na kompozycję trzech plastrów wraz z literałem w `init`; zweryfikować, że kompilacja wskazuje wszystkie odwołania do dawnych płaskich pól
- [ ] 1.2 Zaktualizować ścieżki dostępu w `Main`/`Update/*` (po splicie), `syncApiaryContents`, `refreshTodo`, `evaluateModelUliki` oraz literały `Model` w testach; zweryfikować `make elm_test` zielonym
- [ ] 1.3 Zweryfikować `make e2e_test` zielonym (w szczególności logowanie/wylogowanie czyszczące `data`, nawigację z historią w `shell` i synchronizację lista↔detal)

## 2. Faza 2 — listy: `apiaryList`, `hiveList`, `ulikList`

- [ ] 2.1 Przenieść pola `apiaryList`, `hiveList`, `ulikList` (wraz z formularzami i flagami modali) do plastrów; zaktualizować ścieżki w `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/Trutowisko.elm`, `Views/Modals.elm` (po splicie) i handlerach; zweryfikować `make elm_test`
- [ ] 2.2 Zweryfikować `make e2e_test` zielonym dla tworzenia/edycji/usuwania pasiek, uli i ulików oraz sekcji zapotrzebowania matek na liście ulików

## 3. Faza 3 — detale: `hiveDetail`, `ulikDetail`

- [ ] 3.1 Przenieść pola `hiveDetail` (notatki, tagi, dyktowanie, ramka pracy, drag korpusów) i `ulikDetail` (modal stanów ulika); zaktualizować ścieżki w `Views/HiveDetail.elm`, `Views/UlikDetail.elm` i handlerach; zweryfikować `make elm_test` (w tym `WorkFrameTest`, `NoteTagsTest`, `UlikDetailTest`)
- [ ] 3.2 Zweryfikować `make e2e_test` zielonym dla dodawania/edycji/tagowania notatek, panelu ramki pracy i modali ulika weselnego

## 4. Faza 4 — przekrojowe: `queenRearing`, `todo`, `performance`

- [ ] 4.1 Przenieść pola `queenRearing`, `todo`, `performance`; zaktualizować ścieżki w `Views/QueenRearing.elm`, `Views/QueenAvailability.elm`, `Views/QueenRearingResources.elm`, `Views/Todo.elm`, `Views/Performance.elm`, `Performance.elm`, `Todo/Rules.elm` i handlerach; zweryfikować `make elm_test` (w tym `TodoTest`, `PerformanceTest`, `QueenRearingTest`)
- [ ] 4.2 Zweryfikować `make e2e_test` zielonym dla podwidoków hodowli, listy To-Do z licznikami i zakładek Performance

## 5. Faza 5 — ustawienia i profil publiczny: `publicProfile`, `settings`

- [ ] 5.1 Przenieść pola `publicProfile` i `settings` (w tym formularz profilu, katalog/mapa, dane Trello do edycji, usuwanie konta); zaktualizować ścieżki w `Views/Settings.elm`, widokach publicznych, `Views/Modals.elm` (po splicie) i handlerach; zweryfikować `make elm_test` (w tym `PublicProfileTest`, `PrivacyConsentTest`)
- [ ] 5.2 Zweryfikować `make e2e_test` zielonym dla edycji profilu publicznego, ustawień (typy, linie, przełączniki sekcji) i usuwania konta

## 6. Faza 6 — strażnik, domknięcie i dokumentacja

- [ ] 6.1 Sprawdzić brak dawnych płaskich odwołań: grep `model\.(performanceTab|apiaries|hives|…)` — lista z 167 pól — po `frontend/src` i `frontend/tests` bez trafień w kodzie; zweryfikować komendą i zapisać wynik w PR
- [ ] 6.2 Sprawdzić dyscyplinę dostępu widoków: w plikach `Views/<Widok>.elm` brak odwołań do pól cudzego plastra poza wyjątkami z `design.md` (decyzja 3); zweryfikować grepem per moduł
- [ ] 6.3 Uruchomić `make all_test` (obejmuje `elm_test`, `e2e_test`, `test_openspec`) i doprowadzić do zielonego; dodać wpis do `CHANGELOG.md` oraz przejrzeć `README.md` (oczekiwane: bez zmian — refactor wewnętrzny; jeśli zmienią się, zaktualizować w tym samym PR)
- [ ] 6.4 Zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`: odznaczyć zmianę jako zaimplementowaną po merge'u i wskazać, że kształt `Model` nie jest już płaski (plik jest w `.gitignore`, aktualizacja lokalna)

## Workflow follow-up

- Archiwizować zmianę (`openspec archive refactor-model-by-views`) dopiero po merge'u do `main` wszystkich faz i po zielonym `make all_test` na `main`.
- Po archiwizacji usunąć wpis zmiany z kolejki „do zaimplementowania” w `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (jeśli nie zrobiono tego w zadaniu 6.4).
