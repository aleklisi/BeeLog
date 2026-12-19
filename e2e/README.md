# Testy E2E (Playwright) — organizacja per widok

Testy są pogrupowane w pliki odpowiadające widokom aplikacji (`ViewState` i podwidokom hodowli matek). Każdy plik da się uruchomić niezależnie:

```bash
make e2e_test PLAYWRIGHT_ARGS="e2e/views/queen-rearing/batches.spec.js"
make e2e_test            # pełna suita (elm przez make elm_test, bramki: make all_test)
```

## Konwencje

- Plik = jeden główny widok; katalog grupuje widoki współdzielące moduł Elma albo domenę (`views/<grupa>/`, przekrojowe w `cross-cutting/`).
- Blok `test.describe('<ViewState>: ...')` niesie adnotację Playwright typu `openspec` ze ścieżką specyfikacji i nazwą wymagania, które scenariusz sprawdza.
- Tytuły istniejących testów zachowano 1:1 przy przenoszeniu (wyjątki: test drag-and-drop rozdzielony na 3 scenariusze per lista).
- **Zmiana widoku = test w pliku widoku**: zmiana funkcjonalna OpenSpec dodająca/zmieniająca widok dopisuje lub aktualizuje scenariusz w pliku tego widoku w tej samej zmianie (albo jawnie klasyfikuje pokrycie Elm/`rules_test`/ręczne w macierzy poniżej). Nowy widok powstaje razem z nowym plikiem E2E.
- Macierz poniżej aktualizujemy w tej samej zmianie co testy.

## Konfiguracja równoległości

- `playwright.config.js` włącza `fullyParallel: true`.
- Liczba workerów: `3` lokalnie, `2` w CI (nadpisanie: `PLAYWRIGHT_WORKERS` lub `PLAYWRIGHT_ARGS="--workers=1"`).
- CI serwuje zbudowaną paczkę (`npm run preview`), lokalnie `npm run dev`.
- Testy muszą być izolowane: brak współdzielonego stanu modułowego, brak zależności od kolejności; każdy test w osobnym `BrowserContext`.


| Plik | Zakres |
|------|--------|
| `session.js` | `installE2ESession(page)` (tryb `__E2E__`, stub GSI, język PL z zachowaniem `__PRESERVE_LANGUAGE__`, goto `/`, zgoda do niezbędnych), `dismissConsentIfVisible(page)` (jedyne miejsce tekstu przycisku „Tylko niezbędne”), `signIn(page, {uid, email})`, `resetE2EState(page)` |
| `factories.js` | `apiary()`, `hive()`, `ulik()`, `note()`, `userSettings()`, `queenRearingState()` — komplet pól wymaganych przez dekodery Elma z sensownymi wartościami domyślnymi |
| `csv.js` | `parseSemicolonCsv` |
| `navigation.js` | `openApiariesList(page, english)` — z domyślnego widoku To-Do do połączonej listy pasieczysk |

Warianty świadome: `views/public/*` używa `beforeEach` bez wymuszania języka (widoki publiczne, brak stubu GSI); `views/commercial/note-tagging.spec.js` zachowuje oryginalny `beforeEach` (język tylko gdy brak klucza — potrzebne dla testu EN), ale korzysta ze współdzielonego `dismissConsentIfVisible`.

## Mapa widok → pliki

- `views/public/`: `landing.spec.js`, `directory.spec.js`, `profile.spec.js`
- `views/login/`: `login.spec.js`
- `views/apiaries/`: `apiary-list.spec.js`, `apiary-ordering.spec.js`, `apiary-nfc.spec.js`
- `views/commercial/`: `hive-list.spec.js`, `hive-detail.spec.js`, `hive-notes.spec.js`, `note-tagging.spec.js`, `work-frame.spec.js`, `varroa.spec.js`
- `views/mating/`: `ulik-list.spec.js`, `ulik-detail.spec.js`, `mating-demand.spec.js`
- `views/queen-rearing/`: `batches.spec.js`, `batch-detail.spec.js`, `resources.spec.js`, `calendar.spec.js`, `analytics.spec.js`, `availability.spec.js`, `export.spec.js`
- `views/settings/`: `settings.spec.js`, `public-profile.spec.js`, `account-deletion.spec.js`
- `views/todo/`: `todo.spec.js`
- `views/performance/`: `performance.spec.js`
- `cross-cutting/`: `main-navigation.spec.js`, `cross-view-data-sync.spec.js`, `consent.spec.js`, `analytics.spec.js`, `component-standards.spec.js`, `branding.spec.js`, `responsive.spec.js`, `form-validation.spec.js`, `hive-name-emoji-colors.spec.js`

## Dodatkowe scenariusze (katalog z `openspec/changes/split-e2e-tests-by-view/design.md`)

- **P0 (NEW-01…NEW-10)** — dopisane w tej zmianie w plikach widoków (patrz wiersze macierzy z adnotacją NEW-xx).
- **P1 (NEW-11…NEW-20)** — świadomie odłożone po podziale (osobne zadania); macierz oznacza je jako luki P1.
- **P2 (NEW-21…NEW-26)** — bramkowane implementacją zmian funkcjonalnych (`akcje-ule-towarowe`, `varroa-monitoring-chart`/`skutecznosc-leczenia-warrozy`, `commercial-hive-breeding-evaluation`, `apiary-sharing-between-users`, `allowed-emails-login-restriction`, `hive-note-todo-tag`); dopisywane przy implementacji tych zmian.

## Macierz pokrycia wymagań OpenSpec

Klasyfikacja per specyfikacja: `E2E` wskazuje plik(i) widoku ze scenariuszami pokrywającymi obszar specyfikacji; `Elm` — testy jednostkowe; `make rules_test` — reguły Firestore (tryb E2E je omija); `ręczne` — procesy bez pokrycia automatycznego. Wiersz bez pliku E2E i bez testu Elm to jawna luka (ostatnia kolumna).

