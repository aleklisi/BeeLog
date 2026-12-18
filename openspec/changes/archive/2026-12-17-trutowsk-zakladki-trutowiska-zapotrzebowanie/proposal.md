# Proposal: Zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

## Why
Obecnie w widoku listy trutowisk (`Views/Trutowisko.elm`, wywoływany z `Views/ApiaryList.elm`) sekcja „Zapotrzebowanie” jest zwijaną sekcją (`collapsibleSection`) renderowaną poniżej kart ulików weselnych. Użytkownik musi najpierw rozwinąć sekcję, aby zobaczyć formularz obliczania zapotrzebowania na matki. Zamiana na zakładki (tabs) „Trutowiska” i „Zapotrzebowanie” sprawia, że oba widoki są równe i dostępne od razu, bez konieczności rozwijania sekcji.

## What Changes
- **Zamiana zwijanej sekcji „Zapotrzebowanie” na zakładki:** w widoku listy trutowisk pojawiają się dwie zakładki: „Trutowiska” (lista kart ulików weselnych z filtrami i paginacją) oraz „Zapotrzebowanie” (formularz obliczania zapotrzebowania z wynikami).
- **Zakładka „Trutowiska”:** zawiera dotychczasową listę kart ulików, nagłówek strony, przycisk „Dodaj pasieczysko”, filtry (wymagające akcji, stan ulic) oraz paginację „Pokaż więcej”.
- **Zakładka „Zapotrzebowanie”:** zawiera dotychczasowy formularz zapotrzebowania (liczba matek, tryb wyszukiwania, grupuj po trutowiskach, uwzględnij PUNC, przycisk Wyszukaj, wyniki) bez zwijania — zakładka jest zawsze widoczna po aktywacji.
- **Stan aktywnej zakładki:** przechowywany w modelu (`trutowskActiveTab`), po wejściu na widok domyślnie aktywna zakładka „Trutowiska”.
- **Nawigacja z wyników zapotrzebowania:** kliknięcie wyniku nawiguje do szczegółów ula weselnego (`UlikDetailView`) — bez zmian.

## Decisions
1. **Zakładki zastępują zwijaną sekcję:** sekcja `collapsibleSection` „Zapotrzebowanie” zostaje usunięta z `Views/Trutowisko.elm`; jej zawartość trafia do zakładki „Zapotrzebowanie” bez otoczki zwijania i bez chevrona.
2. **Domyślna zakładka „Trutowiska”:** po wejściu na widok listy pasieczysk aktywna jest zakładka z listą pasieczysk.
3. **Brak nowych endpointów/Firestore:** zmiana wyłącznie warstwę widoku (Elm UI) plus jedno pole lokalne w modelu; bez zmian modelu danych, portów ani reguł Firestore.
4. **Lokalizacja zakładek:** zakładki i formularz zapotrzebowania są w widoku listy pasieczysk (`Views/ApiaryList.elm`), a nie w `ulikListView` (lista ulików pojedynczego trutowiska). `ulikListView` pozostaje widokiem szczegółów pojedynczego trutowiska bez zakładek i bez formularza zgodnie z główną specyfikacją. Opis „What Changes”/„Impact” wskazujący `ulikListView` był błędny i został skorygowany w specyfikacjach oraz `notes_and_questions.md`.

## Capabilities
### Modified Capabilities
- `trutowsk-zapotrzebowanie`: widok listy trutowisk — zwijana sekcja „Zapotrzebowanie” zastąpiona zakładkami „Trutowiska” i „Zapotrzebowanie”.

## Impact
- Affected specs: `trutowsk-zapotrzebowanie` (główny spec wymaga aktualizacji).
- Affected code: `frontend/src/Views/Trutowisko.elm` (`zapotrzebowanieSection` bez `collapsibleSection` + nowy `trutowskoTabs`/`trutowskTabBar`), `frontend/src/Views/ApiaryList.elm` (renderowanie paska zakładek i zawartości zależnej od aktywnej zakładki), `frontend/src/Types/Core.elm` (pole modelu `trutowskActiveTab` i wiadomość `SetTrutowskActiveTab`), `frontend/src/Main.elm` (inicjalizacja pola na `"trutowiska"`), `frontend/src/Update/Ulik.elm` (obsługa przełączania zakładki; usunięcie `ToggleZapotrzebowanieSection`), `frontend/src/I18n/ApiaryList.elm` (istniejące etykiety `matingApiariesHeading`/`zapotrzebowanie`), `e2e/views/mating/mating-demand.spec.js` (testy zakładek), `frontend/tests/TrutowskoTabsTest.elm` (nowe testy Elm).
- Testy: `make elm_test`, `make e2e_test`, `make test_openspec`.
