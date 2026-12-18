# Proposal: Widok zadań do zrobienia — podział na kategorie czasowe (dziś / jutro / zaległe)

## Why

Widok zadań do zrobienia (`Todo`) w BeeLog wyświetla zadania jako jedną listę grupowaną tylko przez nasilenie (krytyczne/ostrzeżenia/informacje). Użytkownik nie widzi od razu,哪rych zadań musi dotrzymać **dziś**, które są planowane na **jutro**, a które są już **zaległe**. Brak podziału czasowego zmusza do samodzielnego skanowania dat każdego zadania i zwiększa ryzyko przeoczenia pilnych terminów przy ulach towarowych, ulikach weselnych i seriach hodowlanych.

## What Changes

- Widok zadań dzieli wszystkie niezrobione zadania na trzy kategorie czasowe na podstawie daty terminu:
  1. **Dziś** — termin na bieżący dzień w lokalnej strefie czasowej użytkownika.
  2. **Jutro** — termin na kolejny dzień kalendarzowy.
  3. **Zaległe** — termin miniony (wcześniejszy niż dziś), zadanie niezrobione.
- Zadania bez ustawionego terminu trafiają do osobnej sekcji „Bez terminu” i nie są traktowane jako zaległe.
- Każda kategoria ma nagłówek z nazwą i licznikiem zadań w tej kategorii.
- Zadania zaległe są wizualnie odróżnione (czerwony wykrzyknik / czerwień w etykiecie), aby rzucać się w oczy.
- Kliknięcie w kartę zadania w dowolnej kategorii nawiguje do obiektu docelowego (ul, ulik, partia lub pasieka).
- Kolejność wewnątrz kategorii: najpierw bliższe terminy, potem starsze.
- Zakres ograniczone do warstwy widoku (Elm) i istniejących danych zadań — bez nowych kolekcji w Firestore, bez zmian w `firestore.rules`, bez Storage/Functions i analityki.
- Spójność z trybem jasnym i ciemnym (`dark:`) oraz testami (`make test_openspec`, `make elm_test`, `make e2e_test`).

## Decisions

1. **Źródło daty bieżącej:** lokalna strefa czasowa użytkownika w przeglądarce (data systemowa urządzenia), a nie UTC serwera — zodat „dziś” jest spójne z kalendarzem pszczelarza.
2. **Granica „jutro”:** kolejny dzień kalendarzowy w lokalnej strefie czasowej (np. gdy dziś 17.12, to jutro to 18.12).
3. **Zaległe:** każda data terminu wcześniejsza niż dziś dla zadania niezrobionego; wykonane zadania z minionym terminem nie pojawiają się w żadnej kategorii.
4. **Brak terminu:** osobna sekcja „Bez terminu” poniżej kategorii czasowych, nie liczona do żadnej z trzech kategorii i nie zwiększająca licznika zaległości.
5. **Wykonane zadania:** znikają z widoku zadań do zrobienia (dotychczasowe zachowanie), niezależnie od kategorii czasowej.
6. **Brak zmian w modelu danych:** data terminu jest już przechowywana przy zadaniach; zmiana dotyczy wyłącznie prezentacji i grupowania w widoku `Todo`.

## Capabilities

### New Capabilities
- `todo-view-czasowe-kategorie`: grouping zadań do zrobienia w kategorie Dziś / Jutro / Zaległe z licznikami i wizualnym wyróżnieniem zaległości.

### Modified Capabilities
- `ui-ux-todo-view`: widok zadań dostaje dodatkowe grupowanie czasowe obok istniejących grup nasilenia.

## Impact

- Affected specs: `todo-view-czasowe-kategorie`, powiązane z `ui-ux-todo-view` i `todo-view-issues-navigation`.
- Affected code: `frontend/src/Views/Todo*.elm` (lub odpowiedni moduł widoku zadań), logika grupowania dat, liczniki kategorii, styli dla zaległości (`dark:`), tłumaczenia (`I18n`), testy `make test_openspec`, `make elm_test`, `make e2e_test`.
- Wymagana migracja operacyjna: brak — zmiana prezentacyjna, wykorzystuje istniejące daty terminów zadań.

## Pytania i odpowiedzi

Brak otwartych pytań blockingowych. Decyzje potrzebne do wdrożenia są zapisane w sekcji „Decisions”.
