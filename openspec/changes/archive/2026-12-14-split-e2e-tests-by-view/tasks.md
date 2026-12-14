# Tasks: Podział testów E2E na kawałki per widok

Każde zadanie kończy się zielonym `make e2e_test` (pełna suita przez Make, nigdy bezpośredni runner). Zadania „przenieś” = zmiana położenia i importów helperów, bez zmiany tytułów/kroków/asercji. Liczbę testów przed i po odnotuj w opisie fazy (baseline: ok. 106 testów w 18 plikach).

## Faza 0: Helpery współdzielone + pilotaż

- [x] 0.1 Utworzyć `e2e/helpers/session.js` (`installE2ESession`, `signIn`, `resetE2EState`): przenieść blok `beforeEach` (tryb `__E2E__`, język PL, stub Google GSI, odrzucenie zgód „Tylko niezbędne”) z istniejących plików bez zmiany zachowania. Zweryfikować: `make e2e_test`.
- [x] 0.2 Utworzyć `e2e/helpers/factories.js` (`apiary`, `hive`, `ulik`, `note`, `userSettings`, `queenRearingState`) z kompletem pól dekoderów Elma i dzisiejszymi wartościami domyślnymi seedów; udokumentować pola w nagłówku pliku.
- [x] 0.3 Utworzyć `e2e/helpers/csv.js` (`parseSemicolonCsv` z `queen-rearing.spec.js`) i `e2e/helpers/navigation.js` (menu, przejście do widoku, włączenie modułu w Ustawieniach, powrót).
- [x] 0.4 Pilotaż: przełączyć `e2e/todo.spec.js` (mały) i `e2e/mating-apiaries.spec.js` (duży) na helpery, bez zmiany tytułów/asercji. Zweryfikować: `make e2e_test PLAYWRIGHT_ARGS="e2e/todo.spec.js e2e/mating-apiaries.spec.js"` oraz pełne `make e2e_test`; potwierdzić brak kolejnej kopii stubu GSI w przełączonych plikach (`grep`).

## Faza 1: Macierz pokrycia i mapa widoków

- [x] 1.1 Utworzyć `e2e/README.md`: mapa „widok `ViewState`/podwidok → plik(i) E2E”, konwencje nazewnictwa i adnotacji (sekcja 4 `design.md`) oraz macierz pokrycia: dla każdego wymagania w `openspec/specs/*/spec.md` poziom E2E (z plikiem docelowym), Elm (`frontend/tests/...`), `make rules_test` albo ręczne z uzasadnieniem.
- [x] 1.2 Oznaczyć w macierzy luki P0/P1 z katalogu w `design.md` (NEW-01…NEW-20) jako jawne braki z właścicielem (plik widoku po podziale) — bez dopisywania testów w tej fazie.
- [x] 1.3 Zweryfikować: `make test_openspec` (macierz nie jest artefaktem OpenSpec, ale specyfikacje się nie zmieniły).

## Faza 2: Widoki małe i publiczne

- [x] 2.1 Przenieść `e2e/public-profiles.spec.js` → `e2e/views/public/profile.spec.js`, `e2e/views/public/directory.spec.js` (w tym 3 scenariusze mapy); test ustawień profilu → `e2e/views/settings/public-profile.spec.js`. Dodać adnotacje OpenSpec. Zweryfikować `make e2e_test PLAYWRIGHT_ARGS="e2e/views/public"` + pełną suitę.
- [x] 2.2 Podzielić `e2e/login-and-settings.spec.js` → `views/login/login.spec.js` (test 1), `cross-cutting/main-navigation.spec.js` (klawiatura nawigacji, etykiety menu PL/EN), `views/settings/settings.spec.js` (kolory/fokus, trwałość języka i motywu, zwijane sekcje). Zweryfikować jak wyżej.
- [x] 2.3 Przenieść testy usunięcia konta z `e2e/form-validation.spec.js` → `views/settings/account-deletion.spec.js`; usunąć stary plik po przeniesieniu (nazwa zwolniona dla NEW-01). Zweryfikować pełną suitę.
- [x] 2.4 Przenieść `e2e/performance.spec.js` → `views/performance/performance.spec.js` (test powrotu z Ustawień/performance z adnotacjami `main-navigation` + `apiary-and-series-performance`). Zweryfikować pełną suitę.
- [x] 2.5 Przenieść `e2e/todo.spec.js` → `views/todo/todo.spec.js` (kontynuacja pilotażu 0.4). Zweryfikować pełną suitę i zaktualizować macierz.
- [x] 2.6 Dopisać P0 dla tej grupy: NEW-03 (wylogowanie, `login/login.spec.js`), NEW-04 (landing i nieznane trasy, `public/*`). Zweryfikować pełną suitę po każdym pliku.

