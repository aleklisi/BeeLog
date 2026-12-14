# Notatki i pytania — podział testów E2E na widoki

## Decyzje (potwierdzone poleceniem użytkownika)

1. **Zakres polecenia:** dopisać nowy spec o podziale testów E2E na nowe kawałki odpowiadające widokom i sprawdzające scenariusze z OpenSpec oraz zaproponować dodatkowe scenariusze E2E.
2. **Produkt dokumentu:** wyłącznie zmiana OpenSpec (proposal/design/spec/tasks) — bez implementacji podziału w tym zadaniu.

## Decyzje zaproponowane przez agenta (wymagają późniejszej weryfikacji)

Zastępcze wybory agenta zgodnie z procedurą grill-me; każda jest odwracalna w obrębie swojej fazy i nie blokuje utworzenia zmiany, ale powinna zostać potwierdzona przed rozpoczęciem odpowiedniej fazy:

1. **Jednostka podziału = widok/podwidok, katalogi `e2e/views/<grupa>/`** zamiast płaskich plików w korzeniu `e2e/` (alternatywa: `e2e/<widok>.spec.js` obok istniejących). Uzasadnienie: docelowo ~30 plików; hodowla matek sama potrzebuje 7.
2. **Adnotacja Playwright `openspec` + macierz w `e2e/README.md`** zamiast wyłącznie komentarzy w plikach albo wyłącznie zewnętrznej tabeli. Adnotacja jest widoczna w raporcie Playwrighta; macierz domyka klasyfikację wymagań bez pokrycia E2E.
3. **Bez `projects` Playwright i bez `workers > 1` na start** — selekcja ścieżką przez istniejący `PLAYWRIGHT_ARGS`; równoległość dopiero po dowodzie izolacji `__E2E_STATE__`.
4. **Helpery przed podziałem i pilotaż na dwóch plikach** (małym i dużym), zamiast dzielenia wszystkich monolitów od razu.
5. **Nowe scenariusze dopiero po przeniesieniu widoku 1:1**, batchami P0 przy fazie widoku; tytuły istniejących testów bez zmian przy przenoszeniu, nowe tytuły po polsku bez numeracji.
6. **Nowa zdolność `e2e-test-organization`** zamiast delta MODIFIED do `testing-and-ci` w tej zmianie (jej wymaganie pozostaje nadrzędne). Jeśli właściciel woli jedną specyfikację testową, delta da się przenieść przed archiwizacją.
7. **Archiwizacja dopuszczalna po fazach 0–6**; P1 (faza 7), opcjonalna faza 8 i P2 odłożone jawnie, nie jako ukończone.

## Fakty ustalone z kodu (AI-resolvable)