| Wymaganie OpenSpec (specyfikacja — nazwa) | Poziom | Plik E2E | Test Elm / rules | Uwaga |
|-------------------------------------------|--------|----------|------------------|-------|
| account-deletion — Account deletion is available in General Settings | E2E | views/settings/account-deletion.spec.js | - |  |
| account-deletion — Account deletion requires the exact confirmation phrase | E2E | views/settings/account-deletion.spec.js | - |  |
| account-deletion — User can cancel account deletion | E2E | views/settings/account-deletion.spec.js | - |  |
| account-deletion — Account deletion removes associated data | E2E | views/settings/account-deletion.spec.js | - |  |
| apiary-and-series-performance — Widok wydajności i nawigacja | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Filtr okresu analizy | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Metryki trutowisk | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Zakres raportu trutowisk | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Metryki serii hodowlanych | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Źródło danych, brak nowych odczytów i memoizacja | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Stany puste i mała liczba danych | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Wizualizacja, responsywność, i18n i tryb ciemny | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Opcjonalny eksport CSV podsumowania | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-and-series-performance — Testy metryk i widoku wydajności | E2E + Elm | views/performance/performance.spec.js | frontend/tests/PerformanceTest.elm |  |
| apiary-map-from-address — Mapa pasiek nad listą katalogu | E2E + Elm | views/public/directory.spec.js | frontend/tests/ApiaryMapTest.elm |  |
| apiary-map-from-address — Sekwencyjne geokodowanie adresów po stronie klienta | E2E + Elm | views/public/directory.spec.js | frontend/tests/ApiaryMapTest.elm |  |
| apiary-map-from-address — Cache geokodowania w przeglądarce | E2E + Elm | views/public/directory.spec.js | frontend/tests/ApiaryMapTest.elm |  |
| apiary-map-from-address — Informacja o przetwarzaniu adresów i dostępność mapy | E2E + Elm | views/public/directory.spec.js | frontend/tests/ApiaryMapTest.elm |  |
| apiary-map-from-address — Testy mapy i geokodowania | E2E + Elm | views/public/directory.spec.js | frontend/tests/ApiaryMapTest.elm |  |
| apiary-nfc-link — Model i trwałość linku NFC pasieczyska | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-nfc-link — Interfejs linku NFC w pasieczysku | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-nfc-link — Deterministyczny link NFC pasieczyska | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-nfc-link — Deep link `#apiary/{apiaryId}` | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-nfc-link — Dostęp do linku NFC pasieczyska | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-nfc-link — Spójność interfejsu, i18n i trybu ciemnego | E2E + Elm | views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| apiary-ordering — Reorder apiaries by drag and drop | E2E + Elm | views/apiaries/apiary-ordering.spec.js | frontend/tests/OrderTest.elm |  |
| apiary-ordering — Persist apiary order | E2E + Elm | views/apiaries/apiary-ordering.spec.js | frontend/tests/OrderTest.elm |  |
| apiary-ordering — Keep drag operations separate from card actions | E2E + Elm | views/apiaries/apiary-ordering.spec.js | frontend/tests/OrderTest.elm |  |
| apiary-public-page-and-directory — Model i przechowywanie publicznego profilu | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Walidacja i unikalność sluga | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Routing publiczny i rozpoznawanie ścieżek | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Publikacja i cofnięcie publikacji profilu | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Renderowanie i sanityzacja treści Markdown | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Przetwarzanie i limit zdjęcia profilowego | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Katalog „Nasze pasieki” — lista profili | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Publiczny odczyt profilu | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Dostęp właściciela do profilu | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Prywatne mapowanie i atomowe przypisanie profilu | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Zwijana sekcja profilu publicznego w Ustawieniach | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Spójność językowa, motywu i dostępności | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Usuwanie konta i profilu publicznego | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-public-page-and-directory — Testy i weryfikacja zmiany | E2E + Elm | views/public/profile.spec.js, views/public/directory.spec.js | frontend/tests/PublicProfileTest.elm |  |
| apiary-views — Show apiaries in separate type-specific views | E2E | views/apiaries/apiary-list.spec.js | - |  |
| apiary-views — Create an apiary from its type-specific view | E2E | views/apiaries/apiary-list.spec.js | - |  |
| apiary-views — Preserve apiary data when its view is disabled | E2E | views/apiaries/apiary-list.spec.js | - |  |
| apiary-views — Pasieczyska use semantic colors for create, rename, delete, and navigation actions | E2E | views/apiaries/apiary-list.spec.js | - |  |
| app-branding — Ikona strony z emoji pszczoły | E2E | cross-cutting/branding.spec.js | - |  |
| app-branding — Ikona dostępna w środowisku developerskim i produkcyjnym | E2E | cross-cutting/branding.spec.js | - |  |
| collapsible-hive-settings — Niezależne zwijane sekcje w widoku ula i ulika | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Podział pól na sekcje | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Zachowanie danych i brak niezamierzonego zapisu | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Akcje zapisu i anulowania pozostają widoczne | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Spójność wizualna z sekcjami Ustawień | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Dostępność i obsługa dotykowa | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Stan sesyjny bez trwałej persystencji | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Testy przełączania i zachowania danych | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Stała oś czasu cyklu matki w widoku ulika weselnego | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Stałe podsumowanie terminów i opalitka pod ustawieniami | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Brak dodatkowych nagłówków grup w szczegółach ulika weselnego | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| collapsible-hive-settings — Odstęp między bieżącym stanem a akcjami zmiany stanu | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-breeding-evaluation — Globalny przełącznik oceny hodowlanej | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Flaga „Ul w ocenie” | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Zwijana sekcja „Przegląd do oceny” | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Katalog pytań formularza | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Zapis przeglądu jako normalnej notatki | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Stały format notatki | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Format pliku CSV | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Eksport bieżącego ula | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Eksport wszystkich uli w ocenie z Ustawień | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Bezpieczeństwo, prywatność i trwałość danych | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-breeding-evaluation — Dostępność, języki i motywy | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/BreedingEvaluationTest.elm |  |
| commercial-hive-detail-tabs — Pasek zakładek Karty ula towarowego | E2E + Elm | views/commercial/hive-detail.spec.js, views/commercial/hive-list.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-detail-tabs — Warunkowa dostępność zakładek funkcji | E2E + Elm | views/commercial/hive-detail.spec.js, views/commercial/work-frame.spec.js, views/commercial/varroa.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-detail-tabs — Zakładka „Matka” i „Ustawienia” z przełącznikami funkcji na górze | E2E + Elm | views/commercial/hive-detail.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-detail-tabs — Zakładka „Poławianie pyłku” z formularzem pobrania i historią | E2E + Elm | views/commercial/hive-detail.spec.js, views/commercial/pollen.spec.js | frontend/tests/HiveSectionsTest.elm, frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Szybka akcja „Pobrano pyłek” (100 g) tylko przy ustawionym poławiaczu | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Tag notatek `pylek` („Pyłek”/„Pollen”, fioletowy) | E2E + Elm | views/commercial/note-tagging.spec.js, views/commercial/pollen.spec.js | frontend/tests/NoteTagsTest.elm, frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Formularz pobrania (walidacja daty i ilości) i historia | E2E + Elm | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Interwały poławiacza w edycji pasieki (domyślnie 2/7, walidacja >= 1) | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Alert `(!)` opróżnienia poławiacza i kasowanie przez pobranie | E2E + Elm | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| polawianie-pylku-ule-towarowe — Podwidok pasieki z wykresem zbiorów, „Cały sezon” i selektor uli | E2E + Elm | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| wlaczanie-polawiania-pylku-pasieki-towarowej — Tick opt-in (domyślnie wyłączony, dekoder False) | E2E + Elm | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm, frontend/tests/HiveSectionsTest.elm |  |
| wlaczanie-polawiania-pylku-pasieki-towarowej — Pola interwałów tylko przy włączonym ticku, dane zachowane | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenTest.elm |  |
| wlaczanie-polawiania-pylku-pasieki-towarowej — Ukrycie/przywrócenie powierzchni poławiania (fallback widoków) | E2E + Elm | views/commercial/pollen.spec.js | frontend/tests/HiveSectionsTest.elm, frontend/tests/PollenTest.elm |  |
| wlaczanie-polawiania-pylku-pasieki-towarowej — Brak ticka w trutowisku i przy tworzeniu pasieki | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Selektor zbiorczy i przycisk „Zastosuj do wszystkich uli” w edycji pasieki towarowej | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Dialog potwierdzenia z nazwą pasieki, typem poławiacza i liczbą uli | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Potwierdzenie typu ustawia pollenTrap, pollenTrapSince i pollenTrappingEnabled = true | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenBulkTest.elm |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — „Brak” czyści pollenTrap, pollenTrapSince, lastPollenCollectionDate i ustawia pollenTrappingEnabled = false | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenBulkTest.elm |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Idempotencja: ten sam typ zachowuje daty, nie resetuje alertów | E2E | views/commercial/pollen.spec.js | frontend/tests/PollenBulkTest.elm |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Anulowanie i Escape nie zmieniają stanu i przywracają fokus | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Ule spoza pierwszej strony paginacji są objęte zbiorczym zapisem | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Operacja nie dotyka uli ani bramki innej pasieki | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Synchronizacja checkboxa; późniejszy „Zapisz” nie cofa bramki | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Brak sekcji w trutowisku i przy tworzeniu pasieki | E2E | views/commercial/pollen.spec.js | - |  |
| zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej — Pusta pasieka blokuje przycisk z komunikatem | E2E | views/commercial/pollen.spec.js | - |  |
| zwalczanie-warrozy-ule-towarowe — Zakładka zawsze widoczna i dynamiczne pola 4 zabiegów | E2E + Elm | views/commercial/varroa-treatment.spec.js | frontend/tests/VarroaTreatmentFormTest.elm, frontend/tests/HiveSectionsTest.elm |  |
| zwalczanie-warrozy-ule-towarowe — Walidacja ilości/zakresu dat i zapis zabiegów jako notatek z tagiem `leczenie` | E2E + Elm | views/commercial/varroa-treatment.spec.js | frontend/tests/VarroaTreatmentFormTest.elm |  |
| zwalczanie-warrozy-ule-towarowe — Alert `(!)` niewyjętych pasków na karcie ula i w To-Do, kasowanie przyciskiem „Odnotuj wyjęcie pasków” | E2E + Elm | views/commercial/varroa-treatment.spec.js | frontend/tests/VarroaTreatmentFormTest.elm, frontend/tests/TodoTest.elm |  |
| commercial-hive-detail-tabs — Odfiltrowane listy notatek i stany ładowania w zakładkach specjalnych | E2E + Elm | views/commercial/hive-detail.spec.js, views/commercial/work-frame.spec.js, views/commercial/varroa.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-detail-tabs — Sesyjny stan zakładki, dostępność i responsywność | E2E + Elm | views/commercial/hive-detail.spec.js, views/commercial/hive-list.spec.js | frontend/tests/HiveSectionsTest.elm |  |
| commercial-hive-ordering — Reorder commercial hives by drag and drop | E2E + Elm | views/commercial/hive-list.spec.js | frontend/tests/OrderTest.elm |  |
| commercial-hive-ordering — Persist commercial hive order per apiary | E2E + Elm | views/commercial/hive-list.spec.js | frontend/tests/OrderTest.elm |  |
| commercial-hive-ordering — Keep hive actions separate from dragging | E2E + Elm | views/commercial/hive-list.spec.js | frontend/tests/OrderTest.elm |  |
| commercial-hive-ordering — Commercial hive cards provide visible drag feedback | E2E + Elm | views/commercial/hive-list.spec.js | frontend/tests/OrderTest.elm |  |
| commercial-hive-work-frame — Flaga „Używa ramki pracy” w ustawieniach ula towarowego | E2E + Elm | views/commercial/work-frame.spec.js | frontend/tests/WorkFrameTest.elm |  |
| commercial-hive-work-frame — Podpowiedź kolejnej sekcji w cyklu 1, 2, 3 | E2E + Elm | views/commercial/work-frame.spec.js | frontend/tests/WorkFrameTest.elm |  |
| commercial-hive-work-frame — Panel wycięcia sekcji ramki pracy | E2E + Elm | views/commercial/work-frame.spec.js | frontend/tests/WorkFrameTest.elm |  |
| commercial-hive-work-frame — Wycięcie zapisywane jako notatka z tagiem „Ramka pracy” | E2E + Elm | views/commercial/work-frame.spec.js | frontend/tests/WorkFrameTest.elm |  |
| commercial-hive-work-frame — Data odniesienia przed pierwszym wycięciem | E2E + Elm | views/commercial/work-frame.spec.js | frontend/tests/WorkFrameTest.elm |  |
| commercial-hives-button-colors — Wykorzystanie istniejących ról zamiast nowej palety | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Ciemnozielone akcje główne i nawigacyjne | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Czerwone akcje destrukcyjne | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Anulowanie jako akcja drugorzędna, nie czerwona | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Niebieskie akcje NFC i brązowe dyktowanie | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Neutralny uchwyt zmiany kolejności | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Stany nieaktywne i ładowania | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Widoczny fokus klawiatury i spójność między widokami | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| commercial-hives-button-colors — Testy ról i stanów akcji | E2E | cross-cutting/component-standards.spec.js, views/settings/settings.spec.js | - |  |
| cross-view-data-sync — Natychmiastowa propagacja mutacji między widokami | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Aktualizacja widoków pochodnych | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Wejście w widok nie pokazuje nieaktualnego cache | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Reakcja na zmiany z Firestore w otwartym widoku | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Optymistyczna aktualizacja z wycofaniem błędu | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Brak przeładowania i zachowanie kontekstu widoku | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Ograniczony koszt subskrypcji | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| cross-view-data-sync — Parytet trybu testowego E2E | E2E | cross-cutting/cross-view-data-sync.spec.js | - |  |
| firebase-usage-analytics — Measure user geographic origin and language via Firebase Analytics | E2E + Elm | cross-cutting/analytics.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| firebase-usage-analytics — Track usage of core application sections | E2E + Elm | cross-cutting/analytics.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| firebase-usage-analytics — Track key feature actions within each beekeeping module | E2E + Elm | cross-cutting/analytics.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| firebase-usage-analytics — Track queen rearing export subview visits | E2E + Elm | cross-cutting/analytics.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| firebase-usage-analytics — Exclude PII and fail gracefully when analytics is unavailable | E2E + Elm | cross-cutting/analytics.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| firestore-access-control — Apiary data is restricted to its owner | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| firestore-access-control — Users can load only owned apiaries | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| firestore-access-control — Queen-rearing collections are restricted to their owner | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| firestore-access-control — Collaborator membership is unsupported | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| firestore-access-control — Hive subcollections inherit apiary authorization | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| firestore-access-control — Access rules are verified by automated tests | make rules_test | - | make rules_test | Tryb E2E (window.__E2E__ / localhost) omija reguły Firestore; weryfikacja wyłącznie regułami. |
| grill-me-skill-for-openspec — Obowiązkowy proces „Grill me” dla zmian OpenSpec | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Rejestracja reguły w AGENTS.md i szablon procesu | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Osiem kroków procesu „Grill me” | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Pytania zadawane pojedynczo z opcjami i rekomendacją | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Podział pytań na weryfikowalne przez AI i decyzyjne | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Zakres obszarów przepytywania zależny od rozmiaru zmiany | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Zapis decyzji i spójność dokumentów zmiany | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Rozstrzyganie i jawne oznaczanie otwartych pytań | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Warunki zdjęcia znacznika przeglądu | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Zakres zmiany ograniczony do procesu i dokumentacji | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| grill-me-skill-for-openspec — Spójność z istniejącymi regułami repozytorium | ręczne | - | - | Proces OpenSpec (przegląd Grill-me); bez pokrycia automatycznego. |
| hive-name-emoji-colors — Emotikony kolorowe w nazwie uli | E2E + Elm | cross-cutting/hive-name-emoji-colors.spec.js | frontend/tests/HiveBreedLineTest.elm |  |
| hive-name-emoji-colors — Zachowanie emotikon w zrzucie stanu ula | E2E + Elm | cross-cutting/hive-name-emoji-colors.spec.js | frontend/tests/HiveSnapshotTest.elm |  |
| hive-name-emoji-colors — Brak zmian modelu i danych | E2E | cross-cutting/hive-name-emoji-colors.spec.js | - | Zapisy przez istniejące porty `jsCreateHive`/`jsUpdateHive`/`jsCreateUlik` w trybie E2E |
| hive-note-tagging — Note Tag List | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Predefined Tags With Colors | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Adding Tags to an Existing Note | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Removing Tags From a Note Card | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Tag Limit | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Tagging Available in Every Hive | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-tagging — Backward Compatibility With Existing Notes | E2E + Elm | views/commercial/note-tagging.spec.js | frontend/tests/NoteTagsTest.elm |  |
| hive-note-todo-tag — TODO Tag | E2E + Elm | views/commercial/hive-notes.spec.js, views/todo/todo.spec.js | frontend/tests/TodoTest.elm, frontend/tests/NoteTagsTest.elm |  |
| hive-note-todo-tag — Hive Marked With Exclamation | E2E + Elm | views/commercial/hive-notes.spec.js, views/todo/todo.spec.js | frontend/tests/TodoTest.elm, frontend/tests/NoteTagsTest.elm |  |
| hive-note-todo-tag — Hive Appears on Todo List | E2E + Elm | views/commercial/hive-notes.spec.js, views/todo/todo.spec.js | frontend/tests/TodoTest.elm, frontend/tests/NoteTagsTest.elm |  |
| hive-note-todo-tag — No Migration | E2E + Elm | views/commercial/hive-notes.spec.js, views/todo/todo.spec.js | frontend/tests/TodoTest.elm, frontend/tests/NoteTagsTest.elm |  |
| hives — Voice Dictation for Commercial Hive Notes | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — Commercial Hive Management | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — Hive Vertical Display | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — New Hive Types Support | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — Commercial hive primary actions use dark green | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — Commercial hive destructive actions use red and cancel actions use secondary styling | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| hives — Commercial hive voice dictation uses warm brown | E2E | views/commercial/hive-list.spec.js, views/commercial/hive-detail.spec.js | - |  |
| main-navigation — Open and operate the main menu | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Show enabled primary views | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Keep settings and logout available | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Keep Performance available to signed-in users | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Handle disabling the current view | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Keep a session navigation history | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Return to the previously visited view | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Return a detail to its containing projection when history is empty | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Return to the default parent when history is empty | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Replace stale history after action redirects | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Keep back controls and browser routing unchanged | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| main-navigation — Clear history when a module is disabled | E2E + Elm | cross-cutting/main-navigation.spec.js | frontend/tests/NavigationTest.elm |  |
| mating-apiaries — Mating Hive States and Lifecycle | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Timeline and History | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Moving Mating Hives | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Korpusowy Mating Hives | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Identify mating hives requiring attention | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Mating apiary indicates hives requiring immediate attention | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Mating-hive list can show only hives requiring action | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Automatic entry into Potentially Unmated (PNU) | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Automatic entry into Potentially Mated Laying (PUNC) | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Transitions from Potentially Unmated (PNU) | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Transitions from Potentially Mated Laying (PUNC) | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Existing manual transitions are preserved | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Insemination Effectiveness Metrics | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — CSV Export Includes Introduction Date Metrics | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-apiaries — Queen Introduction Date Field | E2E + Elm | views/mating/ulik-list.spec.js, views/mating/ulik-detail.spec.js | frontend/tests/TrutowiskoTest.elm, frontend/tests/UlikDetailTest.elm |  |
| mating-hive-ordering — Reorder mating hives by drag and drop | E2E + Elm | views/mating/ulik-list.spec.js | frontend/tests/OrderTest.elm |  |
| mating-hive-ordering — Persist mating-hive order within the mating apiary | E2E + Elm | views/mating/ulik-list.spec.js | frontend/tests/OrderTest.elm |  |
| mating-hive-ordering — Keep mating-hive actions separate from dragging | E2E + Elm | views/mating/ulik-list.spec.js | frontend/tests/OrderTest.elm |  |
| nfc-and-data — NFC Tag Linking | E2E + Elm | views/apiaries/apiary-nfc.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/RouteTest.elm |  |
| nfc-and-data — Database Schema | E2E + Elm | views/apiaries/apiary-nfc.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/RouteTest.elm |  |
| nfc-and-data — NFC actions use blue styling | E2E + Elm | views/apiaries/apiary-nfc.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/RouteTest.elm |  |
| privacy-and-consent — Privacy information is available | E2E + Elm | cross-cutting/consent.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| privacy-and-consent — Privacy choices are supported | E2E + Elm | cross-cutting/consent.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| privacy-and-consent — Privacy obligations are specified before implementation | E2E + Elm | cross-cutting/consent.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| privacy-and-consent — Conditional Firebase Analytics initialization and collection gating | E2E + Elm | cross-cutting/consent.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| public-landing-page — Landing przed logowaniem pod adresem `/` | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Publiczny nagłówek z zakładkami i logowaniem | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Zakładka „O projekcie” | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Zakładka „Nasze pasieki” z publicznym katalogiem | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Wejście do logowania pod `/login` | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Wylogowanie wraca do trasy logowania | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Spójność języka i trybu ciemnego | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| public-landing-page — Brak nowych odczytów i ujawniania danych | E2E (NEW-04) + Elm | views/public/landing.spec.js | frontend/tests/RouteTest.elm | Zimne wejścia i nieznane trasy dopisane w NEW-04. |
| queen-line-daily-availability — Widok dostępności matek i domyślny zakres dat | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Zmiana i walidacja zakresu dat | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Wyliczanie liczby matek nieunasiennionych (N) | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Wyliczanie liczby matek unasiennionych (UNC) | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Liczniki matek i pomijanie serii zakończonych | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Grupowanie, tabela i szczegóły serii | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Filtr linii hodowlanych | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Pusty stan i ukrywanie dat przeszłych | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Spójność czasu i strefy czasowej | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Opcjonalny eksport CSV zestawienia | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Dostępność interfejsu, i18n i tryb ciemny | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-line-daily-availability — Testy wyliczeń i nawigacji | E2E + Elm | views/queen-rearing/availability.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Configure queen-rearing defaults | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Manage queen-rearing resources | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Create and start a rearing batch | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Reserve and release colonies exclusively | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Progress and complete a rearing batch | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Show batch schedule and next-action urgency | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Inspect and edit batch details | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Kalendarz terminów serii hodowlanych | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Alert serii wymagających działania | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Wyszukiwanie serii hodowlanych | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Filtrowanie listy według statusu | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Inspect starter and finisher calendars | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Zakres i agregaty zestawień | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Wskaźniki skuteczności serii | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Niezależne przypisywanie startera i finishera bez zmiany stanu serii | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Ostrzeganie o konfliktach zajętości zasobów z wyjątkiem ciągłości w tym samym dniu | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Fundament danych pod eksport do Trello | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Zarządzanie zasobami ramki hodowlanej z kodem NFC | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Seria hodowlana wymaga przypisania ramki hodowlanej | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Inteligentny routing NFC dla ramki hodowlanej | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing — Eksport serii hodowlanej do darmowego Trello | E2E + Elm | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-csv-export — Sekcja eksportu z dwiema akcjami CSV | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Format i kodowanie CSV | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Zawartość eksportu serii matek | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Zawartość eksportu zasobów hodowlanych | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Nazwy plików i pobieranie po stronie klienta | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Obsługa braku danych | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Spójność interfejsu, i18n i tryb ciemny | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-csv-export — Testy generatora i pobierania | E2E + Elm | views/queen-rearing/export.spec.js | frontend/tests/QueenRearingCsvTest.elm |  |
| queen-rearing-methods — Configure queen rearing method in settings MUST be supported | E2E (NEW-08) + Elm | views/settings/settings.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm | Luka: ustawienie metody hodowli nie istnieje jeszcze w aplikacji (zmiana funkcjonalna); NEW-08 odłożone. |
| queen-rearing-methods — Short description of rearing method MUST be available via info icon | E2E (NEW-08) + Elm | views/settings/settings.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm | Luka: ustawienie metody hodowli nie istnieje jeszcze w aplikacji (zmiana funkcjonalna); NEW-08 odłożone. |
| queen-rearing-methods — Resource validation MUST match the active rearing method | E2E (NEW-08) + Elm | views/settings/settings.spec.js, views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm | Luka: ustawienie metody hodowli nie istnieje jeszcze w aplikacji (zmiana funkcjonalna); NEW-08 odłożone. |
| queen-rearing-resources — Nawigacja do zarządzania zasobami z widoku Hodowli matek | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-resources — Trzy zwijane sekcje w widoku Zarządzanie zasobami | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-resources — Zarządzanie listą matek reproduktorek | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-resources — Zarządzanie listami starterów i finisherów | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-resources — Spójna stylizacja w Tailwind CSS i wsparcie trybu ciemnego | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| queen-rearing-resources — Główny widok Hodowli matek | E2E + Elm | views/queen-rearing/resources.spec.js | frontend/tests/QueenRearingTest.elm |  |
| readme-sync-and-ai-rule — README zgodny z obecnym stanem kodu | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Wymagana struktura i kolejność sekcji README | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Zwięzłość README i delegowanie szczegółów do docs/ | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Rozdział odpowiedzialności README, CHANGELOG, docs i OpenSpec | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Weryfikacja komend, konfiguracji i wdrożenia | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Oznaczanie funkcji planowanych | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Reguła obowiązkowej weryfikacji README w AGENTS.md | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Definicja zmian wymagających aktualizacji README | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Brak sekretów i duplikacji historii w README | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Zakres zmiany i walidacja | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| readme-sync-and-ai-rule — Kryteria akceptacji README i reguły AI | ręczne | - | - | Reguła utrzymania README dla agentów; weryfikacja przy przeglądzie zmiany. |
| settings-and-user — Sectioned Settings and Feature Toggles | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Collapsible Settings Sections | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Language Selection Setting | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Translated View Strings Across All Views | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — I18n Translation Module | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Consistent Numeric Settings Controls | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Consistent Optional Module Toggles | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| settings-and-user — Varroa monitoring global toggle | E2E + Elm | views/settings/settings.spec.js, views/login/login.spec.js | frontend/tests/PrivacyConsentTest.elm |  |
| testing-and-ci — Continuous Integration and Automated Tests | make all_test | - | make all_test | Bramki CI: elm_test + e2e_test + test_openspec. |
| testing-and-ci — Firebase deployment after successful main CI | make all_test | - | make all_test | Bramki CI: elm_test + e2e_test + test_openspec. |
| testing-and-ci — Comprehensive Test Coverage and Validation | make all_test | - | make all_test | Bramki CI: elm_test + e2e_test + test_openspec. |
| todo-view-issues-navigation — Automatycznie generowana lista To-Do | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Model pozycji i stabilny identyfikator | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Reguły dla uli towarowych | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Pozycje z tagu TODO notatek uli towarowych | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Reguły dla ulików weselnych | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Reguły dla serii hodowlanych | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Waga, sortowanie, limit i grupowanie | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Pozycja menu i licznik pilnych zadań | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Nawigacja z pozycji i powrót do To-Do | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Pusty stan i rozróżnienie braku danych | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Wydajność wyliczania | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Spójność interfejsu, i18n i dostępność | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Testy reguł, sortowania i nawigacji | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| todo-view-issues-navigation — Zaległe wycięcie sekcji ramki pracy | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm | Większość reguł pokrywają testy Elm (Todo/Rules); E2E sprawdza integrację widoku. |
| trutowsk-zapotrzebowanie — Collapsible Zapotrzebowanie section on mating apiaries list | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| trutowsk-zapotrzebowanie — Queen demand search with required queen count | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| trutowsk-zapotrzebowanie — Search type selector | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| trutowsk-zapotrzebowanie — Include PUNC option for UNC search | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| trutowsk-zapotrzebowanie — Optional grouping by mating apiary | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| trutowsk-zapotrzebowanie — Demand calculation results display and navigation | E2E + Elm | views/mating/mating-demand.spec.js | frontend/tests/TrutowskZapotrzebowanieTest.elm |  |
| ui-component-standards — Spójne role i hierarchia przycisków | E2E + Elm | cross-cutting/component-standards.spec.js | frontend/tests/UiComponentsTest.elm |  |
| ui-component-standards — Przewidywalne rozmieszczenie akcji | E2E + Elm | cross-cutting/component-standards.spec.js | frontend/tests/UiComponentsTest.elm |  |
| ui-component-standards — Spójne wymiary i odstępy komponentów | E2E + Elm | cross-cutting/component-standards.spec.js | frontend/tests/UiComponentsTest.elm |  |
| ui-component-standards — Responsywne rozmieszczenie komponentów | E2E + Elm | cross-cutting/component-standards.spec.js | frontend/tests/UiComponentsTest.elm |  |
| ui-component-standards — Dostępne stany interakcji komponentów | E2E + Elm | cross-cutting/component-standards.spec.js | frontend/tests/UiComponentsTest.elm |  |
| ui-responsive-layout — Brak poziomego przepełnienia na ekranach mobilnych | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Układ jednokolumnowy i elastyczne nagłówki na mobile | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Wykorzystanie przestrzeni na laptopach i komputerach | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Wygodna obsługa dotykowa na telefonie | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Czytelna prezentacja gęstych danych i tabel | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Modale, okna potwierdzenia i menu dopasowane do ekranu telefonu | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-responsive-layout — Weryfikacja mobilna i desktopowa dla kolejnych widoków | E2E | cross-cutting/responsive.spec.js | - | Rozbicie mega-testu na smoke per widok: NEW-14 (P1). |
| ui-theme-colors — Zielona paleta interfejsu z wysokim kontrastem tekstu (Light i Dark) | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Czerwone przyciski akcji usuwania | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Spójność przycisków zmiany stanów ulików weselnych z osią czasu | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Ciemnozielone akcje nawigacji, dodawania i przełączania motywu w ustawieniach | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Jasnozielone akcje zwijania sekcji | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Czerwone akcje usuwania i anulowania w ustawieniach | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-theme-colors — Wysoki kontrast i widoczne stany interakcji przycisków ustawień | E2E | views/settings/settings.spec.js, cross-cutting/component-standards.spec.js | - |  |
| ui-ux-apiary-list — Karty pasieczysk responsywne | E2E | views/apiaries/apiary-list.spec.js | - |  |
| ui-ux-apiary-list — Cele dotykowe akcji na karcie pasieczyska | E2E | views/apiaries/apiary-list.spec.js | - |  |
| ui-ux-apiary-list — Nagłówek widoku bez nakładania się na wąskim ekranie | E2E | views/apiaries/apiary-list.spec.js | - |  |
| ui-ux-commercial-hive-list — Responsywny układ kart uli | E2E | views/commercial/hive-list.spec.js | - |  |
| ui-ux-commercial-hive-list — Akcje na karcie uła wygodne w dotyku | E2E | views/commercial/hive-list.spec.js | - |  |
| ui-ux-commercial-hive-list — Przycisk „Pokaż więcej” dostępny na każdym ekranie | E2E | views/commercial/hive-list.spec.js | - |  |
| ui-ux-commercial-hive-list — Varroa subview switcher | E2E | views/commercial/hive-list.spec.js | - |  |
| ui-ux-commercial-hive-list — Responsive varroa monitoring layout | E2E | views/commercial/hive-list.spec.js | - |  |
| ui-ux-hive-detail — Formularz danych technicznych czytelny na każdym ekranie | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-hive-detail — Przyciski edytora korpusów wygodne w dotyku | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-hive-detail — Notatki i dyktowanie dostępne na każdym ekranie | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-hive-detail — Hive Detail Note Tag Layout | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-hive-detail — Hive Detail Note Tag Accessibility | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-hive-detail — Hive Card TODO Indicator | E2E | views/commercial/hive-detail.spec.js | - |  |
| ui-ux-landing-view — Czytelny układ strony startowej na telefonie i laptopie | E2E (NEW-04) | views/public/landing.spec.js | - |  |
| ui-ux-landing-view — Przycisk CTA wygodny w dotyku i klikalny | E2E (NEW-04) | views/public/landing.spec.js | - |  |
| ui-ux-landing-view — Lista funkcji czytelna na każdym ekranie | E2E (NEW-04) | views/public/landing.spec.js | - |  |
| ui-ux-mating-apiary-list — Responsywny układ kart ulików i sterowania | E2E | views/mating/ulik-list.spec.js | - |  |
| ui-ux-mating-apiary-list — Akcje i alerty na karcie ułika wygodne w dotyku | E2E | views/mating/ulik-list.spec.js | - |  |
| ui-ux-mating-apiary-list — Oś czasu cyklu matki czytelna na każdym ekranie | E2E | views/mating/ulik-list.spec.js | - |  |
| ui-ux-mating-hive-detail — Przyciski przejść stanów ułika wygodne w dotyku | E2E | views/mating/ulik-detail.spec.js | - |  |
| ui-ux-mating-hive-detail — Oś czasu cyklu matki czytelna na telefonie i laptopie | E2E | views/mating/ulik-detail.spec.js | - |  |
| ui-ux-mating-hive-detail — Formularz ustawień ułika dostępny na każdym ekranie | E2E | views/mating/ulik-detail.spec.js | - |  |
| ui-ux-performance — Metryki wydajności czytelne na telefonie | E2E | views/performance/performance.spec.js | - |  |
| ui-ux-performance — Eksport CSV dostępny na każdym ekranie | E2E | views/performance/performance.spec.js | - |  |
| ui-ux-public-directory — Mapa i katalog pasiek na telefonie | E2E | views/public/directory.spec.js | - |  |
| ui-ux-public-directory — Przejście do profilu z katalogu wygodne w dotyku | E2E | views/public/directory.spec.js | - |  |
| ui-ux-public-profile — Formularz profilu publicznego responsywny | E2E | views/public/profile.spec.js | - |  |
| ui-ux-public-profile — Akcje profilu wygodne w dotyku | E2E | views/public/profile.spec.js | - |  |
| ui-ux-queen-availability — Dostępności matek w układzie przyjaznym dla telefonu | E2E | views/queen-rearing/availability.spec.js | - |  |
| ui-ux-queen-availability — Filtry dat i linii dostępne na wąskim ekranie | E2E | views/queen-rearing/availability.spec.js | - |  |
| ui-ux-queen-rearing — Lista partii hodowlanych responsywna | E2E | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js, export.spec.js | - |  |
| ui-ux-queen-rearing — Akcje partii (Trello, eksport, komasowanie) wygodne w dotyku | E2E | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js, export.spec.js | - |  |
| ui-ux-queen-rearing — Kalendarz pracy czytelny na każdym ekranie | E2E | views/queen-rearing/batches.spec.js, batch-detail.spec.js, calendar.spec.js, analytics.spec.js, export.spec.js | - |  |
| ui-ux-queen-rearing-resources — Karty zasobów hodowlanych czytelne na każdym ekranie | E2E | views/queen-rearing/resources.spec.js | - |  |
| ui-ux-queen-rearing-resources — Formularz zasobu wygodny w dotyku | E2E | views/queen-rearing/resources.spec.js | - |  |
| ui-ux-settings — Sekcje ustawień responsywne | E2E | views/settings/settings.spec.js | - |  |
| ui-ux-settings — Przyciski usuwania zasobów wygodne w dotyku | E2E | views/settings/settings.spec.js | - |  |
| ui-ux-settings — Modal usunięcia konta na telefonie | E2E | views/settings/settings.spec.js | - |  |
| ui-ux-todo-view — Karty zadań wygodne w dotyku i dostępne z klawiatury | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm |  |
| ui-ux-todo-view — Układ zadań responsywny | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm |  |
| ui-ux-todo-view — Pasek podsumowania czytelny na wąskim ekranie | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm |  |
| ui-ux-todo-view — Wpisy informacyjne z tagu TODO | E2E + Elm | views/todo/todo.spec.js | frontend/tests/TodoTest.elm |  |
| uliki-weselne-sorting — Uliki weselne sorted by queen emergence date | E2E + Elm | views/mating/ulik-list.spec.js | frontend/tests/TrutowiskoTest.elm |  |
| url-routing — The application is built with Browser.application | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — URLs are parsed into routes | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — Path segments are typed | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — Internal links update the URL without a page reload | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — URL changes update the current route | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — Each page is rendered by its page module, selected through a Page union in Main | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| url-routing — Client-side routes are served on refresh and deep links | E2E + Elm | views/public/landing.spec.js, views/public/profile.spec.js, views/public/directory.spec.js, views/apiaries/apiary-nfc.spec.js | frontend/tests/RouteTest.elm |  |
| varroa-monitoring — Per-hive monitoring opt-in | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — One measurement method per commercial apiary | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Naturalny osyp measurement form | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Test pudrowy measurement form | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Measurement notes are the only data source | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Measurement form validation | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Conditional varroa subview in a commercial apiary | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Multi-hive chart with dates and results | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Chart date range filter | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Exponential trend and doubling time | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Three-to-four-week reference band | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Legend selects a single hive | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Skipped measurements are reported | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| varroa-monitoring — Accessible and localized monitoring view | E2E + Elm | views/commercial/varroa.spec.js, views/commercial/hive-detail.spec.js | frontend/tests/VarroaTest.elm |  |
| skutecznosc-leczenia-warrozy — Dwa pomiary warrozy (przed i po zabiegu) | E2E + Elm | views/commercial/varroa.spec.js | frontend/tests/VarroaTest.elm |  |
| skutecznosc-leczenia-warrozy — Ocena skuteczności leczenia | E2E + Elm | views/commercial/varroa.spec.js | frontend/tests/VarroaTest.elm |  |
| skutecznosc-leczenia-warrozy — Zabieg pomiędzy pomiarami | E2E + Elm | views/commercial/varroa.spec.js | frontend/tests/VarroaTest.elm |  |