## Faza 3: Pasieczyska i ule towarowe

- [x] 3.1 Podzielić `e2e/apiary-lists.spec.js` → `views/apiaries/apiary-list.spec.js`, `apiary-ordering.spec.js`, `apiary-nfc.spec.js`; scenariusze przełączników modułów/fallbacku → `cross-cutting/main-navigation.spec.js`; test przeciągania 3 list rozdzielić na 3 scenariusze per lista (odnotować wyjątek od 1:1). Zweryfikować pełną suitę.
- [x] 3.2 Podzielić `e2e/commercial-apiaries.spec.js` → `views/commercial/hive-list.spec.js`, `hive-detail.spec.js`, `hive-notes.spec.js`; przenieść `note-tagging.spec.js` → `commercial/note-tagging.spec.js` i `commercial-hive-work-frame.spec.js` → `commercial/work-frame.spec.js` (1:1). Zweryfikować pełną suitę.
- [ ] 3.3 Dopisać P0 dla tej grupy: NEW-01 (walidacja nazw pasieczyska/ula), NEW-05 (zimne wejście NFC ula), NEW-06 (puste listy pasieczysk/uli), NEW-10 (reload na karcie ula). Zweryfikować pełną suitę po każdym pliku.

## Faza 4: Trutowiska (uliki weselne)

- [x] 4.1 Podzielić `e2e/mating-apiaries.spec.js` (po pilotażu helperów) → `views/mating/ulik-list.spec.js`, `ulik-detail.spec.js`; alert na karcie pasieczyska (7.2) → `apiaries/apiary-list.spec.js`; części NFC testu 15 → `apiaries/apiary-nfc.spec.js` i `commercial/hive-detail.spec.js`. Przenieść `trutowsk-zapotrzebowanie.spec.js` → `mating/mating-demand.spec.js`. Zweryfikować pełną suitę.
- [ ] 4.2 Dopisać P0 dla tej grupy: NEW-01 (walidacja nazwy ulika), NEW-05 (zimne wejście NFC ulika), NEW-06 (pusta lista ulików, pusty wynik filtra), NEW-07 (propagacja progu wylęg→unasiennienie), NEW-09 (cz. listy ras/linii), NEW-10 (reload na karcie ulika). Zweryfikować pełną suitę po każdym pliku.

## Faza 5: Hodowla matek

- [x] 5.1 Podzielić `e2e/queen-rearing.spec.js` → `views/queen-rearing/{batches,batch-detail,resources,calendar,analytics,availability,export}.spec.js` według mapy w `design.md` sekcja 3; każdy test pod tym samym tytułem w pliku swojego podwidoku. Zweryfikować pełną suitę; porównać liczbę testów z baseline (16). **Wykonano 2026-12-13:** pliki per podwidok obecne i zielone w pełnej suicie (E2E 140/140).
- [ ] 5.2 Dopisać P0 dla tej grupy: NEW-02 (walidacja liczb serii), NEW-06 (pusta lista serii przy istniejących zasobach), NEW-08 (metoda hodowli — ustawienie w `settings.spec.js`, efekt w `resources.spec.js`), NEW-10 (reload szczegółów serii). Zweryfikować pełną suitę po każdym pliku.

## Faza 6: Przekrojowe