- 18 plików `e2e/*.spec.js`, łącznie 5956 linii i ok. 106 testów; największe: `queen-rearing.spec.js` 1737 linii/16 testów, `mating-apiaries.spec.js` 842/13, `apiary-lists.spec.js` 537/12. Źródło: `wc -l e2e/*.spec.js`, zliczanie `test('`.
- Jednostki widoków istnieją w kodzie: 18 konstruktorów `ViewState` (`frontend/src/Types/Core.elm:230`) i 5 podwidoków QR (`QRSubViewList/Calendar/Analytics/Export/Availability`); moduły `frontend/src/Views/*.elm` (m.in. `QueenAvailability.elm`, `QueenRearingResources.elm`) odwzorowują je 1:1. Źródło: `Types/Core.elm`, `ls frontend/src/Views`.
- Identyczny blok `beforeEach` (tryb `__E2E__`, stub `accounts.google.com/gsi/client`, klik „Tylko niezbędne”) występuje w 11 plikach; 7 plików ustawia sesję we własnym zakresie. Źródło: przegląd nagłówków plików e2e, `grep -c beforeEach e2e/*.spec.js`.
- `e2e/form-validation.spec.js` (89 linii) zawiera wyłącznie 2 testy usuwania konta (linie 53 i 78) i zero testów walidacji formularzy; niedokończone zadania walidacji ma zmiana `comprehensive-test-scenarios/tasks.md` (zadania 5–9 niezamknięte, w tym walidacja nazw i liczników QR). Źródła: `e2e/form-validation.spec.js`, `openspec/changes/comprehensive-test-scenarios/tasks.md`.
- `e2e/responsive-layout.spec.js` to jeden test odwiedzający kolejno listę pasieczysk, Ustawienia, hodowlę matek i trutowiska, sprawdzający głównie brak poziomego overflow; specyfikacje `ui-ux-*` (14 plików) wymagają weryfikacji per widok. Źródła: `e2e/responsive-layout.spec.js`, `ls openspec/specs/ui-ux-*`.
- `e2e/todo.spec.js` ma 2 testy przy 57 scenariuszach w `openspec/specs/todo-view-issues-navigation/spec.md`; reguły są pokryte testami Elm (`frontend/tests/TodoTest.elm`), ale scenariusze nawigacji i stanów widoku To-Do nie mają odpowiedników E2E per źródło. Źródła: `e2e/todo.spec.js`, zliczenie `#### Scenario` w specu.
- W całym E2E nie ma testów klawisza Escape (`grep -rn Escape e2e/*.spec.js` — brak trafień); progi ustawień (`hatchingToMatingDays`) występują wyłącznie jako dane seed, nigdy zmieniane przez UI; metoda hodowli matek nie ma scenariusza E2E (jedyne „method” w `queen-rearing.spec.js` to metoda HTTP mocka Trello). Źródła: `grep` po `e2e/`.
- Selekcja per plik już działa przez Make: `make e2e_test PLAYWRIGHT_ARGS="e2e/cross-view-data-sync.spec.js"` jest używane w `openspec/changes/cross-view-data-sync/tasks.md`; `playwright.config.js` ma `testDir: './e2e'` i `workers: 1`, więc podkatalogi nie wymagają zmiany konfiguracji. Źródła: `Makefile:23-24`, `playwright.config.js:16-18`.
- `openspec/specs/` liczy ok. 50 specyfikacji i 828 scenariuszy; największe: `queen-rearing` 70, `todo-view-issues-navigation` 57, `apiary-public-page-and-directory` 55, `apiary-and-series-performance` 54, `mating-apiaries` 45. Źródło: zliczenie `#### Scenario` per plik specyfikacji.
- Aktywne zmiany bez żadnych scenariuszy E2E (plików scenariuszowych jeszcze nie ma): `akcje-ule-towarowe`, `allowed-emails-login-restriction`, `apiary-sharing-between-users`, `commercial-hive-breeding-evaluation`, `varroa-monitoring-chart`, `monitorowanie-warrozy-ule-towarowe`, `skutecznosc-leczenia-warrozy`, `hive-note-todo-tag`. Źródło: `ls openspec/changes/`, brak odpowiadających plików w `e2e/`.
- Tryb E2E omija prawdziwe Firestore (`window.__E2E__`, stan w `localStorage`), więc scenariusze reguł dostępu nie mogą być pokryte E2E — właściwym poziomem jest `make rules_test` (`scripts/firestore-rules-test.mjs`, emulator). Źródła: blok `beforeEach` w plikach e2e, `Makefile:26-27`, spec `firestore-access-control`.

## Obszary grill-me — ocena

- **Zachowanie produktu i przepływ użytkownika:** podział nie zmienia zachowania; ryzyko dotyczy wyłącznie testów (przeniesienie 1:1 + bramki per faza). Nowe scenariusze P0/P1 są dopisaniem brakującego pokrycia, nie zmianą produktu.
- **Model danych oraz Cloud Firestore:** bez zmian schematu i zapytań; helpery operują wyłącznie na istniejącym stanie `__E2E_STATE__`. NEW-24 (sharing) wymaga w seedzie drugiego `uid`, ale reguły nadal weryfikuje `rules_test`.
- **Uprawnienia i bezpieczeństwo:** E2E z fałszywym logowaniem nie dowodzi bezpieczeństwa; macierz musi klasyfikować wymagania dostępowe do `rules_test`. NEW-25 (allowlista) jest testowalny w E2E tylko w warstwie produkcyjnej aplikacji (odrzucenie sesji), nie regułach.
- **Przypadki brzegowe i stany błędów:** katalog NEW-01/02/06 dokłada walidację i stany puste; NEW-20 (błąd zapisu) wymaga decyzji o symulacji błędu w harnessie — jedyne miejsce, gdzie ograniczenie trybu E2E realnie blokuje scenariusz produktowy z `cross-view-data-sync`.
- **Offline, PWA, urządzenia mobilne i tryb ciemny:** offline nie jest celem tej zmiany (harness E2E działa lokalnie); mobile/dark są adresowane przez NEW-14/NEW-15 jako smoke per widok, z istniejącym mega-testem jako bazą helpera.
- **Wydajność oraz koszt odczytów i zapisów:** brak wpływu na produkcję. Koszt to czas suite'y: selekcja per widok skraca sprzężenie zwrotne mimo rosnącej liczby scenariuszy; `workers: 1` świadomie bez zmian na start.
- **Testy i kryteria akceptacji:** objęte wymaganiami specyfikacji tej zmiany, fazami i bramkami `make` w `tasks.md`; kryterium ukończenia podziału = macierz bez niejawnych luk P0.

## Otwarte pytania

Brak pytań blokujących **utworzenie** tej zmiany. Poniżej decyzje wymagające potwierdzenia właściciela przed fazami (właściciel: użytkownik):