## Znane luki

- NEW-11…NEW-20 (P1): Escape zamyka modale, operacje destrukcyjne per widok, paginacja z filtrem ulików, responsywność per widok, smoke PL/EN i motywu per widok, To-Do per źródło reguły, zachowanie kontekstu podwidoków hodowli, sanityzacja Markdown i cache mapy, granice Performance, kontynuacja po błędzie zapisu (wymaga decyzji o symulacji błędów w harnessie).
- NEW-01 (częściowo): aplikacja nie waliduje pustych nazw pasieczyska/ula/ulika (modal zamyka się i tworzy encję o pustej nazwie); scenariusz odrzucenia pustej nazwy wymaga zmiany funkcjonalnej. W `cross-cutting/form-validation.spec.js` pokryto wspólną regułę Anuluj-nie-zapisuje.
- NEW-08: brak ustawienia metody hodowli w aplikacji (specyfikacja `queen-rearing-methods` niezaimplementowana); scenariusz odłożony do zmiany funkcjonalnej.
- NEW-05 wymagał poprawki aplikacji: zimne linki `#hive/`/`#ulik/` nie przetrwały logowania (`PendingHive`/`PendingUlik` konsumowane przed zalogowaniem, brak gałęzi w `HashChanged`); poprawiono w `Update/Data.elm` przy okazji tej zmiany.
- Wymagania zaklasyfikowane jako `ręczne` nie mają pokrycia automatycznego z założenia (proces/reguły repo).