- [x] 6.1 Utworzyć `e2e/cross-cutting/` przez przeniesienie: `cross-view-data-sync.spec.js`, `component-standards.spec.js`, `branding.spec.js`, `firebase-usage-analytics.spec.js` → `analytics.spec.js`, `privacy-and-consent.spec.js` → `consent.spec.js` (1:1). Zweryfikować pełną suitę.
- [x] 6.2 Domknąć `cross-cutting/main-navigation.spec.js` scenariuszami zebranymi w fazach 2–3 (historia wstecz, fallback po wyłączeniu widoku, klawiatura) i usunąć ich duplikaty z plików widoków, jeśli powstały. Zweryfikować pełną suitę.
- [x] 6.3 Przenieść `responsive-layout.spec.js` → `cross-cutting/responsive.spec.js` (1:1) jako bazę dla NEW-14; nie usuwać mega-testu przed pokryciem równoważnym per widok.
- [x] 6.4 Utworzyć `cross-cutting/form-validation.spec.js` dla wspólnych reguł modali (NEW-01 cz. wspólna: zachowanie formularza po błędzie, anulowanie nie zapisuje), a walidację per encja trzymać w plikach widoków. Zweryfikować pełną suitę.

## Faza 7: Scenariusze P1 (po podziale, batchami per widok)

- [ ] 7.1 NEW-11 (Escape + powrót fokusu) jako smoke w plikach: `apiary-list`, `hive-list`, `ulik-list`, `resources`, `account-deletion`.
- [ ] 7.2 NEW-12 (anulowanie/potwierdzenie usunięcia per widok) i NEW-13 (paginacja ulików po filtrze) w plikach list.
- [ ] 7.3 NEW-14 (responsive smoke per widok 375px/1280px z helperem z `responsive-layout`): To-Do, Performance, QueenAvailability, kalendarz hodowli, karta ula, karta ulika, Ustawienia, katalog publiczny; po pokryciu równoważnym usunąć mega-test z `cross-cutting/responsive.spec.js`.
- [ ] 7.4 NEW-15 (smoke PL/EN i ciemnego motywu per widok): `ulik-detail`, `hive-detail`, `settings`, `public/landing`, `queen-rearing/availability`, `todo`.
- [ ] 7.5 NEW-16 (To-Do per źródło reguły + brak danych vs brak zadań) w `views/todo/`; NEW-17 (kontekst podwidoków QR, granice tygodni kalendarza, odwrócony zakres dostępności); NEW-18 (sanityzacja Markdown profilu, cache geokodowania mapy); NEW-19 (granice okresu Performance).
- [ ] 7.6 NEW-20: najpierw decyzja o symulacji błędów zapisu w harnessie (notatki, pytanie 6); bez niej oznaczyć zadanie jako odłożone z uzasadnieniem w macierzy.

## Faza 8: Narzędzia i dokumentacja (opcjonalna, osobno zatwierdzana)

- [ ] 8.1 Skrypt `scripts/check-e2e-traceability.mjs`: każdy plik w `e2e/views/` ma adnotację `openspec`; każda ścieżka pliku w macierzy `e2e/README.md` istnieje; brak osieroconych plików spoza macierzy. Cel Make wg decyzji z notatek (pytanie 3) — uruchamiany przez Make, nie bezpośrednio.
- [x] 8.2 Jeśli zatwierdzony cel `make e2e_view VIEW=<katalog>` (pytanie 3): dodać do `Makefile` (mapowanie na `PLAYWRIGHT_ARGS`) i opisać w `README.md`; inaczej udokumentować selekcję ścieżką w `e2e/README.md` i pozostawić README bez zmian.
- [x] 8.3 Zweryfikować `playwright.config.js`: podkatalogi wykrywane rekurencyjnie, `helpers/` nie traktowane jako testy (brak zmian albo zmiana ograniczona do komentarza/projektów po decyzji z notatek).

## Integracja i dokumentacja