1. **Potwierdzić układ katalogów `e2e/views/<grupa>/` + `cross-cutting/` + `helpers/`** (decyzja zastępcza 1)? Wpływ: wszystkie ścieżki w fazach 2–6, dokumentacja i przyzwyczajenia CI. **Blokuje fazę 0.1.**
2. **Mechanizm śledzalności: adnotacja `openspec` + macierz**, czy wystarcza sama macierz w `e2e/README.md`? Wpływ: objętość adnotacji w ~106+ testach i format raportu Playwrighta. **Blokuje fazę 1.**
3. **Cel `make e2e_view VIEW=<grupa>` i/lub projekty Playwright per widok**, czy wystarcza selekcja ścieżką przez `PLAYWRIGHT_ARGS`? Wpływ: `Makefile`, `playwright.config.js`, `README.md` (jeśli cel powstanie, README trzeba zaktualizować w tej samej pracy). Rekomendacja agenta: ścieżka na start, cel dopiero w fazie 8. **Blokuje fazę 8.**
4. **Nowa zdolność `e2e-test-organization` czy delta MODIFIED do `testing-and-ci`?** Wpływ: miejsce docelowe wymagań po archiwizacji. Agent wybrał nową zdolność, żeby nie dokładać kolejnej równoległej modyfikacji `testing-and-ci` obok `add-comprehensive-tests` i `comprehensive-test-scenarios`. **Blokuje archiwizację, nie fazy.**
5. **Zakres pierwszej partii po podziale: P0 razem z fazami widoków, czy najpierw czysty podział 1:1?** Rekomendacja: P0 per widok tuż po jego przeniesieniu (małe diffy, kompletny widok). Konsekwencja alternatywy: szybszy podział, ale dłuższy okres z lukami opisanymi tylko w macierzy. **Blokuje planowanie fazy 2.**
6. **Czy inwestować w symulację błędów zapisu w harnessie E2E** (mock odrzucający zapis ula/notatki), żeby zrealizować NEW-20 z `cross-view-data-sync`? Wpływ: zakres `helpers/session.js` i wiarygodność scenariuszy wycofania optymistycznego. Rekomendacja: odłożyć do P1 po podziale, razem z NEW-20. **Blokuje wyłącznie zadanie 7.6.**

## Pominięte obszary checklisty i uzasadnienie

- **Zachowanie produktu:** celowo bez zmian; jedyna zmiana obserwowalna z zewnątrz to nazwy plików testów.
- **Model danych/Firestore, uprawnienia:** brak zmian (jw.); jedyny ślad to klasyfikacja w macierzy kierująca wymagania dostępowe do `rules_test`.
- **Offline/PWA:** poza zakresem — harness E2E nie symuluje sieci; decyzja o zakresie scenariuszy offline wymagałaby osobnej zmiany. Tryb ciemny i mobile są natomiast w NEW-14/NEW-15.
- **Scenariusze P2 dla aktywnych zmian:** celowo odłożone do tamtych zmian (NEW-21…NEW-26), żeby ta zmiana nie blokowała ich implementacji ani nie dublowała ich zadań.

## Definition of done (Grill me)

- Każde wymaganie ma co najmniej jeden scenariusz `#### Scenario:` z WHEN/THEN/AND — tak (9 wymagań w delta specyfikacji).
- Brak sprzeczności z istniejącymi specyfikacjami — tak: `testing-and-ci` pozostaje nadrzędne i niezmienione; nakładki z `add-comprehensive-tests`/`comprehensive-test-scenarios` (walidacja, wylogowanie, trasy publiczne) są wprost nazwane w katalogu NEW-* i koordynowane w kolejce specyfikacji.
- Wszystkie pytania rozstrzygnięte albo jawnie oznaczone jako nieblokujące z właścicielem i wpływem — tak: pytania 1–6; żadne nie blokuje utworzenia zmiany, każde blokuje swoją fazę (zapisane powyżej).
- Każdy pominięty obszar checklisty ma uzasadnienie — tak (sekcja powyżej).
- `make test_openspec` przechodzi w trybie strict dla tej zmiany (`✓ change/split-e2e-tests-by-view`, 2026-12-11 po skróceniu pierwszego wymagania poniżej limitu długości). Uwaga: pełne `make test_openspec` kończy się wówczas błędem wyłącznie z powodu niezwiązanej, niepodlegającej tej zmianie zmiany `refactor-model-by-views` obecnej w worktree (brak SHALL w jej wymaganiu) — do naprawienia przez jej autora, nieblokujące tej zmiany.
- `#TO_REVIEW` jest zdjęty ze `spec.md` dopiero po spełnieniu powyższych warunków — świadomie go nie dodano, bo wymagania są testowalne i kompletne, a decyzje zastępcze wymagające potwierdzenia zapisano jawnie powyżej zamiast blokować specyfikację (precedens: `refactor-main-module-split`).