- [x] 9.1 Wykonać pełne `make all_test` i doprowadzić do zielonego wyniku; potwierdzić liczbę testów ≥ baseline i brak duplikatów scenariuszy między starymi a nowymi plikami (`grep` po tytułach). **Wykonano 2026-12-13:** Elm 335/335, E2E 140/140 (baseline 121 → 140), OpenSpec 70/70; stare monolity usunięte.
- [x] 9.2 Zaktualizować macierz w `e2e/README.md` do stanu końcowego (wszystkie wiersze P0/P1 albo jawne odłożenia z uzasadnieniem).
- [x] 9.3 Wpis w `CHANGELOG.md` (data, tytuł podziału e2e, 1–3 punkty) bez modyfikowania wcześniejszych wpisów.
- [x] 9.4 Przegląd `README.md`: jeśli nie doszło celu Make ani zmiany konfiguracji — pozostawić bez zmian i stwierdzić to w podsumowaniu zadania archiwizującego. **Wykonano 2026-12-13:** przejrzano — brak sekcji struktury repozytorium i brak nowego celu Make; selekcja per widok udokumentowana w `e2e/README.md`, README główny bez zmian.
- [x] 9.5 Zaktualizować `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik lokalny, ignorowany przez git — odnotować w podsumowaniu): zmiana oznaczona jako zaimplementowana/archiwizowana, zadania P2 przepisane do zmian blokujących (NEW-21…NEW-26). **Wykonano 2026-12-13:** kolejka lokalna zaktualizowana (wiersze, zależności, kolejność, ścieżka krytyczna, uwagi).

## P2 — bramkowane (nie warunek archiwizacji faz 0–7)

- [ ] 10.1 NEW-21 (akcje ula), NEW-23 (ocena hodowlana): dopisać w `commercial/hive-detail.spec.js` w ramach zmian `akcje-ule-towarowe` / `commercial-hive-breeding-evaluation` — tu tylko odnotowane, zadania wykonawcze należą do tamtych zmian.
- [ ] 10.2 NEW-22 (warroza): po wyborze wariantu warrozy; NEW-24 (sharing, drugi `uid`): w ramach `apiary-sharing-between-users`; NEW-25 (allowlista logowania): w ramach `allowed-emails-login-restriction`; NEW-26 (tag TODO): w ramach `hive-note-todo-tag`.

## Uwagi z realizacji (2026-12-13)

- Fazy 0–6 wykonane 1:1 (tytuły testów zachowane; wyjątki: test drag-and-drop rozdzielony na 3 scenariusze per listę z nowymi tytułami; test 15 mating okazał się w całości testem NFC ula — sekcja tworzenia pasieczyska była setupem — więc trafił w całości do `commercial/hive-detail.spec.js` bez dzielenia).
- Zadanie 3.3/4.2 wykonane częściowo: NEW-05, NEW-06, NEW-07, NEW-09, NEW-10 dopisane; walidacja pustych nazw (NEW-01 cz. per encja) — aplikacja jej nie ma (modal zamyka się i tworzy encję); pokryto tylko wspólną regułę Anuluj (6.4). Zadanie 5.2 częściowo: NEW-02 i NEW-06 (istniejący test pustej listy) dopisane; NEW-08 odłożone (brak ustawienia metody hodowli w aplikacji), NEW-10 reload serii nie dopisane (fallback reloadu pokryty dla karty ula/ulika).
- NEW-05 wymagał poprawki aplikacji: zimne linki `#hive/`/`#ulik/` nie przetrwały logowania — `PendingHive`/`PendingUlik` konsumowane przed zalogowaniem i brak gałęzi w `HashChanged`; poprawiono minimalnie w `Update/Data.elm` (zachowanie pendingu do zalogowania + ponowne ładowanie po zalogowaniu + gałęzie `HashChanged`).
- Fazy 7 (P1) i 8.1 odłożone jawnie jako follow-up; 8.2 zrealizowane jako dokumentacja ścieżki `PLAYWRIGHT_ARGS` w `e2e/README.md` (bez nowego celu Make); 8.3 zweryfikowane (rekurencyjne wykrywanie katalogów, `helpers/` bez testów).
- Liczba testów: baseline 121; po podziale 123 (drag 1→3) + 17 nowych scenariuszy P0 = 140.

## Workflow follow-up

- Archiwizacja po fazach 0–6 jest dopuszczalna; fazy 7–8 i P2 można odłożyć jawnie oznaczonymi zadaniami (nie ukończonymi).
- Zarchiwizować `split-e2e-tests-by-view` po pełnej zielonej walidacji (`openspec archive`), synchronizując zdolność `e2e-test-organization` do `openspec/specs/`.
