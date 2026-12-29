# Changelog

## [2026-12-29] Układ przycisku pogodowego w szybkich notatkach

- Przycisk „Dodaj pogodę” należy do tej samej grupy układu flex co pozostałe szybkie akcje ula i zawija się razem z nimi.

## [2026-12-29] Naprawa walidacji OpenSpec strict

- Zastąpiono placeholder celu specyfikacji `quick-notes-accumulate` opisem jej istniejącego zakresu.

## [2026-12-29] Oddzielne roczne sumy karmienia

- Sumy karmienia przypisują wpisy do roku wynikającego z daty podania, więc syrop z poprzedniego roku nie zwiększa bieżącego zakarmienia.

## [2026-12-29] Przycisk „Dodaj pogodę” wygląda jak pozostałe szybkie notatki

- Zmieniono styl przycisku pogody na `Ui.actionButton Ui.Primary` z tymi samymi wymiarami i czcionką co pozostałe przyciski w sekcji „Szybka notatka”.

## [2026-12-29] Zachowanie szkicu po zakończeniu dyktowania

- Zakończenie dyktowania pozostawia treść i tagi w szkicu; notatka zapisuje się dopiero po kliknięciu „Zapisz Notatkę”.
- Dodano testy regresyjne Elm i E2E oraz doprecyzowano README i lokalną kolejkę OpenSpec.

## [2026-12-29] Dodanie metadanych PWA do strony startowej

- Dodano link do manifestu Web App oraz kolor motywu zgodny z manifestem.

## [2026-12-29] Grupowe akcje pasieki towarowej

- Dodano OpenSpec dla grupowego karmienia, leczenia, pobrania pyłku, Zsypańca, odkładu bez matki, ścinania mateczników i miodobrania z wyborem uli oraz wynikami per ul.

## [2026-12-29] Odrzucenie i archiwizacja `hive-note-photos`

- Zmiana odrzucona przez właściciela: Cloud Storage for Firebase wymaga planu Blaze, niedostępnego na darmowym planie Spark; specyfikacja pozostaje odrzucona, delta nie została zsynchronizowana do głównego specu.
- Zarchiwizowano do `openspec/changes/archive/2026-12-29-hive-note-photos/` bez synchronizacji speców; zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-29] Synchronizacja i archiwizacja `weather-context-for-inspections`

- Zsynchronizowano deltę do głównego specu `openspec/specs/weather-context-for-inspections/spec.md` (4 wymagania ADDED); `openspec validate --specs` 84/84 PASS.
- Zarchiwizowano zmianę do `openspec/changes/archive/2026-12-29-weather-context-for-inspections/`; zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany) oraz link specyfikacji w `README.md`.

## [2026-12-29] Nazwa miejscowości w kontekście pogodowym

- Dodano nazwę miejscowości (miasta) do wiersza pogodowego, np. `[POGODA] Kraków: 19.4°C, wiatr 11 km/h, opady 0.0 mm` / `[WEATHER] ...`; pochodzi ona z adresu w profilu publicznym lub odpowiedzi Nominatim (`addressdetails=1`) i jest cache'owana w `beelog_geocode_cache_v1`.
- Rozszerzono testy JS/Elm/E2E i politykę prywatności oraz zaktualizowano `README.md`, specyfikację i kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-29] Implementacja `feeding-and-wintering` (karmienie i zimowla)

- Dodano moduł `Feeding.Record` z typami, parserami/formatterami notatek `[BeeLog karmienie v1]` i `[BeeLog zimowla v1]`, agregacją `feedingTotals`/`feedingTotalsPerHive`/`latestWinteringForSeason`/`winteringCounts`, eksportem CSV z BOM oraz walidacją pól formularzy.
- Dodano `Update/Feeding` (pola formularza, obsługa zapisów, eksport CSV, ładowanie notatek), `Views/FeedingWintering` (karta szczegółów ula z formularzami, statystyką, historią i oznaczaniem nieaktywności) oraz `Views/FeedingWinteringApiary` (widok pasieczny).
- Dodano flagę konfiguracyjną `enableFeedingWintering` (domyślnie `false`) do `UserSettings`, `ConfigModel`, dekodera, `Data.elm`, `ModelSync.elm`, portu JS i `Main.elm`; karta `FeedingWinteringTab` oraz zakładka pasieczna widoczne tylko gdy flaga włączona.
- Dodano przełącznik `Włącz karmienie i zimowłę` w Ustawienia → Pasieki Towarowe (nad poławianiem pyłku) z komunikatem `ToggleEnableFeedingWintering` i tłumaczeniami PL/EN.
- Dodano `tests/FeedingRecordTest.elm` oraz E2E `e2e/views/commercial/feeding-wintering.spec.js` (7 scenariuszy: zapis karmienia, odrzucenie nieprawidłowej ilości, zimowla ze strata_zimowa i podpowiedź nieaktywności, zapis zimowli, ignorowanie luźnej notatki z tagiem `karmienie`, podsumowanie pasieki, eksport CSV).
- Fix: `validateWintering` nie odrzuca już pustego sezonu (sezon domyślany wyliczany z daty wpisu); wszystkie 676 testów Elm Passing.
- Wszystkie testy `make all_test` (elm_test, e2e_test, test_js) PASS; `openspec validate --all` 87/88 (przed-existing failure `quick-notes-accumulate`, niezwiązane).

## [2026-12-29] Implementacja `weather-context-for-inspections` (kontekst pogodowy)

- Dodano opcjonalny przycisk „Dodaj pogodę” w formularzu notatki ula i pomiaru warrozy; pobiera on na żądanie temperaturę, wiatr i opady z Open-Meteo na podstawie adresu z profilu publicznego i współdzielonego cache geokodowania (`beelog_geocode_cache_v1`), zapisuje wyniki w `localStorage` (`beelog_weather_cache_v1`; TTL 30 min / 30 dni) i wstawia edytowalny wiersz `[POGODA]`/`[WEATHER]` bez duplikowania.
- Dodano nieblokujące komunikaty błędów/offline (timeout 8 s), podpowiedź i nieaktywny przycisk przy braku adresu, wpis w polityce prywatności oraz `https://api.open-meteo.com` w CSP `connect-src`; `weather.mjs` jest ładowany leniwie.
- Dodano testy JS (parser, URL, cache/TTL, geokodowanie, błędy), Elm (16 testów formatowania, dekodowania, stanów i polityki prywatności) oraz E2E (mock `page.route`, 500, offline, brak adresu, warroza); `make all_test` PASS. Przejrzano `README.md` i zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-29] Archiwizacja `offline-pwa-mode` (PWA i offline)

- Zsynchronizowano spec deltę do `openspec/specs/offline-pwa-mode/spec.md` i zamieszczono zmianę w `openspec/changes/archive/2026-12-29-offline-pwa-mode`.
- Rozstrzygnięto pytania Grill me (strategia SW: własny generator; wylogowanie: zawsze próba czyszczenia z fallbackiem) i zaktualizowano notatki oraz statusy decyzji w propozycji.
- Zaktualizowano lokalną, gitignorowaną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` i link w `README.md` do specyfikacji głównej; `make test_openspec` PASS (89/89 przed archiwizacją; 88/88 po archiwizacji).

## [2026-12-29] Stabilizacja testu E2E progów warrozy w ustawieniach

- W `openThresholdSettings` w [e2e/views/settings/settings.spec.js](e2e/views/settings/settings.spec.js) dodano oczekiwanie na zastosowanie stanu `enableVarroaMonitoring` (sprawdzenie `varroa-monitoring-toggle` i aktywności `varroa-thresholds-save`) przed otwarciem tabeli progów, eliminując wyścig z `UserSettingsReceived` (który resetował `varroaThresholdTablesExpanded` do `[]`).
- Przejrzano `README.md` — bez zmian (wyłącznie poprawka synchronizacji w teście E2E).

## [2026-12-29] Odrzucenie propozycji OpenSpec `hive-note-photos`

- Oznaczono propozycję `openspec/changes/hive-note-photos/` jako odrzuconą i nie realizowaną (Cloud Storage for Firebase wymaga planu Blaze; brak implementacji w kodzie aplikacji).
- Przejrzano `README.md` — bez zmian (nie zawierał odniesień do `hive-note-photos`).

## [2026-12-29] Propozycja OpenSpec `critical-todo-notifications-gha` (Spark + GitHub Actions + FCM)

- Utworzono propozycję OpenSpec `openspec/changes/critical-todo-notifications-gha/` dla 100% darmowych dziennych powiadomień o krytycznych zadaniach To-Do (plan Spark, harmonogram GitHub Actions, FCM Web Push, opcjonalny e-mail, deduplikacja `lastNotifiedDate`, prywatne reguły Firestore i notatki Grill me).
- Zaktualizowano lokalną, gitignorowaną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; przejrzano `README.md` (bez zmian — wyłącznie artefakty planistyczne).

## [2026-12-29] Nowe propozycje OpenSpec (PWA, karmienie/zimowla, pogoda, zdjęcia)

- Utworzono cztery nowe propozycje OpenSpec (`proposal.md`, `design.md`, `tasks.md`, `specs/*/spec.md` ze statusem `#TO_REVIEW` oraz notatkami Grill me): `offline-pwa-mode`, `feeding-and-wintering`, `weather-context-for-inspections` oraz `hive-note-photos` (z wyraźną uwagą o wymogu planu Blaze dla Cloud Storage).
- Zaktualizowano lokalną, gitignorowaną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; przejrzano `README.md` (bez zmian, ponieważ to wyłącznie artefakty planistyczne).

## [2026-12-29] Implementacja `lighthouse-v3-mobile-performance` (bez audytu na dev)

- Rozdzielono `src/firebase.js` na `src/firebaseCore.js`, `src/firebaseAuth.js` (`initializeAuth` bez `browserPopupRedirectResolver` i `signInWithPopup`), `src/firebaseFirestore.js` i `src/firebaseAnalytics.js`, dodano `firebase-core` w `vite.config.mjs` oraz przeniesiono `mapHiveDoc` do `frontend/src/js/hiveMapper.mjs`, usuwając Firestore i Analytics z entry/auth i `modulepreload`.
- Dodano bramkę `authResolved` z placeholderem na prywatnych trasach (`Main.elm`, `Types/Core.elm`, `Update/Auth.elm`, `Update/Data.elm`), warunkowe ładowanie GSI z timeoutem/fallbackiem w `auth.mjs`, zachowywanie prywatnej trasy i ładowanie danych zależne od widoku (`Navigation.elm`), odroczenie Firebase Analytics do `requestIdleCallback` z kolejką zdarzeń oraz poprawiono wyścigi E2E w `auth.mjs`/`settings.mjs`/`index.js`.
- Dodano generator manifestu ARD (`scripts/generate-ard-manifest.mjs`) dla `build`/`build:dev`/`build:prod`, usunięto statyczne `public/ai-catalog.json` i `public/.well-known/ai-catalog.json`, usunięto nieużywany `preconnect` do `firestore.googleapis.com` oraz dodano testy (`LighthouseV3Test.elm`, `ardManifest.test.mjs`, `bundleSplit.test.mjs`, `lighthouse-v3-mobile.spec.js`); `make all_test` (638 Elm, 260 E2E, 83 OpenSpec, 12 JS) i `make build-dev` PASS. Zadanie 6.3 (`make deploy-dev` + audyt Lighthouse 13.5.0 mobile) pozostaje do wykonania.

## [2026-12-29] OpenSpec `lighthouse-v3-mobile-performance`

- Utworzono propozycję, projekt, zadania, specyfikację i notatki Grill me dla optymalizacji mobilnej `/panel/ustawienia` na podstawie raportu `lighthouse performence mobiel v3.pdf` (bramka auth, Firebase bez auth iframe, route-aware dane, analytics po idle, lazy Firebase, manifest ARD).
- Zaktualizowano lokalną, gitignorowaną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `README.md` przejrzano i nie wymagał zmian (brak zmian w działaniu aplikacji na tym etapie).

## [2026-12-28] Stabilizacja niezależnych stanów komór ulików weselnych

- Synchronizacja modelu ulików nie nadpisuje już stanu aktywnej komory nieaktualnymi polami najwyższego poziomu; zmiany datowe są oceniane per komora, a wybór zakładki komory odzwierciedla jej stan w polach ulika.
- Dodano testy Elm pokrywające przełączanie komory i zachowanie jej stanu podczas synchronizacji.

## [2026-12-28] Naprawa wyścigu `__E2E_AUTH_SEEN__` w teście allowlisty

- W `deliverAccessDecision` w [frontend/src/js/auth.mjs](frontend/src/js/auth.mjs) ustawiono `window.__E2E_AUTH_SEEN__ = true` natychmiast po dopuszczeniu użytkownika w trybie E2E (`result.status === 'allowed'`), eliminując wyścig z leniwym ładowaniem `settings.mjs`.

## [2026-12-28] Stabilizacja testu E2E warrozy po przeładowaniu strony

- W [e2e/views/commercial/varroa.spec.js](e2e/views/commercial/varroa.spec.js) dodano oczekiwanie na widoczność zakładki `hive-detail-tab-varroa` po `page.reload()` przed kliknięciem `hive-detail-tab-settings`, eliminując wyścig z leniwym ładowaniem modułu `settings.mjs`.

## [2026-12-28] Implementacja `lighthouse-v2-audit-fixes`

- Zaktualizowano [public/llms.txt](public/llms.txt) o linki Markdown oraz dodano [public/.well-known/ai-catalog.json](public/.well-known/ai-catalog.json) dla audytu Agentic Browsing.
- Przeniesiono ładowanie `https://accounts.google.com/gsi/client` z [frontend/index.html](frontend/index.html) do warunkowego ładowania w [frontend/src/js/auth.mjs](frontend/src/js/auth.mjs) (tylko dla niezalogowanego użytkownika z `#google-signin-button`) oraz zaktualizowano `<link rel="preconnect">` na aktywne domeny Firebase/Firestore.
- Wprowadzono leniwe ładowanie modułów portów w [frontend/src/index.js](frontend/src/index.js) oraz odroczono pobieranie tablic/list Trello (`api.trello.com`) w [frontend/src/Update/Data.elm](frontend/src/Update/Data.elm) i [frontend/src/Update/Settings.elm](frontend/src/Update/Settings.elm) do otwarcia zakładki Hodowli matek w Ustawieniach.

## [2026-12-28] OpenSpec `lighthouse-v2-audit-fixes`

- Przeanalizowano raporty `lighthouse report desktop v2.pdf` oraz `lighthouse rpeort v2 mobile.pdf` i utworzono propozycję, specyfikację (`#TO_REVIEW`), projekt techniczny, listę zadań oraz notatki Grill me w `openspec/changes/lighthouse-v2-audit-fixes/`.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-28] Implementacja `lighthouse-audit-fixes`

- Dodano nagłówki cache (`/assets/**` immutable) oraz bezpieczeństwa (`COOP`, `X-Frame-Options`, `Content-Security-Policy`) w `firebase.json`, włączono `build.sourcemap: true` w `vite.config.mjs` oraz utworzono statyczne manifesty `public/robots.txt`, `public/llms.txt` i `public/ai-catalog.json`.
- Opakowano widok strony w `<main id="main-content">` w `frontend/src/Main.elm`, dodano `<meta name="description">`, podpowiedzi `<link rel="preconnect">`, `min-height: 44px` na `#google-signin-button`, jawne `width`/`height` dla miniatur `<img>` oraz leniwe ładowanie Leaflet w `frontend/src/js/apiaryMap.mjs`.

## [2026-12-28] OpenSpec `lighthouse-audit-fixes`

- Przygotowano propozycję, specyfikację (`#TO_REVIEW`), projekt techniczny, listę zadań oraz notatki Grill me dla naprawy problemów z raportu `lighthouse report.pdf` (`openspec/changes/lighthouse-audit-fixes/`).
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` i zweryfikowano `make test_openspec` (81/81 passed).

## [2026-12-21] Aktualizacja strony „O projekcie”

- Odświeżono polski i angielski opis BeeLog oraz listę dostępnych funkcji, uwzględniając bieżące narzędzia pasieczne, analizę i katalog publiczny.

## [2026-12-21] Usuń zbędne wymagane variables dev w workflow

- Workflow deployu dev korzysta z istniejących fallbacków Firebase i Google Client ID, więc nie wymaga konfiguracji repo variables.

## [2026-12-21] Automatyczny deploy Firebase dev

- Po pushu na `main` workflow wdraża aplikację do Firebase Hosting projektu dev; pull requesty otrzymują preview tego projektu.
- Usunięto poprzedni workflow deploy-dev, który uruchamiał osobne wdrożenie.

## [2026-12-20] Grupowanie zadań po pasieczyskach

- Dodano przełącznik grupowania zadań do zrobienia po pasieczyskach; zadania wychowu matek trafiają do osobnej grupy, a dotychczasowe sekcje terminów pozostają zachowane.

## [2026-12-20] Ujednolicenie nagłówka i sekcji hodowli matek

- Wyrównano nagłówek widoku wydajności do wspólnego układu z przyciskiem powrotu obok tytułu, ujednolicono jego zakładki i przeniesiono przycisk tworzenia serii bezpośrednio pod zakładki hodowli matek.

## [2026-12-20] Spójna zmiana kolejności uli towarowych

- Usunięto uchwyt z sześcioma kropkami z kart uli towarowych; cała karta przeciąga się tak jak karta pasieczyska. Zachowano reorder klawiaturą strzałkami, widoczny fokus, otwieranie szczegółów i usuwanie.
- Zaktualizowano OpenSpec `ui-visual-consistency` i `ui-ux-commercial-hive-list`, README i lokalną kolejkę. Testy: `make elm_test` (626/626), `make e2e_test` (254/254), `make test_openspec` (81/81).

## [2026-12-20] Audyt UI/UX wszystkich widoków OpenSpec

- Porównano 14 istniejących speców UI/UX z 37 modułami widoków i README; dodano macierz braków pokrycia dla list, kart, ustawień, podwidoków, stanów błędów/pustych danych oraz dostępności.
- Doprecyzowano zakres change, notatki Grill me, zadania i lokalną kolejkę implementacji. README przejrzano; nie wymagał aktualizacji, bo nie zmieniono zachowania aplikacji ani konfiguracji.

## [2026-12-20] Archiwizacja niezaimplementowanych change OpenSpec

- `comprehensive-test-scenarios` i `database-schema-optimization-and-load-testing` nie są implementowane, więc oba change zarchiwizowano w `openspec/changes/archive/` (dla schematu DB bez synchronizacji speców, które pozostają w archiwum). Zaktualizowano `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik kolejki jest w `.gitignore` i zmieniony tylko lokalnie).

## [2026-12-20] Aktualizacja testów ustawień trutowiska

- Dostosowano testy E2E do ustawień trutowiska bez listy ulików i zmiany ich nazw; sprawdzenie komór pozostawiono na widoku listy.

## [2026-12-20] Usunięcie podglądu ulików z ustawień trutowiska

- Zakładka „Ustawienia” trutowiska pokazuje teraz tylko ustawienia pasieczyska; podgląd ulików pozostaje w zakładce „Ule”. Zaktualizowano testy Elm dla widoku z ulikami i pustego stanu.

## [2026-12-20] Jawna reguła listowania współdzielonych pasieczysk

- Rozdzielono reguły Firestore `get` i `list`; reguła `list` bezpośrednio dopasowuje e-mail z tokena do `memberEmails`, aby zapytania `array-contains` mogły zostać autoryzowane.

## [2026-12-20] Uproszczenie zapytania współdzielonych pasieczysk w analizach

- Szczegóły do widoków analitycznych pobierają współdzielone pasieczyska jednym zapytaniem `array-contains`, a rozdzielają typy pasieczysk po stronie klienta.

## [2026-12-20] Zapytania współdzielonych pasieczysk z e-mailem tokena

- Zapytania listy współdzielonych pasieczysk używają teraz e-maila z tokena Firebase, zgodnego z wartością sprawdzaną przez reguły; log błędu zawiera też ID projektu i informację o zgodności e-maili.

## [2026-12-20] Odczyt listy współdzielonych trutowisk

- Reguła odczytu pasieczysk sprawdza członkostwo przez `memberEmails.hasAny([email])`, zgodnie z filtrem Firestore `array-contains` używanym do pobrania współdzielonych trutowisk.

## [2026-12-20] Diagnostyka błędów ładowania współdzielonych pasieczysk

- Błędy ładowania szczegółów pasieczysk zapisują teraz w konsoli etap operacji, kod Firebase i ID pasieczyska, aby wskazać odrzucany odczyt.

## [2026-12-20] Dane współdzielonych pasieczysk w Zadaniach i Wydajności

- Widoki „Zadania do zrobienia” i „Wydajność” uwzględniają współdzielone pasieczyska; reguły odczytu uli i notatek stosują tę samą kontrolę członkostwa co dokument pasieczyska, więc współpracownik dodany przez `memberEmails` nie traci dostępu do zawartości.

## [2026-12-20] Współdzielenie pasieczy między użytkownikami (apiary-sharing-between-users)

- Wdrożono współdzielenie pasieczy między użytkownikami: pole `memberEmails` i `memberRoles` na dokumencie pasieczyska, role owner/editor/viewer, reguły Firestore z jednym `get()` na operację, odkrywanie pasieczysk przez dwa zapytania `array-contains` (trutowiska/towarowe) z indeksem złożonym, sekcja „Udostępnij pasieczysko” w ustawieniach (dodawanie, zmiana roli, usuwanie dla właściciela; własna rola i opuszczenie dla współpracownika), czyszczenie przy usuwaniu konta.
- Zaktualizowano `openspec/specs/firestore-access-control/spec.md`: Purpose i wymagania odzwierciedlają obsługę współpracowników.
- Testy: `make elm_test` 637/637, `make rules_test` passed, `make e2e_test` apiary 16/16 (w tym 4 nowe testy sharing), `make test_openspec` 84/84.

## [2026-12-19] Osobne zapytania i listy dla udostępnionych trutowisk i pasieczysk towarowych

- Zaimplementowano osobne zapytania Firestore dla udostępnionych trutowisk (`apiaryType == "trutowisko"`) i udostępnionych pasieczysk towarowych (`apiaryType == "towarowe"`), każde z filtrem `array-contains` po `memberEmails` i `apiaryType`; dodano złożony indeks na `(memberEmails, array-contains) + (apiaryType, ascending)` w `firestore.indexes.json`.
- Udostępnione trutowiska i pasieczyska towarowe renderowane na osobnych listach pod własnymi nagłówkami („Trutowiska udostępnione” i „Pasieczyska towarowe udostępnione”) z własnymi empty-state i plakietkami roli (`editor`/`viewer`); dodano pole `role` do modelu `Apiary`.
- Zaktualizowano artefakty OpenSpec `apiary-sharing-between-users` (proposal, design, spec, tasks, notes) oraz lokalną kolejkę speców.

## [2026-12-20] Synchronizacja i archiwizacja commercial-hive-harvest-statistics

- Zsynchronizowano deltę `commercial-hive-harvest-statistics` do nowego głównego specu `openspec/specs/commercial-apiary-harvest-statistics/spec.md` (8 wymagań dodanych, `openspec validate --specs` 77/77).
- Zarchiwizowano change do `openspec/changes/archive/2026-12-20-commercial-hive-harvest-statistics/`; zaktualizowano link w `README.md` i lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-20] Odświeżanie danych uli i ulików z Firestore przy powrocie na widok

- `jsLoadHives` w `frontend/src/js/hives.mjs:89` oraz `jsLoadUliki` w `frontend/src/js/uliki.mjs:50` wywołują `subscribeChildList(..., true)` z `forceRefresh = true`, więc przy nawigacji z powrotem do `HiveListView`/`HiveDetailView`/`UlikListView`/`UlikDetailView` dane są zawsze pobierane na nowo z Firestore zamiast z lokalnego cache'u (dotąd subskrypcje były używane bez odświeżania i widoki pokazywały nieaktualny stan do odświeżenia strony).

## [2026-12-20] Naprawa nieaktualnych danych po powrocie z widoku szczegółów

- `syncApiaryContents` (`ModelSync.elm`) zawsze propaguje kanoniczne `model.hives`/`model.uliki` do denormalizowanej pamięci podręcznej `model.apiaries[].hives`/`.uliki`, więc zmiana zrobiona poza widokiem listy (np. przełącznik `isActive` w ustawieniach pasieczyska) nie zostaje utracona przy powrocie; `SubmitBulkPollenTrap` synchronizuje świeże ule do cache pasieczyska.

## [2026-12-20] Trutowisko — stan każdej komory przy wielu komorach

- Dla uliku z 2–4 komorami lista ulików i zakładka Ustawienia trutowiska grupują dane per komora: nagłówek „Komora A/B/…”, „Stan: …”, oś czasu komory (jak dotychczas) oraz „Matka: …” z opalitkiem, numerem i linią matki; przy jednej komorze zostaje poprzedni widok.
- Dodano test E2E (`e2e/views/mating/ulik-chambers.spec.js`) sprawdzający listę i ustawienia. Testy: `make elm_test` 626/626, `make e2e_test` 254/254, `make test_openspec` 84/84, `make test_js` 4/4.

## [2026-12-20] Test regresyjny mapowania ulików i sprzątanie starych danych

- Wyodrębniono mapowanie dokumentów ulików do `frontend/src/js/ulikMapper.mjs` (`mapUlikData`/`mapUlikDoc`) i dodano testy jednostkowe (`make test_js`, 4/4): zachowanie `chambers`/`chambersCount`, fallback na długość listy oraz brak wymyślania komór dla starych dokumentów. `make test_all`/`make all_test` uruchamiają też te testy.
- W projekcie dev `beelog-4ec14` sprawdzono i wyczyszczono stare uliki bez `chambers`/`chambersCount` (0 pozostało w 4 trutowiskach) oraz przeliczono ich liczniki na 0; backup przed zmianą w `/tmp/belog-trutowiska-backup-*.json`.
- Wdrzano dev (`make deploy-dev`); bundle na `https://beelog-4ec14.web.app` (`index-D79lHDWj.js`) jest identyczny z lokalnym buildem. Testy: Elm 626/626, E2E 253/253, OpenSpec 84/84, JS 4/4.

## [2026-12-20] Dezaktywacja ula w ustawieniach pasieczyska (isActive)

- Zaimplementowano zmianę OpenSpec `dezaktywacja-ula-w-ustawieniach`: pole `isActive : Bool` w modelu `Hive` (`Types/Hive.elm`, domyślnie `true`, brak pola = aktywny), dekoder w `Types/Decoders.elm`, zapis przez istniejące porty `jsCreateHive`/`jsUpdateHive` (`frontend/src/js/hives.mjs`, `mapHiveDoc` w `apiaries.mjs`, `UpdateHiveField` w `Update/Hive.elm`), przełącznik „Aktywny" na końcu ustawień pasieczyska (`apiarySettingsView` w `Views/PasieczyskoTowarowe.elm`), pomijanie nieaktywnych uli w regułach todo (`Todo.HiveRules.hiveRules`), wizualne poszarzenie karty nieaktywnego ula (`hiveCardView`, opacity 0.6), tłumaczenia PL/EN (`I18n/CommercialHives.elm`); brak nowych kolekcji, indeksów ani zmian w `firestore.rules`, brak migracji danych.
- Testy: `make elm_test` 626/626 (4 nowe: dekodowanie domyślne `true`/`false`, nieaktywny ul bez todo, ponowna aktywacja), 4 nowe testy E2E (`e2e/views/commercial/hive-activity.spec.js`: przełącznik widoczny, zapis `isActive=false` + poszarzona karta, ponowne aktywowanie, klikalność nieaktywnego ula), `make test_openspec` 84/84.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-19] Naprawa komór ulików: tworzenie, synchronizacja i ścisłe dekodowanie

- Naprawiono tworzenie ułika: `jsCreateUlik` (`frontend/src/js/uliki.mjs`) zapisuje teraz `chambers` i `chambersCount` (E2E i produkcja), więc nowy ulik z 1–4 komorami od razu pokazuje pasek zakładek.
- Naprawiono zmianę liczby komór (np. 4 → 1): `UpdateUlikField` przebudowuje `chambers` i zapisuje oba pola przez `jsUpdateUlikFull` zamiast aktualizować tylko `chambersCount` (wcześniej reset do 1 / brak zakładek).
- Naprawiono synchronizację aktywnej komory przy zmianach stanu/matki/dat oraz automatycznych przejściach (`ModelSync.evaluateModelUliki`, `Update.Ulik`): wcześniej aktualizowano tylko pola główne, więc karta szczegółów i To-Do pokazywały nieaktualny stan komory.
- Ścisłe dekodery `decodeUlikType`/`decodeUliki` wymagają teraz `name` + `chambers` oraz `chambers` + `chambersCount`; usunięto kompatybilność ze starym stringiem `ulikTypes` i domyślnymi wartościami. Bez kompatybilności wstecznej — uliki ze starym układem danych są usuwane. Zaktualizowano domyślne ustawienia JS, fixture'y E2E/Elm i testy odrzucania starych danych.
- Testy: `make elm_test` 622/622, `make e2e_test` 249/249, `make test_openspec` 84/84. Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-19] Nowy OpenSpec: dezaktywacja ula w ustawieniach pasieczyska

- Utworzono nowy change OpenSpec `openspec/changes/dezaktywacja-ula-w-ustawieniach/` z kompletem artefaktów: `proposal.md`, `specs/aktywnosc-ula/spec.md`, `design.md`, `tasks.md`; walidacja `openspec validate --all --strict` przechodzi (84/84).
- Zakres: pole `isActive : Bool` w modelu `Hive` (domyślnie `true`, brak pola = aktywny), przełącznik aktywności na końcu ustawień pasieczyska (zakładka Ustawienia), pomijanie nieaktywnych uli w regułach todo (`Todo.HiveRules`), wizualne poszarzenie karty nieaktywnego ula na liście (`hiveCardView`), brak nowych kolekcji ani reguł Firestore, tłumaczenia PL/EN.

## [2026-12-19] Dokończono implementację commercial-hive-harvest-statistics

- Utworzono brakujący moduł `frontend/src/Harvest/Aggregation.elm` z funkcjami czystymi: `dailyAggregate`, `cumulativeSum`, `seasonRange` oraz alias `harvestSeasonRange`; zadania 1.1 i 3.1 z `tasks.md`.
- Oznaczono wszystkie zadania w `openspec/changes/commercial-hive-harvest-statistics/tasks.md` jako ukończone (wykres zbiorów, porty, i18n, testy Elm i E2E già zaimplementowane i zweryfikowane wcześniej: `make elm_test` 604/604, E2E 244/244, `make test_openspec` 82/82).
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-19] Zamknięcie zadań implementacyjnych ulik-weselny-detail-tabs

- Oznaczono wszystkie 10 zadań w `openspec/changes/ulik-weselny-detail-tabs/tasks.md` jako ukończone; funkcja zaimplementowana i zweryfikowana (`make elm_test` 612/612, `make test_openspec` 83/83 w tym `change/ulik-weselny-detail-tabs`); `#TO_REVIEW` wcześniej usunięte ze specyfikacji, kolejka lokalna oznaczona jako zaimplementowane.

## [2026-12-19] Naprawiono ostrzeżenie o rozmiarze chunka Vite

- Zwiększono `build.chunkSizeWarningLimit` w `vite.config.mjs` z 600 kB do 1500 kB; główny chunka aplikacji Elm (720 kB) jest pojedynczym modułem, a chunki vendorowe są już optymalnie rozdzielone, więc ostrzeżenie było nieuzasadnione.

## [2026-12-19] Komory ulików weselnych (1-4 komory A-D jako zakładki)

- Zaimplementowano zmianę OpenSpec `komory-ulikow-weselnych`: pojedynczy ulik weselny może mieć 1-4 komory (oznaczone A, B, C, D) jako zakładki w widoku jednego ula, każda z niezależnym stanem, matką do unasiennienia, terminem wygryzienia/unasiennienia i historią.
- Dodano typ `Chamber` i pole `chambers : List Chamber` w `Types.Ulik.UlikWeselny` oraz domyślną jedną komorę „Komora A" (`defaultChambers`).
- Dodano ustawienie `defaultUlikChambers` (1-4, domyślnie 1) w `UserSettings` i modelu, selektor w Ustawienia → Trutowiska oraz pole `newUlikChambers` w modalu tworzenia ułika.
- Dodano pasek zakładek komór (`ulikChamberTabsBar`) w `Views.UlikDetail.elm` — ukryty przy jednej komorze, widoczne zakładki A-D przy wielu, przełączanie stanem sesyjnym (`activeUlikChamber`) bez zapisu.
- Zapis komór przez istniejące ścieżki (`jsCreateUlik` z polami `chambers`, `encodeUlikFields` z `Encode.list encodeChamber`), brak nowych kolekcji/indeksów/reguł Firestore.
- Etykiety PL/EN: „Komora A/B/C/D", „Liczba komór uлика weselnego", „Domyślna liczba komór uлика weselnego" w `I18n.UlikDetail` i `I18n.Settings`.
- Testy: `make elm_test` 612/612, `make test_openspec` 83/83.

## [2026-12-19] Liczba komór per typ uлика i per ul (refaktoryzacja)

- Refaktoryzowano liczbę komór ulika weselnego: usunięto globalne `defaultUlikChambers` z `UserSettings` i modelu.
- Dodano typ `UlikType = { name, chambers }` i zmieniono `UserSettings.ulikTypes` z `List String` na `List UlikType` — każdy typ ma teraz własną liczbę komór (1-4) konfigurowalną w Ustawienia → Trutowiska.
- Dodałem pole `chambersCount : Int` w `UlikWeselny` (per ul) i zapis w `encodeUlikFields` (`Hive.Snapshot.elm`), dekodowanie w `Types/Decoders.elm` i przekazanie do `jsCreateUlik` (`Ports.elm`).
- Przy tworzeniu ulika liczba komór pochodzi z wybranego typu (`UpdateNewUlikHiveType` aktualizuje `newUlikTypeChambers`), a można ją nadpisać w modalu.
- W ustawieniach ulika (`Views.UlikDetail.elm`) można zmienić liczbę komór (`UpdateUlikField "chambersCount"`).
- Testy: `make elm_test` 619/612+7 nowych, `make test_openspec` 83/83.

## [2026-12-19] Domyślna liczba komór uлика weselnego jako input number w Ustawieniach

- Zmieniono pole „Domyślna liczba komór uлика weselnego" w Ustawienia → Trutowiska z `select` (1-4) na `input type="number"` (min 1, max 4), tak by wyglądał identycznie jak „Maksymalna liczba wydarzeń w historii ulika weselnego" (`maxUlikHistoryLimit`).
- Zmieniono typ wiadomości w `Types.Core.elm`: `UpdateDefaultUlikChambers Int` → `UpdateDefaultUlikChambersInput String` z walidacją zakresu 1-4 w `Update/Settings.elm`.
- Kompilacja Elm i testy 612/612 przechodzą.

## [2026-12-19] Zakładki widoku głównego i ustawień w karcie ulika weselnego

- Zaimplementowano zmianę OpenSpec `ulik-weselny-detail-tabs`: pasek zakładek „Widok główny" (domyślny) i „Ustawienia" w `UlikDetailView` zastępujący zwijaną sekcję ustawień, analogicznie do `commercial-hive-detail-tabs`; stan zakładki sesyjny (`ulikDetailTab`), reset do „Widok głównego" przy otwarciu karty, renderowanie tylko aktywnej treści, pola konfiguracyjne w zakładce „Ustawienia"; etykiety PL/EN, dostępność (`aria-selected`, focus, cel ≥ 44 px), tryb jasny i ciemny; brak nowych pól modelu, kolekcji, indeksów ani zmian w `firestore.rules`.
- Usunięto `#TO_REVIEW` ze specyfikacji; `make test_openspec` (strict) 83/83 passed.

## [2026-12-19] Kolejność zakładek ustawień i polityka prywatności tylko w Ogólne

- Zmieniono kolejność zakładek w widoku Ustawień na: 1) Ogólne, 2) Profil publiczny, 3) Pasieczyska towarowe, 4) Monitorowanie warrozy, 5) Hodowla matek, 6) Trutowiska.

## [2026-12-19] Naprawa stanu ulików i wyświetlania daty podłożenia matki

- `Types.Helpers.ulikStateFromString`: dodano warianty camelCase (`zmatecznikiem`, `matkaczerwi`, `matkawygryziona`, `pustyulik`) obok snake_case, aby stany z localStorage (np. `MatkaCzerwi`, `ZMatecznikiem`) nie domyślały się do `Bezmatek`.
- `Views.UlikDetail.getActiveChamber`: przy pustej liście komór fallback używa `ulik.state`/`ulik.queen` zamiast sztywnego `"bezmatek"` z `defaultChamber 0`, przez co stan uлика z localStorage był poprawnie wyświetlany na karcie szczegółów.
- `Views.UlikDetail`: `ulikTimelineView` i podsumowanie operacyjne używają `ulik.queenIntroducedAt` zamiast `Nothing` / sztywnego „brak danych", przez znacznik linii czasu (`timeline-intro-marker`) i datę podłożenia matki były niepoprawne.
- Testy e2e: przełączanie zakładek uлика przed asercjami stanu i podsumowania operacyjnego (elementy te renderują się tylko na zakładce „Widok główny").
- `make e2e_test`: 249/249 passed (z 9 niepowodzeń przed poprawkami).
- Przeniesiono sekcję prywatności (Niezbędna pamięć przeglądarki, Opcjonalna diagnostyka i analityka, Polityka prywatności) z widoku zawsze widocznego wyłącznie do zakładki „Ogólne”.
- Testy: `make elm_test` 604/604.

## [2026-12-19] Nowy spec: zakładki widoku głównego i ustawień w karcie ulika weselnego

- Utworzono nową zmianę OpenSpec `ulik-weselny-detail-tabs`: karta ulika weselnego (`UlikDetail`) ma pasek zakładek „Widok główny" (domyślny) i „Ustawienia" zastępujący zwijaną sekcję ustawień, analogicznie do karty ula towarowego (`commercial-hive-detail-tabs`); stan zakładki sesyjny, brak zapisu, brak zmian modelu ani reguł Firestore.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).
- Zmiana to wyłącznie specyfikacja (propozycja) — nie dotyczy kodu ani `README.md`; przegląd Grill me i walidacja `make test_openspec` nie zostały jeszcze zakończone.

## [2026-12-19] Karta ula pokazuje nazwę pasieczyska

- W widoku karty ula towarowego (`HiveDetail.elm`) i uliku weselnego (`UlikDetail.elm`) nagłówek zmieniony z `Karta ula: {NazwaUla}` / `Ulik Weselny: {NazwaUla}` na `Karta ula: {NazwaPasieczyska}/{NazwaUla}`; zaktualizowano klucze tłumaczeń PL/EN oraz testy `LanguageTest.elm`.
- Testy: `make elm_test` 604/604.

## [2026-12-19] Synchronizacja i archiwizacja hive-name-emoji-colors

- Zsynchronizowano delty speców do głównych speców: utworzono nowy `openspec/specs/hive-name-emoji-colors/spec.md` (3 wymagania: emotikony w nazwie uli, zachowanie emotikon w zrzucie stanu, brak zmian modelu/danych) i dodano 2 wymagania do `openspec/specs/hives/spec.md`; `openspec validate --specs` 73/73 passed.
- Zarchiwizowano zmianę `openspec/changes/hive-name-emoji-colors/` do `openspec/changes/archive/2026-12-19-hive-name-emoji-colors/` po weryfikacji (zadania w `tasks.md` domknięte, `make elm_test` 604/604, `make e2e_test` 246/246, `make test_openspec` 82/82).

## [2026-12-19] Domknięcie weryfikacji hive-name-emoji-colors

- Dodano test E2E `e2e/cross-cutting/hive-name-emoji-colors.spec.js` weryfikujący tworzenie i edycję nazw uli towarowych oraz ulików weselnych z emotikonami (🔴🟠🟡🟢🔵🟣) i zapis zrzutu stanu ula jako notatki z emotikoną w nazwie.
- Oznaczono wszystkie zadania implementacyjne i weryfikacyjne w `openspec/changes/hive-name-emoji-colors/tasks.md` jako ukończone (pozostały kroki workflow: deploy na dev, merge PR i archiwizacja); zaktualizowano macierz E2E w `e2e/README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany).
- Testy: `make elm_test` 604/604, `make e2e_test` 246/246, `make test_openspec` 82/82.

## [2026-12-19] Podbicie Elm do 0.19.3

- Zaktualizowano aplikację do Elm 0.19.3 (`frontend/elm.json`), `elm-test` do `0.19.3-0` i dodano lokalną zależność npm `elm@0.19.3-0`; cele `make elm_test` i skrypty npm korzystają z lokalnego kompilatora, a workflow CI nie używają już `jorelali/setup-elm` (nie obsługuje nazw plików wydania 0.19.3).
- Dostosowano `elm-coverage@0.4.1` do nowego protokołu `elm-test` skryptem `scripts/patch-elm-coverage-compat.cjs` (globalne `app` i wiadomości portu jako obiekty) oraz zaktualizowano `README.md`.

## [2026-12-19] Naprawa testów i działania wykresu zbiorów (commercial-hive-harvest-statistics)

- Naprawiono ładowanie danych w zakładce „Zbiór” pasieki towarowej: `CHSubViewZbor` inicjalizuje zakres sezonu, resetuje filtr i wywołuje `jsLoadHarvestCollections`; przełączanie pozycji w legendzie ukrywa i pokazuje serię ula.
- Uzupełniono tłumaczenia EN dla wykresu zbiorów oraz zaktualizowano testy E2E (`harvest.spec.js`, `settings-tabs.spec.js`) dla etykiety „Zbiór”/„Harvest” i wykresu zamiast placeholdera „Zbor”.
- Zweryfikowano pełny zestaw testów: `make elm_test` 604/604, E2E 244/244, `make test_openspec` 82/82; zaktualizowano `README.md`.

## [2026-12-19] Widok Ustawień jako pasek zakładek (settings-expandable-to-tabs)

- Zastąpiono zwijane sekcje w widoku Ustawień paskiem sześciu zakładek (Profil publiczny, Ogólne, Pasieczyska towarowe, Monitorowanie warrozy, Trutowiska, Hodowla matek) z domyślną zakładką „Profil publiczny”, sesyjnym stanem resetowanym przy ponownym otwarciu i renderowaniem tylko aktywnej zakładki; sekcja prywatności pozostała zawsze widoczna.
- Dodano dostępność (`role="tablist"`, `role="tab"`, `aria-selected`, widoczny fokus, cele ≥44px), zawijanie na 375px, tryb ciemny i tłumaczenia PL/EN; przełączanie zakładek nie zapisuje niczego do Firestore ani `localStorage`.
- Dodano/zaktualizowano testy Elm i E2E, zsynchronizowano specyfikację `ui-ux-settings`, zarchiwizowano zmianę i zaktualizowano `README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany).

## [2026-12-18] Statystyki zbiorów miodu w pasiece towarowej (commercial-hive-harvest-statistics)

- Zastąpiono placeholder "Zbor" w widoku pasieki towarowej funkcjonalnym wykresem statystyk zbiorów (tryby: Wydarzenia / Skumulowane), opartym na notatkach "[BeeLog akcja ula]" z akcją "[AKCJA] Miodobranie" i polami [DATA] oraz [RAMEK].
- Dodano pola modelu: `harvestSelectedHiveId`, `harvestChartMode`, `harvestChartDateFrom`, `harvestChartDateTo`, `harvestCollections`, `harvestLoading`, `harvestError`, `harvestLoadedApiaryId` oraz wiadomości `HarvestLoadCollections`, `HarvestCollectionsReceived`, `SelectHarvestHive`, `SetHarvestChartMode`, `UpdateHarvestChartDateFrom`, `UpdateHarvestChartDateTo`, `ClearHarvestChartDateRange`, `HarvestWholeSeason`.
- Port `jsLoadHarvestCollections` pobiera ule i notatki z pasieki (Firestore lub stan E2E), parsuje notatki miodobrania i agreguje wystąpienia w tym samym dniu.
- Wykres SVG: słupki (Wydarzenia) i linia/obszar (Skumulowane), filtr legendy po ulu, zakres dat, przycisk "Cały sezon" (1 stycznia – 31 grudnia), stan pusty przy braku danych.
- Widok jest tylko do odczytu (brak pól wejścia ani przycisków Zapisz).
- Dodano testy Elm (`HarvestTest.elm`) i E2E (`e2e/views/commercial/harvest.spec.js`); `make elm_test` 598/598.
- Brak nowych kolekcji/pól/indeksów w Firestore, brak zmian w `firestore.rules`, brak migracji danych.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik nie jest commitowany, zgodnie z `.gitignore`).

## [2026-12-18] Fix flaky queen rearing calendar event color E2E test

- Removed the `transition: background-color 0.15s ease` on calendar event buttons in `frontend/src/Views/QueenRearing/Calendar.elm`; Elm reuses event button DOM nodes across week changes (positional list diffing), so `getComputedStyle` read a stale/intermediate color during the transition, making today/future/overdue events all appear as today's amber (`rgb(255, 251, 235)`).

## [2026-12-18] Fix 4 failing E2E tests — calendar colors, export button, settings toggles, varroa section

- Fixed queen rearing calendar event visual distinction: today (amber), future (slate), overdue (red) events now have distinct background colors instead of all using the Neutral button style
- Changed Primary button color from green to blue (#2563eb) across the app to match test expectations and standard design patterns; updated fallback button, save-action, and NFC button styles accordingly
- Fixed Settings section toggle buttons to include `settings-secondary-action` class and display section title text alongside expand/collapse icon
- Added `settings-primary-action` class to "Dodaj" (Add) buttons in Settings and `settings-preference-action` to theme toggle button
- Fixed account deletion dialog "Anuluj" (Cancel) button to use destructive (red) styling per test expectations
- Added `qr-calendar-event-btn` class to calendar event buttons to exclude them from fallback button CSS rule with `!important` background

## [2026-12-18] Kolorowe emotikony kółeczek w nazwach uli

- Dodano wsparcie dla kolorowych emotikon kółeczek (🔴🟠🟡🟢🔵🟣) w polu nazwy ula (`name`) dla uli towarowych i weselnych — emotikony mogą występować na początku, w środku lub na końcu nazwy, także wielokrotnie, i przechodzą przez istniejące ścieżki zapisu (`jsCreateHive`, `jsUpdateHive`/`UpdateHiveField`) bez zmian w modelu, kolekcjach ani `firestore.rules`.
- Nazwy z emotikunami wyświetlają się poprawnie na liście pasieki, w szczegółach uła i w zrzucie stanu uła (`Hive.Snapshot.hiveSnapshotText` / `ulikSnapshotText`).
- Brak nowych pól modelu, kolekcji, dokumentów ani indeksów w Firestore; brak migracji danych; brak nowych kluczy i18n.
- Dodano testy Elm: walidacja nazwy z emotikami (`HiveBreedLineTest.elm`) oraz obecność emotik w zrzucie stanu uła i ułika (`HiveSnapshotTest.elm`); `make elm_test` 590/590, `make test_openspec` 82/82.
- Zaimplementowano zmianę OpenSpec `hive-name-emoji-colors` (proposal, design, spec, tasks); zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik nie jest commitowany, zgodnie z `.gitignore`).

## [2026-12-18] UI Visual Consistency — Unified components via Ui.Components

- Migrated all 37 view files to use common `Ui.Components` module and `.ui-*` CSS classes, eliminating legacy inline styles and duplicate component definitions.
- Added design tokens to `styles.css` (spacing, radii, shadows, control heights, typography) and new component classes (tabs, empty states, badges, tables/lists).
- Extended `Ui.Components` with new types (`ButtonSize`, `BadgeVariant`) and functions (`sectionHeader`, `tabs`/`tab`, `emptyState`, `badge`, `table`/`listItem`, `actionButton` variants, `compactButton`, `formActions`).
- Domain exceptions (NFC, Voice, MatingState, Korpus, note tags) keep custom colors but inherit dimensions/states.
- Guard script (`scripts/ui-consistency-guard.mjs`) enforces Ui.Components import and bans legacy classes.
- All Elm unit tests pass (590/590), UI consistency guard passes.
- All E2E tests pass after updating assertions in `e2e/views/settings/settings.spec.js` to use `secondary-action` and `ui-btn-primary` instead of removed legacy `settings-*` classes.

## [2026-12-18] Zakładki Ustawienia i Zbor w pasiekach oraz Ustawienia w trutowiskach

- Dodano pasek zakładek w widoku pasieki towarowej („Ule”, warunkowe „Monitorowanie warrozy”/„Poławianie pyłku”, „Ustawienia”, „Zbor”) oraz w widoku trutowiska („Ule”, „Ustawienia”); szkic ustawień jest sesyjny, przełączanie zakładek nic nie zapisuje, a ponowne otwarcie resetuje do „Ule” i czyści szkic.
- Przeniesiono całą zawartość edycji pasieki do zakładki „Ustawienia” (z walidacją interwałów i zachowaniem interwałów przy wyłączonym poławianiu), dodano placeholder „Zbor”, ustawienia trutowiska z listą ulików i zmianą nazwy oraz usunięto ołówki edycji pasieczyska i zmiany nazwy ulika; dodano tłumaczenia PL/EN i testy Elm/E2E.
- Zsynchronizowano specyfikację do `openspec/specs/ustawienia-pasiek-i-trutowisk-zakladki/spec.md`, zarchiwizowano zmianę, zaktualizowano `README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, zmiana lokalna).

## [2026-12-18] Linia matki pszczeliej w ulach towarowych — implementacja

- Zaimplementowano pole `queen.breedLine` w `Types.Hive.Queen` z domyślną wartością `""`, selektor „Własna linia” i walidację w modalu tworzenia uła, obsługę `UpdateHiveField`, wyświetlanie „Linia: …” na karcie ula w pasieczysku towarowym oraz i18n PL/EN.
- Dodano testy Elm (`HiveBreedLineTest.elm`) i E2E (`hive-breed-line.spec.js`); `make elm_test` 575/575, `make test_openspec` 81/81, E2E 3/3.

## [2026-12-18] Kolory opalitków z emotkami, nowy kolor czarny i "❗Brak matki"

- Kolory opalitków matki wyświetlane z emotką odpowiadającą kolorowi (np. "🟢 Zielony", "⚫ Czarny") we wszystkich widokach: karta uła towarowego, detale uła, detale ułika weselnego, podsumowanie operacyjne, modale, zasoby hodowlane i zrzut stanu — mapa kolorów centralnie w `I18n.Common` (PL i EN) przez fallback `chainLocalize`.
- Nowa opcja „⚫ Czarny" w selektorach koloru opalitka i formularzu zasobów hodowlanych; etykieta braku opalitka zmieniona z „Nie / Czarny opalitek" / "No / black tag" na "❗Brak matki" / "❗ No queen".
- Nowa zmiana OpenSpec `kolory-opalitkow-emotikony` (proposal, design, spec, tasks, notes_and_questions, .openspec.yaml) z zapisem przeglądu Grill me; zaktualizowana lokalna kolejka `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik nie jest commitowany, zgodnie z `.gitignore`).
- Testy: `make elm_test` 542/542, `make test_openspec` 80/80, `make e2e_test` 216/216.

## [2026-12-18] OpenSpec: komory ulików weselnych (1-4 komory A-D jako zakładki)

- Dodano nową zmianę OpenSpec `komory-ulikow-weselnych` (proposal, design, tasks, spec, notes_and_questions, .openspec.yaml) pozwalającą na prowadzenie 1-4 komór (oznaczonych A, B, C, D) w jednym ulu weselnym, każda z niezależnym stanem i matką do unasiennienia, wyświetlane jako zakładki w widoku jednego ula; liczba komór konfigurowana w Ustawieniach → Trutowiska.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik nie jest commitowany, zgodnie z `.gitignore`).

## [2026-12-18] OpenSpec: linia matki pszczeliej w ulach towarowych

- Dodano nową zmianę OpenSpec `linia-matki-pszczeliej-ule-towarowe` (proposal, design, tasks, spec, notes_and_questions, .openspec.yaml) pozwalającą w ulach towarowych wybrać linię matki pszczelnej z listy skonfigurowanej w Ustawieniach (`breedLines`) lub wpisać własną wartość, z zapisem w polu `queen.breedLine` i wyświetlaniem na karcie uła.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik nie jest commitowany, zgodnie z `.gitignore`).

## [2026-12-18] Fix flaky apiary form preservation E2E test

- Corrected `e2e/cross-cutting/form-validation.spec.js` to submit a whitespace-only apiary name, which triggers the trim-based validation error, instead of a valid name that correctly closes the modal after creation.
- Asserted the validation message and the preserved input value so the test is deterministic.

## [2026-12-18] Fix TodoView time category sections not rendering

- Fixed E2E test failure for "zadania są podzielone na kategorie czasowe" by sending `todayReceived` and `currentEpochReceived` ports in `initApp` helper (`e2e/views/todo/todo.spec.js`). Without these ports, `model.currentDate` remained empty, causing `classifyTimeCategory` to return `Nothing` for all items, so time sections (Dziś, Jutro, Zaległe, Bez terminu) were not rendered.

## [2026-12-17] Walidacja formularzy modalowych — zachowuj dane przy błędzie walidacji

- Dodano walidację po stronie Elm dla formularzy tworzenia pasieczyska, ula i uliku: jeśli nazwa jest pusta, modal pozostaje otwarty, wyświetla komunikat błędu i zachowuje wprowadzone dane (frontend/src/Types/Core.elm, Update/Apiary.elm, Update/Hive.elm, Update/Ulik.elm, Views/Modals.elm).
- Naprawiono test E2E "modal form preserves entered data on validation error (apiary)" w e2e/cross-cutting/form-validation.spec.js.

## [2026-12-17] Stabilizacja testu E2E Escape dla zbiorczego poławiania pyłku

- Test „Escape zamyka dialog bez zapisu i przywraca fokus" czekał, aż dialog potwierdzenia otworzy się i przejmie fokus, zanim naciśnięty został `Escape` — wcześniej klawisz mógł zginąć przed otwarciem dialogu, powodując flaky test (dialog pozostający otwarty lub brak przywrócenia fokusu).

## [2026-12-17] OpenSpec: zaktualizowano comprehensive-test-scenarios — stan implementacji testów

- Zaktualizowano `openspec/changes/comprehensive-test-scenarios/proposal.md` i `tasks.md` z rzeczywistym stanem: pokrycie testowe (elm-coverage w CI) gotowe, TodoTest.elm i RouteTest.elm pokrywają Todo.Rules i public routes w pełni, wiele E2E testów już zaimplementowane.
- Oznaczone zadania jako niepotrzebne: `TodoRulesTest.elm` i `PublicRoutesTest.elm` (już pokryte).
- Zidentyfikowane braki do uzupełnienia: form-validation E2E (walidacja pól, zachowanie modalu), commercial hive notes CRUD ręczne, queen config, NFC deep links, schedule thresholds w login, parseDate/Note/Korpus decodery, applyUlikTransition w ApiaryTest.elm.

## [2026-12-17] Ujednolicenie stylów zakładek na wszystkich widokach

- Zaktualizowano style zakładek we wszystkich widokach (Performance, Trutowisko, HiveDetail, QueenRearingResources, PublicHeader): aktywna zakładka jest ciemnozielona (emerald-700), nieaktywne są jasnozielone/limonkowe (emerald-100/200 w trybie jasnym, emerald-900/30 w trybie ciemnym) z odpowiednim kontrastem tekstu.
- Usunięte niespójne style szare (slate) z nieaktywnych zakładek.

## [2026-12-17] Filtrowanie stanów ulików jak tagi notatek

- Zastąpiono listę rozwijaną filtra stanów w widoku trutowska paskiem kolorowych chipów („Wszystkie stany” + stany ulików) działającym jak filtr tagów notatek: ponowne kliknięcie aktywnego chipa wraca do wszystkich, a kolory odpowiadają odznakom stanów.
- Zaktualizowano style (`frontend/src/styles.css`), testy E2E `e2e/views/mating/ulik-list.spec.js` oraz opis w `README.md`.

## [2026-12-17] OpenSpec: zsynchronizowano i zarchiwizowano zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej

- Zsynchronizowano delta spec do głównej specyfikacji `openspec/specs/polawianie-pylku-ule-towarowe/spec.md` (sekcja zbiorcza, potwierdzenie z liczbą uli, zapis wszystkich uli także poza paginacją, wyłączenie, natychmiastowa spójność, błędy zapisu i dostępność) i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-17-zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej/`.
- Zaktualizowano `README.md` (opis połączony z sekcją poławiania, link do głównej specyfikacji) i lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (zmiana usunięta z kolejki oczekujących).
- Uzupełniono placeholdery `## Purpose` w `openspec/specs/allowed-emails-login-restriction/spec.md` i `openspec/specs/widok-zadan-podzial-czasowy/spec.md`, dzięki czemu `make test_openspec` przechodzi w trybie strict.

## [2026-12-17] OpenSpec: zsynchronizowano i zarchiwizowano allowed-emails-login-restriction

- Zsynchronizowano delta spec change do nowego głównego specu `openspec/specs/allowed-emails-login-restriction/spec.md` (9 wymagań ADDED, placeholder Purpose — do uzupełnienia ręcznie), zweryfikowano (`openspec validate --specs`: 69 passed, 0 failed); zmienę zarchiwizowano do `openspec/changes/archive/2026-12-17-allowed-emails-login-restriction/` i zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-17] Dokończenie implementacji zbiorczego włączania poławiania pyłku

- Dokończono przepływ zbiorczego poławiacza: fokus w dialogu potwierdzenia i powrót do przycisku „Zastosuj do wszystkich uli”, zachowanie uli innych pasiek w lokalnym modelu (`frontend/src/Update/Apiary.elm`), licznik zapisów `trackWrite` w handlerze portu (`frontend/src/js/apiaries.mjs`).
- Rozszerzono testy E2E (`e2e/views/commercial/pollen.spec.js`) o 51 uli ponad pierwszą stronę paginacji, izolację drugiej pasieki oraz sprawdzenie fokusu; zaktualizowano macierz `e2e/README.md` i odhaczono zadania w `tasks.md`.

## [2026-12-17] Fix settings tabs E2E tests

- Fixed 12 failing E2E tests in `e2e/views/settings-tabs.spec.js` by correcting test setup to properly load E2E state via ports (apiariesReceived, hivesReceived, ulikiReceived, notesReceived, userSettingsReceived) instead of relying on localStorage only.
- Added `aria-selected` attribute to mating apiary tab buttons in `frontend/src/Views/Trutowisko.elm` for accessibility and test compatibility.
- Added a test hive to commercial apiary test setup to verify delete button visibility on hive cards.

## [2026-12-17] OpenSpec: zaktualizowano widoki w serii UI/UX wszystkich widoków (ui-ux-improvement-all-views)

- Zaktualizowano spis widoków w `openspec/changes/ui-ux-improvement-all-views/` (proposal, index, tasks, notes) do aktualnego kodu: 14 istniejących speców (`ui-ux-landing-view`, `apiary-list`, `commercial-hive-list`, `hive-detail`, `mating-apiary-list`, `mating-hive-detail`, `queen-rearing`, `queen-rearing-resources`, `queen-availability`, `performance`, `todo-view`, `settings`, `public-directory`, `public-profile`) oraz 3 nowe powierzchnie do własnych speców (`ui-ux-access` — ekrany dostępu/allowlista, `ui-ux-not-found` — strona 404, `ui-ux-layout` — nagłówek, powiadomienia, modale, baner zgody, polityka prywatności).
- Oznaczono specy do zaktualizowania (`hive-detail` — zakładki, panele Varroa/ramka pracy/HiveNotes, ocena hodowlana; `settings` — zakładki pasiek i trutowisk; `queen-rearing` — subwidoki partii; `mating-apiary-list` — zakładki Trutowiska/Zapotrzebowanie).
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (status częściowo zaimplementowane).


- Zaimplementowano zbiorczy selektor „Poławiacz pyłku dla całej pasieki” (powałkowy/dennicowy/brak) i przycisk „Zastosuj do wszystkich uli” w modalu edycji pasieki towarowej (`frontend/src/Views/Modals.elm`, `frontend/src/Pollen/Bulk.elm`, `frontend/src/Update/Apiary.elm`, `frontend/src/js/apiaries.mjs`, `src/firebase.js`), z dialogiem potwierdzenia pokazującym liczbę uli i nazwę pasieki.
- Operacja ustawia `pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate` we wszystkich ulach pasieki (zapytanie po `apiaryId`, niezależnie od paginacji) oraz `pollenTrappingEnabled` na dokumencie pasieki; zapis paczkami `writeBatch` (max 500 operacji na partię).
- „Brak” czyści trzy pola poławiacza i wyłącza `pollenTrappingEnabled`; typ ustawia go na `true`; ten sam typ zachowuje istniejące daty (idempotencja).
- Dodano testy Elm (`frontend/tests/PollenBulkTest.elm`: `normalizeTrap`, `applyTrap`, `apiaryEnabledAfterApply`) oraz 12 scenariuszy E2E (`e2e/views/commercial/pollen.spec.js`: selektor, dialog, potwierdzenie, anulowanie, Escape, paginacja, synchronizacja checkboxa, trutowisko, tworzenie pasieki, pusta pasieka).
- Zaktualizowano `README.md` (przeniesione z „Planowane” do „Dostępne”), macierz pokrycia w `e2e/README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `firestore.rules` bez zmian.


## [2026-12-17] Zbiorcze włączanie poławiania pyłku w pasiece towarowej (zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej)

- Dodano zbiorczy selektor „Poławiacz pyłku dla całej pasieki” i przycisk „Zastosuj do wszystkich uli” w modalu edycji pasieki towarowej (`frontend/src/Views/Modals.elm`, `frontend/src/Pollen/Bulk.elm`, `frontend/src/Update/Apiary.elm`, `frontend/src/js/apiaries.mjs`), z dialogiem potwierdzenia pokazującym liczbę uli i nazwę pasieki.
- Operacja ustawia `pollenTrap`, `pollenTrapSince`, `lastPollenCollectionDate` we wszystkich ulach pasieki oraz `pollenTrappingEnabled` na dokumencie pasieki; „Brak” wyłącza poławianie, ten sam typ zachowuje istniejące daty (idempotencja).
- Dodano 12 scenariuszy E2E (`e2e/views/commercial/pollen.spec.js`); Elm testy w `PollenBulkTest.elm` già istniejące.
- Przeniesiono funkcję z „Planowane” do „Dostępne” w `README.md`; zaktualizowano macierz pokrycia w `e2e/README.md` i lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.
## [2026-12-17] OpenSpec: widok-zadan-podzial-czasowy

- Dodano podział zadań do zrobienia na kategorie czasowe Dziś / Jutro / Zaległe oraz sekcję „Bez terminu” z nagłówkami i licznikami w widoku `Todo` (`frontend/src/Views/Todo.elm`, `frontend/src/Todo/Rules.elm`, `frontend/src/Types/Todo.elm`); zadania zaległe wyróżnione czerwonym wykrzyknikiem i czerwoną etykietą (widoczne w `light:` i `dark:`), bez zmian w modelu danych ani `firestore.rules`.
- Dodano testy Elm dla klasyfikacji i grupowania czasowego oraz scenariusz E2E dla kategorii, liczników, wyróżnienia zaległości i nawigacji z zadania zaległego.
- Zsynchronizowano deltę specyfikacji do głównego specu `openspec/specs/widok-zadan-podzial-czasowy/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-17-widok-zadan-podzial-czasowy/`.

## [2026-12-17] Ograniczenie logowania allowlistą e-mail (allowed-emails-login-restriction)

- Egzekwowanie allowlisty `allowedEmails/{znormalizowanyEmail}` i konfiguracji `config/accessControl` (`enabled`, `admin`) w `firestore.rules` wraz z odmową zapisów klienta i ochroną podkolekcji uli; dodano testy reguł w `scripts/firestore-rules-test.mjs`.
- Dodano odczyt konfiguracji i własnego wpisu allowlisty w `frontend/src/js/auth.mjs`, porty i stany Elm oraz odrębne ekrany „Brak dostępu” (z komunikatem o kontakcie z administratorem z `config/accessControl.admin`) i błędu konfiguracji w `frontend/src/Views/Access.elm`; widoki publiczne pozostały bez zmian.
- Dodano tłumaczenia PL/EN, testy Elm (`frontend/tests/AccessControlTest.elm`), testy E2E (`e2e/views/login/allowlist.spec.js`), zaktualizowano `README.md`, dokumentację OpenSpec i lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-17] OpenSpec: ustawienia-pasiek-i-trutowisk-zakladki

- Dodano zakładkę „Ustawienia” i placeholder „Zbor” w widoku pasieki towarowej oraz zakładkę „Ustawienia” w widoku trutowiska (`frontend/src/Views/PasieczyskoTowarowe.elm`, `frontend/src/Views/Trutowisko.elm`).
- Usunięto przycisk ✏️ edycji pasieczyska z `ApiaryList.elm` oraz przycisk ✏️ zmiany nazwy ulika z karty ulików w `Trutowisko.elm`.
- Dodano typy `CHSubViewSettings`, `CHSubViewZbor`, `MatingSubView` oraz pola modelu `commercialHiveSubView`, `matingApiarySubView` w `Types/Core.elm` i handlery przełączania zakładek w `Update/Varroa.elm` oraz `Update/Ulik.elm`.
- Dodano tłumaczenia PL/EN dla zakładek „Ustawienia”/„Settings”, „Zbor”/„Harvest” oraz pól formularza w `I18n/MatingApiary.elm` i `I18n/CommercialHives.elm`.
- Dodano testy Elm (`frontend/tests/SettingsTabsTest.elm`) i E2E (`e2e/views/settings-tabs.spec.js`).

## [2026-12-17] Poprawki blokujące kompilację i testy (OpenSpec: trutowsk-zakładki-trutowiska-zapotrzebowanie)

- Naprawiono uszkodzoną strukturę składniową w `frontend/src/Views/Trutowisko.elm` (`ulikListView`: usunięto niezdefiniowaną `listContent` i wiszący `case` strzałkę `MatingSubViewSettings`; zastąpiono niezdefiniowane `matingSubViewTab` oraz `matingSettingsView` poprawnymi przyciskami i placeholderem).
- Naprawiono uszkodzoną strukturę listy w `frontend/src/Views/Modals.elm` (przedwczesne zamknięcie listy `Ui.modalView` przed sekcją połapka pyłku; brak `else` dla `if apiary.apiaryType /= "trutowisko"`).
- Dodano brakujący import `ModelSync exposing (refreshTodo)` w `frontend/src/Update/Apiary.elm`.
- Uzupełniono brakujące pola modelu (`bulkPollenTrapConfirm`, `editApiaryBulkPollenTrapInput`, `matingApiarySubView`) w `initWithKey` w `frontend/src/Main.elm`.
- Naprawiono `Pollen.Bulk.apiaryEnabledAfterApply` (pusta wartość zwraca teraz `False` zamiast `True`).
- Ukryto toggle poławiania pyłku w modalu edycji pasieczyska dla pasieczysk typu `trutowisko` (`frontend/src/Views/Modals.elm`), co naprawiło test E2E `pollen.spec.js` (brak toggle dla trutowiska ani w modalu tworzenia pasieczyska).
- Wszystkie testy przechodzą: `make elm_test` (487/487), `make test_openspec` (78/78), `make e2e_test` (170/170).

## [2026-12-17] OpenSpec: archiwizacja zakładek Trutowiska / Zapotrzebowanie

- Zarchiwizowano zmianę `trutowsk-zakladki-trutowiska-zapotrzebowanie` jako `openspec/changes/archive/2026-12-17-trutowsk-zakladki-trutowiska-zapotrzebowanie/` (bez syncu delt, ponieważ główny spec `openspec/specs/trutowsk-zapotrzebowanie/spec.md` już odzwierciedla zakładki; delta w języku polskim nie była scalana, aby nie duplikować wymagań). Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-16] OpenSpec: archiwizacja wdrożenia per klient i aliasów

- Zarchiwizowano niezaimplementowaną zmianę `per-client-deployment-and-aliases` (0/11 zadań; delta spec z 8 requirementami ADDED) jako `openspec/changes/archive/2026-12-16-per-client-deployment-and-aliases/` bez syncu delt do głównego specu, zgodnie z decyzją o rezygnacji z implementacji.

## [2026-12-16] Większe tytuły stron i sekcji

- Wszystkie tytuły stron (`h1`) i sekcji (`h2`) zostały ujednolicone i powiększone (strony `text-3xl font-bold`, sekcje `text-2xl font-bold`) w widokach Elm.

## [2026-12-16] Ukrycie kodu NFC na liście ramek hodowlanych

- Na liście ramek hodowlanych (zakładka „Ramki hodowlane” w Zasobach hodowli matek) wyświetlana jest tylko numer ramki i liczba larw, bez kodu NFC (`Views/QueenRearingResources.elm`); zaktualizowano asercje testów E2E.

## [2026-12-16] Zakładki w widoku Zasobów hodowli matek

- Zastąpiono cztery zwijane sekcje czterema zakładkami („Matki reproduktorki” domyślna, „Startery”, „Finishery”, „Ramki hodowlane”) w `Views/QueenRearingResources.elm`, z licznikami pozycji, wyłącznie treścią aktywnej zakładki i stanem sesyjnym `queenRearingResourcesTab`.
- Zsynchronizowano spec `openspec/specs/queen-rearing-resources/spec.md`, dodano testy Elm (`QueenRearingResourcesTest.elm`) i zaktualizowano testy E2E widoku zasobów; `README.md` bez zmian.

## [2026-12-16] OpenSpec: archiwizacja zakładek Zasobów hodowli matek

- Zsynchronizowano deltę `zasoby-hodowli-matek-zakladki` do głównego specu `openspec/specs/queen-rearing-resources/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-16-zasoby-hodowli-matek-zakladki/`.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-16] OpenSpec: archiwizacja skuteczności leczenia warrozy

- Zsynchronizowano deltę `skutecznosc-leczenia-warrozy` do głównego specu `openspec/specs/skutecznosc-leczenia-warrozy/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-16-skutecznosc-leczenia-warrozy/`.
- Zaktualizowano `README.md` (link do specyfikacji) oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-16] Implementacja skuteczności leczenia warrozy

- Odblokowano i zaimplementowano `skutecznosc-leczenia-warrozy`: automatyczny dobór najbliższych pomiarów tej samej metody przed i po zabiegu (jednodniowym lub okresowym), wybór najbliższej pary przy obu metodach oraz wiersze zabiegów ze skutecznością w panelu „Monitorowanie warrozy”.
- Dodano znaczniki zabiegów na wykresie monitorowania warrozy (jednodniowe jako linia z punktem, okresowe jako wyróżniony przedział) z legendą, filtrowaniem po ulu i zakresie dat, obsługą trybu jasnego/ciemnego i tłumaczeniami PL/EN.
- Domknięto przegląd Grill me w dokumentacji OpenSpec, dodano testy Elm i E2E, zaktualizowano `README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `firestore.rules` bez zmian.

## [2026-12-16] OpenSpec: zbiorcze włączanie poławiania pyłku w pasiece towarowej

- Dodano zmianę `zbiorcze-wlaczanie-polawiania-pylku-pasieki-towarowej`: selektor „Poławiacz pyłku dla całej pasieki” i przycisk „Zastosuj do wszystkich uli” w edycji pasieki towarowej, z potwierdzeniem i liczbą uli, zbiorczym zapisem wszystkich uli (także poza paginacją), synchronizacją `pollenTrappingEnabled` i zachowaniem historii pobrań.
- Zaktualizowano `README.md` (sekcja „Planowane”) oraz kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `firestore.rules` bez zmian.

## [2026-12-16] OpenSpec: zakładki Trutowiska / Zapotrzebowanie w widoku trutowsk

- Utworzono zmianę OpenSpec `trutowsk-zakladki-trutowiska-zapotrzebowanie` zamieniającą zwijaną sekcję „Zapotrzebowanie” na dwie zakładki („Trutowiska”, „Zapotrzebowanie”) w widoku listy trutowsk; zaktualizowano główny spec `trutowsk-zapotrzebowanie`, `make test_openspec` przechodzi (76/76).

## [2026-12-16] Implementacja zakładek Trutowiska / Zapotrzebowanie

- Zastąpiono zwijaną sekcję „Zapotrzebowanie” na liście pasieczysk zakładkami „Trutowiska”/„Zapotrzebowanie” (`trutowskActiveTab`, `SetTrutowskActiveTab`, `trutowskoTabs`); usunięto `zapotrzebowanieExpanded` i `ToggleZapotrzebowanieSection`.
- Dodano testy Elm (`TrutowskoTabsTest.elm`) i zaktualizowano E2E `mating-demand.spec.js`; `make elm_test`, `make e2e_test` (170 testów) i `make test_openspec` przechodzą. Zaktualizowano `README.md` oraz lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`.

## [2026-12-16] Reset formularza po zapisie pomiaru warrozy

- Po zapisaniu pomiaru warrozy (`SaveVarroaMeasurement`) pola formularza (`varroaFormMiteCount`, `varroaFormInsertionDate`, `varroaFormRemovalDate`) są resetowane, aby pole liczby roztoczy było puste po zapisie, zgodnie z oczekiwaniem testu e2e.

## [2026-12-16] Naprawa zapisu enablePollenTrapping w bazie dla istniejącego usera

- Dodano pole `enablePollenTrapping` do `jsLoadUserSettings` (odczyt z `users/{uid}`), do `jsSaveUserSettings` (zapis do Firestore), do wartości domyślnych E2E, do nowego dokumentu usera oraz do wysyłki `userSettingsReceived`. Poprawia to brak utraty włączenia poławiania pyłku po odświeżeniu strony.

## [2026-12-16] Naprawa kompilacji elm-test

- Uzupełniono brakujące elementy funkcji poławiania pyłku: pole `pollenTrappingEnabled` w typie `Apiary`, dekoderze i porcie `jsUpdateApiary` oraz pole `editApiaryPollenTrappingEnabled` z wariantem `Msg` i obsługą w `Update/Apiary`.
- Poprawiono cudzysłowy wewnątrz ciągów tłumaczeń w `I18n.Settings` i `Views.Settings`, które przedwcześnie kończyły łańcuchy Elm i uniemożliwiały kompilację.
- `make elm_test` przechodzi (471 testów, 0 nieudanych).

## [2026-12-16] Najwyższa wartość OY na wykresie pyłku

- Maksymalna wartość osi OY wykresu zbiorów pyłku ustawiona na `1.05 * najwyższa ilość pobranego pyłku` (wcześniej `max + 1`), co zostawia 5% zapasu nad najwyższym punktem (`frontend/src/Pollen/Chart.elm:282`).

## [2026-12-16] Automatyczna skuteczność leczenia varrozy w panelu

- Usunięto ręczne formularze przed/po zabiegu oraz sekcję „Skuteczność leczenia” z panelu varrozy.
- Skuteczność liczona automatycznie z dwóch najbliższych pomiarów (przed rozpoczęciem i po zakończeniu zabiegu, ta sama metoda) przez `VarroaTreatment.efficacyForTreatment`.
- Panel wyświetla wiersze per zabieg z datami, pomiarami przed/po i obliczoną skutecznością (`VarroaPanel.elm`).
- Usunięto pola modelu `varroaTreatmentBefore/After*` i wiadomości `UpdateVarroaTreatmentField`, `SaveVarroaTreatmentMeasurement`, `VarroaMeasurementSaved` (`Types/Core.elm`, `Update/Varroa.elm`, `Main.elm`).
- Przetestowano w `VarroaTest.elm` (457 testów, 0 nieudanych) oraz zaktualizowano test e2e `varroa.spec.js`.

## [2026-12-15] E2E: 3 workery lokalnie

- Podniesiono domyślną liczbę workerów Playwright lokalnie z `2` do `3` (`playwright.config.js`; w CI nadal `2`), po wcześniejszym obniżeniu z `4` dla stabilności; zaktualizowano `e2e/README.md`.

## [2026-12-15] E2E: 2 workery zamiast 4 lokalnie

- Obniżono domyślną liczbę workerów Playwright z `4` lokalnie do `2` (`playwright.config.js`, w CI nadal `2`; nadpisanie przez `PLAYWRIGHT_WORKERS`/`PLAYWRIGHT_ARGS` bez zmian), aby ograniczyć flake'i przy równoległym obciążeniu maszyny; zaktualizowano `e2e/README.md`.

## [2026-12-15] Zwalczanie warrozy i włączanie poławiania pyłku — domknięcie implementacji

- Dokończono zmiany `zwalczanie-warrozy-ule-towarowe` i `wlaczanie-polawiania-pylku-pasieki-towarowej`: naprawiono inicjalizację speca E2E zabiegów warrozy (logowanie E2E jak w innych specach komercyjnych) oraz dodano ładowanie notatek leczenia przy wejściu w listę uli towarowych i widok „Do zrobienia” (`jsLoadVarroaTreatments`/`VarroaTreatmentsReceived`, raz na pasiekę w sesji), dzięki czemu krytyczny alert `(!)` niewyjętych pasków działa bez otwierania karty ula.
- Odhaczono zadanie 8 zmiany zwalczania, uzupełniono macierz pokrycia w `e2e/README.md` o scenariusze zabiegów warrozy oraz zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (zwalczanie zaimplementowane 8/8; `skutecznosc-leczenia-warrozy` v2 odblokowana implementacyjnie, blokuje ją tylko własny Grill me `#TO_REVIEW`). `README.md` przejrzano — opisuje obie funkcje zgodne z kodem, bez zmian.

## [2026-12-15] Włączanie poławiania pyłku w pasiece towarowej (`wlaczanie-polawiania-pylku-pasieki-towarowej`)

- Dodano pole `pollenTrappingEnabled` (domyślnie `false` bez migracji) i tick „Włącz poławianie pyłku” / „Enable pollen trapping” (`apiary-pollen-trapping-toggle`) w modalu edycji pasieki towarowej; pola interwałów poławiacza renderowane są tylko przy zaznaczonym ticku w szkicu, a zapis przy wyłączonym ticku zachowuje zapisane interwały i nie blokuje się na ich walidacji.
- Przy wyłączonym ticku ukryte są: podwidok pasieki z wykresem zbiorów, zakładka „Poławianie pyłku”, szybka akcja „Pobrano pyłek”, selektor poławiacza, alert `(!)` i reguła To-Do oraz ładowanie zbiorów pyłku (fallback do podwidoku „Ule” / zakładki „Stan ula i notatki”); dane poławiania i tag `pylek` zostają bez zmian i wracają po włączeniu.
- Dodano testy Elm (dekoder domyślny `false`, bramka `Pollen.Alert`/`DetailTabs`) i E2E w `pollen.spec.js` (ukrycie/przywrócenie powierzchni, zachowanie interwałów 3/5, brak ticka w trutowisku i przy tworzeniu pasieki); zweryfikowano brak wdrożonego `apiary-sharing-between-users`, więc `firestore.rules` bez zmian; zaktualizowano `README.md`, macierz `e2e/README.md` i kolejkę specyfikacji.

## [2026-12-15] Poławianie pyłku w ulu towarowym (`polawianie-pylku-ule-towarowe`)

- Zaimplementowano obsługę poławiania pyłku: szybką akcję „Pobrano pyłek” (100 g, tylko przy ustawionym poławiaczu), 7. tag notatek `pylek` („Pyłek” / „Pollen”, fioletowy, `maxNoteTags = 7`), formularz pobrania pyłku (data ≤ dziś, ilość ≥ 0 g) z odfiltrowaną historią w zakładce „Poławianie pyłku”; pobrania zapisywane są jako notatki `[BeeLog pylek v1]` z polem `pollenCollection == true` i aktualizują `lastPollenCollectionDate`.
- Dodano interwały opróżniania poławiacza w edycji pasieki towarowej (dennicowy domyślnie 2 dni, powałkowy 7 dni, walidacja ≥ 1, dekodery tolerancyjne bez migracji), `pollenTrapSince` zapisywany przy ustawieniu poławiacza oraz alert `(!)` na karcie ula i regułę To-Do po przekroczeniu interwału.
- Dodano podwidok „Poławianie pyłku” pasieki towarowej z wykresem SVG zbiorów (g) per ul, zakresem dat Od/Do, przyciskiem „Cały sezon” (03-01..09-30) i selektorem uli; dodano testy Elm (`PollenTest.elm`) i E2E (`e2e/views/commercial/pollen.spec.js`) oraz zaktualizowano `README.md` i kolejkę specyfikacji.

## [2026-12-15] Zwalczanie warrozy w ulu towarowym (`zwalczanie-warrozy-ule-towarowe`)

- Dodano zakładkę `VarroaTreatmentTab` („Zwalczanie Warrozy” / „Varroa Treatment”) w karcie ula towarowego (`Hive/DetailTabs.elm`, `Types/Core.elm`, `Views/HiveDetail.elm`, `I18n/HiveDetail.elm`) z formularzem „Zabieg” (`Varroa/TreatmentForm.elm`) dla 4 rodzajów leczenia (`Odymianie Apiwarolem`, `Sublimacja kwasu szczawiowego`, `Odparowywanie kwasu mrówkowego`, `Zastosowanie pasków`), dynamicznymi polami i walidacją dat oraz ilości środka.
- Podpięto zapis zabiegu jako notatki w `hives/{hiveId}/notes` z markerem `[BeeLog leczenie v1]`, polem `varroaTreatment: true` i tagiem `leczenie` (`Ports.elm`, `frontend/src/js/notes.mjs`, `Update/Varroa.elm`), odfiltrowaną historię zabiegów w zakładce oraz przycisk „Odnotuj wyjęcie pasków” aktualizujący `stripsRemoved` i `stripsRemovedDate`.
- Dodano krytyczny alert `(!)` dla niewyjętych pasków po terminie (`currentDate > dataDo`) w `Todo/HiveRules.elm` i na karcie ula w `Views/PasieczyskoTowarowe.elm`, a także testy jednostkowe (`frontend/tests/VarroaTreatmentFormTest.elm`) i E2E (`e2e/views/commercial/varroa-treatment.spec.js`).

## [2026-12-15] OpenSpec: włączanie poławiania pyłku w pasiece towarowej (`wlaczanie-polawiania-pylku-pasieki-towarowej`)

- Utworzono propozycję, projekt techniczny, listę zadań i specyfikację `openspec/changes/wlaczanie-polawiania-pylku-pasieki-towarowej/` dla ticka „Włącz poławianie pyłku” (`pollenTrappingEnabled`, domyślnie odznaczony) w ustawieniach pasieki towarowej; przy odznaczeniu ukryta jest cała funkcjonalność poławiania (interwały, podwidok z wykresem, zakładka i szybka akcja w karcie ula, selektor poławiacza, alerty), a dane i tag `pylek` zostają zachowane.
- Przeprowadzono przegląd Grill me (decyzje 1A–4A w `notes_and_questions.md`, brak pytań blokujących), zaktualizowano lokalną kolejkę specyfikacji (`SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`, pozycja po `polawianie-pylku-ule-towarowe`) oraz sekcję „Planowane” w `README.md`; bez zmian w kodzie aplikacji.

## [2026-12-15] OpenSpec: aktualizacja `skutecznosc-leczenia-warrozy` (zablokowana)

- Zaktualizowano zmianę `openspec/changes/skutecznosc-leczenia-warrozy/` o usunięcie formularza 2 pomiarów (przed/po), automatyczny dobór najbliższych istniejących pomiarów tej samej metody przed i po zabiegu (jednodniowym lub okresowym) oraz zaznaczanie zabiegów na wykresie monitorowania warrozy.
- Zapisano stan przeglądu Grill me (`notes_and_questions.md`, `#TO_REVIEW`) i oznaczono zmianę jako **zablokowaną** przez brak zaimplementowanego odnotowywania zabiegów leczenia warrozy (odrębny spec w przygotowaniu); zaktualizowano lokalną kolejkę specyfikacji.

## [2026-12-15] OpenSpec: poławianie pyłku w ulu towarowym (`polawianie-pylku-ule-towarowe`)

- Utworzono propozycję, projekt techniczny, listę zadań i specyfikację `openspec/changes/polawianie-pylku-ule-towarowe/` dla obsługi poławiania pyłku (szybka akcja „Pobrano pyłek” 100 g, tag `pylek`, formularz i historia w zakładce `PollenTab`, interwały opróżniania w ustawieniach pasieki, alert `(!)` i wykres zbiorów 03-01..09-30).
- Przeprowadzono przegląd Grill me (`notes_and_questions.md`), zdjęto `#TO_REVIEW`, zaktualizowano lokalną kolejkę specyfikacji oraz zweryfikowano przez `make test_openspec`.

## [2026-12-14] Archiwizacja i synchronizacja OpenSpec `karta-ula-towarowego-zakladki`

- Zarchiwizowano zmianę `karta-ula-towarowego-zakladki` (`openspec/changes/archive/2026-12-14-karta-ula-towarowego-zakladki`) i zsynchronizowano specyfikacje główne w `openspec/specs/` (w tym utworzono `commercial-hive-detail-tabs`).
- Zaktualizowano akapity `Purpose` specyfikacji opisujących dotychczas zwijane sekcje ula towarowego oraz zaktualizowano `README.md` i lokalną kolejkę specyfikacji.

## [2026-12-14] Maksymalna wartość osi Y wykresu warrozy o 1 większa od maksimum danych

- Zmieniono wyliczanie `yMax` w `frontend/src/Varroa/Chart.elm` z `niceCeil` na `max(największy pomiar, najwyższy widoczny próg alarmowy) + 1` i usunięto nieużywaną funkcję `niceCeil`.
- Zaktualizowano asercje osi Y w `frontend/tests/VarroaTest.elm` i `e2e/views/commercial/varroa.spec.js` oraz dodano test w `VarroaTest.elm` dla pomiaru przewyższającego próg alarmowy.

## [2026-12-14] Naprawa niestabilnych połączeń w testach E2E (`ERR_CONNECTION_REFUSED`)

- Ustawiono jawnie `host: '127.0.0.1'` w `vite.config.mjs` oraz `http://127.0.0.1:${port}` w `playwright.config.js`, aby uniknąć rozbieżności IPv4/IPv6 dla `localhost` powodującej `net::ERR_CONNECTION_REFUSED` podczas pełnego przebiegu `make e2e_test` (158/158 testów E2E przechodzi).

## [2026-12-14] Poprawki monitorowania warrozy: brak ostrzeżeń dla innej metody i pełny opis pod „(i)”

- Usunięto przestarzałą obsługę wariantu `"wszystkie"` z `SelectVarroaChartMethod` (`Update/Varroa.elm`) oraz zaktualizowano podpowiedź przy selektorze metody pasieki (`Views/Modals.elm`, `Views/VarroaPanel.elm`, `I18n/Common.elm`).
- Pomiary zapisane drugą metodą nie zwiększają już licznika pominiętych w `Views/PasieczyskoTowarowe.elm` — komunikat `varroa-ignored-count` wyświetla się wyłącznie dla notatek o nieprawidłowym formacie (`Pominięto N pomiarów o nieprawidłowym formacie.`).
- Rozszerzono dymek ikony `(i)` (`varroa-chart-info` w `Views/PasieczyskoTowarowe.elm`, tłumaczenia w `I18n/CommercialHives.elm`) o opis serii, oczekiwanego podwojenia populacji (3–4 tygodnie), filtrowania legendą oraz interpolowanych progów porażenia; zaktualizowano testy Elm (`VarroaTest.elm`, `LanguageTest.elm`) i E2E (`e2e/views/commercial/varroa.spec.js`).

## [2026-12-14] Zakładki Karty ula towarowego (OpenSpec `karta-ula-towarowego-zakladki`)

- Zastąpiono zwijane sekcje Karty ula towarowego paskiem zakładek (`Views/HiveDetail.elm`, `Hive/DetailTabs.elm`, `Types/Core.elm`, `Navigation.elm`, `Update/Hive.elm`): zawsze obecne „Stan ula i notatki” (korpusy, „Szybka notatka” zamiast „Akcje”, notatki), „Matka” (wyłącznie pola opalitka) i „Ustawienia” (przełączniki funkcji na górze przed „Dane Techniczne”) oraz warunkowe „Ramka pracy”, „Monitorowanie warrozy”, „Ocena” i placeholder „Poławianie pyłku”; ulik weselny zachowuje zwijane sekcje.
- Dodano pola pomocnicze `workFrameCut` (`js/hives.mjs`) i `breedingEvaluation` (`js/notes.mjs`) oraz port `jsLoadHiveSpecialNotes` / `hiveSpecialNotesReceived` (`Ports.elm`, `Main.elm`, `Types/Decoders.elm`, `Update/Notes.elm`, `Update/Varroa.elm`, `Update/BreedingEvaluation.elm`) do wyświetlania odfiltrowanych list notatek z deduplikacją, fallbackiem legacy, stanami ładowania/błędu/ponowienia i odświeżaniem po zapisie lub edycji.
- Dodano tłumaczenia PL/EN (`I18n/HiveDetail.elm`, `I18n/HiveActions.elm`), testy Elm (`HiveSectionsTest.elm`, `LanguageTest.elm`, `VarroaTest.elm`) i E2E (`hive-detail.spec.js`, `hive-list.spec.js`, `work-frame.spec.js`, `varroa.spec.js`, `component-standards.spec.js`, `cross-view-data-sync.spec.js`), a także zaktualizowano `README.md`, `e2e/README.md` i kolejkę specyfikacji.

## [2026-12-14] OpenSpec: zakładki Karty ula towarowego (`karta-ula-towarowego-zakladki`)

- Dodano zmianę OpenSpec zastępującą zwijane sekcje Karty ula towarowego zakładkami wzorowanymi na podwidokach hodowli matek: „Stan ula i notatki” (z „Szybką notatką” zamiast „Akcje”), „Matka”, warunkowe „Ramka pracy”/„Monitorowanie warrozy”/„Ocena” z odfiltrowanymi listami notatek, placeholder „Poławiania pyłku” i „Ustawienia” z tickami funkcji na górze; ulik weselny bez zmian.
- Zaprojektowano pola pomocnicze notatek `workFrameCut` i `breedingEvaluation` (warroza ma już `varroaMeasurement`) z fallbackiem legacy po markerach/tagach, sesyjny stan zakładki z resetem oraz delty do `collapsible-hive-settings`, `akcje-ule-towarowe`, `commercial-hive-work-frame`, `commercial-hive-breeding-evaluation`, `varroa-monitoring` i `ui-ux-hive-detail`; przeprowadzono przegląd Grill me, zaktualizowano kolejkę specyfikacji i sekcję „Planowane” w README. Bez zmian w kodzie aplikacji.

## [2026-12-14] Wykres warrozy: domyślny widok = metoda pasieki, selektor tylko osyp/test pudrowy

- Naprawiono pomijanie pomiarów drugiego rodzaju: domyślny widok wykresu to metoda pasieki (naturalny osyp, chyba że pasieka ma test pudrowy), a nie automatyczne wykrywanie obu metod; usunięto opcję „Obie metody” z selektora podglądu (`Views/PasieczyskoTowarowe.elm`, `Varroa/Chart.elm`).
- Selektor ma teraz tylko dwie opcje: „Naturalny osyp” i „Test pudrowy”; ręczny wybór filtruje pomiary drugiej metody, zmienia jednostkę i progi, a pomiary innej metody są liczone jako pominięte (`Update/Varroa.elm`).
- Gdy pasieka ma osyp i użytkownik ręcznie przełącza na test pudrowy, osyp znika z wykresu i pojawia się komunikat o pominiętych pomiarach; powrót do osyp przywraca osyp i chowa test pudrowy – starsze dane nigdy nie są usuwane, tylko filtrowane w widoku (`Varroa/Chart.elm`).
- Usunięto logikę rysowania kwadratów dla testu pudrowego i dwóch trendów per ul (trend jest teraz tylko jeden, dla aktualnie wybranej metody); zaktualizowano podpowiedź o zmianie metody, specyfikację `varroa-monitoring` (Grill me), README, testy Elm (423) i E2E (10/10).

## [2026-12-14] Selektor podglądu metody na wykresie warrozy

- Dodano selektor podglądu metody (naturalny osyp / test pudrowy) pod legendą linii typów, a nad selektorem uli („Wszystkie”), stylizowany jak przyciski wyboru ula (`varroa-method-selector`, `Varroa/Chart.elm`); przełącza tylko podgląd wykresu — pomiary, jednostkę i progi wybranej metody — bez zmiany zapisanej metody pasieki (reset przy wejściu do podwidoku i zmianie metody pasieki).
- Pomiary niosą teraz metodę z notatek przez payload JS→Elm (`notes.mjs`, dekoder payloadu), więc wykres filtruje serie po metodzie podglądu, a pomiary drugiej metody zwiększają licznik pominiętych (`Views/PasieczyskoTowarowe.elm`); dodano testy Elm i E2E oraz wymaganie w specyfikacji `varroa-monitoring`.

## [2026-12-14] Skuteczność leczenia warrozy (OpenSpec `skutecznosc-leczenia-warrozy`)

- Dodano sekcję „Skuteczność leczenia” w sekcji „Monitorowanie warrozy” karty ula towarowego (`Views/VarroaPanel.elm`, renderowanej z `Views/HiveDetail.elm`): osobne formularze pomiaru przed zabiegiem i po zabiegu dla bieżącej metody pasieki (osyp: daty wkładki i liczba roztoczy; test pudrowy: data, liczba pszczół i liczba roztoczy) oraz wyliczaną procentową redukcję roztoczy z najnowszej pary pomiarów tej samej metody, zaokrągloną do liczby całkowitej (`Varroa/Treatment.elm`, `Update/Varroa.elm`, `Types/Core.elm`).
- Każdy pomiar zapisuje się przez `jsSaveVarroaMeasurement` jako zwykła notatka ula w formacie `[BeeLog warroza v1]` z dodatkową linią `[LECZENIE] przed|po` — bez nowej kolekcji — widoczna w notatkach ula i na wykresie warrozy; pomiar po zabiegu jest zablokowany (przycisk nieaktywny i strażnik w update) do czasu zarejestrowania pomiaru przed, a pomiar przed równy 0 pokazuje, że skuteczności nie da się wyliczyć.
- Dodano tłumaczenia PL/EN nowych etykiet w `I18n/HiveDetail.elm` (oraz brakujące etykiety panelu warrozy w tym plastrze), testy Elm (`VarroaTest` — czysta logika, update i widok; `LanguageTest` — korpus i18n) i scenariusz E2E przepływu przed → po z wynikiem 75% (`e2e/views/commercial/varroa.spec.js`); zaktualizowano README, macierz E2E i kolejkę specyfikacji (`skutecznosc-leczenia-warrozy` oznaczone jako zrobione i usunięte z kolejki).

## [2026-12-14] Progi porażenia warrozą (OpenSpec `progi-warrozy`)

- Dodano globalne progi bezpieczeństwa i alarmowe w `users/{uid}.varroaThresholds` (9 miesięcy III–XI × 2 metody × 2 poziomy, wartości domyślne z wytycznych, tolerancyjny dekoder bez migracji) oraz edytor w sekcji „Monitorowanie warrozy” w Ustawieniach: dwie zwijane tabele, szkic z walidacją (`safe <= alarm`, zakresy, przecinek dziesiętny), jeden zapis „Zapisz progi” i „Przywróć domyślne” tylko dla szkicu (`Varroa/Thresholds.elm`, `Views/Settings.elm`, `Types/{Core,Decoders}.elm`, `settings.mjs`).
- Wykres monitorowania rysuje dla metody bieżącej pasieki interpolowane linie progowe i strefy bezpieczna/ostrzegawcza/ryzyka (przedłużone poza sezon i przez granicę roku), uwzględnia próg alarmowy na osi Y oraz wyjaśnia progi w legendzie i opisie — bez wpływu na serie, trendy, tabelę danych i `ignoredCount` (`Varroa/Chart.elm`).
- Dodano testy Elm (`Varroa/ThresholdsTest`, edytor i wykres w `VarroaTest`, korpusy I18n w `LanguageTest`) i scenariusze E2E edytora progów oraz linii/stref na wykresie; zsynchronizowano delty do specyfikacji głównych `varroa-monitoring` i `settings-and-user`. Zaktualizowano kolejkę specyfikacji (`progi-warrozy` oznaczone jako zrobione i usunięte z kolejki).

## [2026-12-14] Akcje w ulu towarowym (OpenSpec `akcje-ule-towarowe`)

- Dodano sekcję „Akcje” w karcie ula towarowego z pięcioma działaniami: odkład bez matki, odkład z matką, zsyaniec, ścinanie mateczników i miodobranie; etykiety i klucze notatki tłumaczone PL/EN (`Types.Core.elm`, `I18n/HiveActions.elm`, `Views/HiveDetail.elm`).
- Odkład bez matki, odkład z matką i miodobranie otwierają popup z walidacją liczby ramek (≥ 1); zsyaniec i ścinanie mateczników zapisują notatkę bezpośrednio bez popupu; każda akcja tworzy jedną notatkę ze znacznikiem `[BeeLog akcja ula]` i kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]` przez `jsSaveNote` (`Update/HiveActions.elm`, `Ports.elm`).
- Popup wspiera Escape (zamknięcie bez zapisu), powrót fokusu do przycisku otwierającego oraz anulowanie; dodano testy jednostkowe Elm (`HiveActionsTest`) i 7 scenariuszy E2E (`e2e/views/commercial/hive-detail.spec.js`).
- Zaktualizowano kolejkę specyfikacji (`akcje-ule-towarowe` oznaczone jako zrobione i usunięte z kolejki).

## [2026-12-14] Ustawienia — osobna sekcja „Monitorowanie warrozy”, wszystkie sekcje domyślnie zwinięte

- Wyciągnięto globalny przełącznik „Włącz monitorowanie warrozy” z sekcji „Pasieczyska towarowe” do własnej, niezależnie zwijanej sekcji „Monitorowanie warrozy” w Ustawieniach (bezpośrednio po pasieczyskach; ta sama zależność od modułu towarowego, zapis i `data-testid` przełącznika bez zmian) oraz dodano tytuł sekcji PL/EN w `I18n.Settings`.
- Wszystkie sekcje Ustawień są teraz domyślnie zwinięte (też profil publiczny; `expandedSettingsSections = []` w `Main.elm`). Zaktualizowano specyfikacje `settings-and-user` (zapisane Grill me), `ui-ux-settings` i `apiary-public-page-and-directory`, README, kolejkę specyfikacji (korekta 2026-12-14 (6) warrozy) oraz testy E2E Ustawień i profilu publicznego.

## [2026-12-14] Naprawa niestabilnego testu kalendarza hodowli matek (sesja E2E po przeładowaniu)

- Wstrzyknięta w testach sesja E2E (`__E2E_AUTH__`) jest zapisywana przy ładowaniu ustawień i odtwarzana przy starcie aplikacji w trybie `__E2E__` (`frontend/src/js/settings.mjs`, `frontend/src/js/auth.mjs`; czyszczona przy wylogowaniu), dzięki czemu pełne przeładowanie strony (np. HMR Vite) nie wylogowuje użytkownika w trakcie testu — naprawa timeoutu `main-menu-toggle` w `e2e/views/queen-rearing/calendar.spec.js`; setup testu dodatkowo czeka na gotowość portów Elm i widoczność przycisku menu.
- Test trwałości języka (`e2e/views/settings/settings.spec.js`) czyści `__E2E_AUTH__` przed odświeżeniem, zachowując oczekiwanie ekranu logowania w stanie wylogowanym. `make e2e_test`: 140/140.

## [2026-12-13] Podział testów E2E na pliki per widok (OpenSpec `split-e2e-tests-by-view`)

- Rozdzielono monolity E2E na `e2e/views/<grupa>/`, `e2e/cross-cutting/` i współdzielone `e2e/helpers/` (session/factories/csv/navigation); pokrycie OpenSpec spisano w `e2e/README.md` (macierz 358 wymagań).
- Dopisano scenariusze P0 NEW-01…NEW-10 (części NEW-01/NEW-08 odłożone jako luki funkcjonalne aplikacji); suita wzrosła z 121 do 140 testów. Zimne linki `#hive/`/`#ulik/` wymagają teraz przetrwania pendingu do zalogowania (`Update/Data.elm`).

## [2026-12-13] Podział i18n na plastry per widok (OpenSpec `split-i18n-by-view`)

- `frontend/src/I18n.elm` sprowadzono do fasady-kompozytora (122 linie); teksty PL/EN podzielono na plastry `I18n/{Common,Errors,ApiaryList,HiveDetail,Modals,UlikDetail,MatingApiary,CommercialHives,Settings}.elm` z łańcuchem fallbacków plaster→Common→Errors, bez zmiany tekstów (test równoważności 348 gałęzi).

## [2026-12-13] Refactor `Main.elm` — fazy 4–8 i 10–11 ukończone (OpenSpec `refactor-main-module-split`)

- Podzielono `QueenRearing/Domain.elm`, `Views/QueenRearing.elm`, `Views/HiveDetail.elm`, `Todo/Rules.elm`, `frontend/src/index.js` (bootstrap + `js/*.mjs`, pokrycie portów 107/107) i `Types/Core.elm` (hub + `Types/{Language,User,Hive,Ulik,Note}.elm`; Elm nie re-eksportuje nazw, więc importy przepisano mechanicznie). Bez zmiany zachowania; fazę 9 realizuje `split-i18n-by-view`.

## [2026-12-13] Wykres warrozy — legenda linii, oś Od–Do, dymek „i”

- Dodano legendę linii pod wykresem warrozy: próbki linii z podpisami dla pojedynczego pomiaru (kolor = ul), trendu wykładniczego ula (linia przerywana w kolorze ula) oraz — przy wybranym jednym ulu — pasma podwojenia co 3 i co 4 tygodnie; przy nazwie ula w legendzie filtrującej próbkę koloru zastąpiono kawałkiem linii z punktem w kolorze ula.
- Oś X wykresu zaczyna się teraz od daty pola „Od” i kończy na dacie pola „Do” (puste pole = najwcześniejszy/najpóźniejszy pomiar z zakresu; `Varroa.Chart.xAxisRange` z testami Elm).
- Usunięto górne pole „Wybierz ul:” i przycisk „Odśwież” z podwidoku monitorowania (wybór ula odbywa się w legendzie; ponowienie pozostało w komunikacie błędu), a uwagę o zbieraniu pomiarów ze wszystkich uli przeniesiono do dymku ikony „i” (`varroa-chart-info`); zaktualizowano specyfikację `varroa-monitoring`, README, kolejkę specyfikacji (korekta 5) oraz testy Elm/E2E.

## [2026-12-13] Równe odstępy między zakładkami karty ula towarowego

- Usunięto dodatkowy `margin-bottom: 20px` opakowania sekcji „Ustawienia” w karcie ula towarowego (`frontend/src/Views/HiveDetail.elm`), przez który odstęp między „Ustawieniami” a kolejnymi rozwijanymi zakładkami był większy niż między „Przegląd do oceny” a „Monitorowaniem warrozy”; teraz wszystkie te odstępy wynoszą 10px z marginesu `Ui.collapsibleSection`. Dodano test E2E mierzący oba odstępy (`boundingBox` przełączników sekcji).

## [2026-12-13] Refactor `Main.elm` — faza 3: handlery `Update/*` podłączone (OpenSpec `refactor-main-module-split`)

- Podłączono handlery `Update/*` do routera `updateModel` w `Main.elm`: ramiona przepisano 1:1 z dotychczasowego `updateModel` (266 komunikatów, każdy w dokładnie jednej domenie, w tym nowe `Update.BreedingEvaluation`, `Update.Varroa` i `Update.QueenRearingFilters`); `Main.elm` z 5748 do 951 linii, `Navigation.navigateToView`/`pushPathCmd`, `ModelSync.applyHiveFrameTypeDelta` i `QueenRearing.Forms` wydzielone bez importów cyklicznych. Zachowanie aplikacji bez zmian; `make elm_test` 317/317.
- Zaktualizowano artefakty zmiany i kolejkę specyfikacji: faza 9 (I18n per język) oznaczona jako zastąpiona przez `split-i18n-by-view`; fazy 4–8, 10–11 pozostają osobno zatwierdzane. README przejrzane — refactor wewnętrzny, bez potrzeby aktualizacji.

## [2026-12-13] Domyślny zakres dat monitorowania warrozy: marzec–listopad

- Domyślny zakres dat filtra wykresu warrozy to teraz od 1 marca do 30 listopada bieżącego roku (sezon pszczelarski). Zakres ustawia się automatycznie przy pierwszym otwarciu podwidoku „Monitorowanie warrozy” dla danej pasieki.

## [2026-12-13] Wykres warrozy — czytelne osie z wartościami i linia trendu

- Doprecyzowano rysowanie osi wykresu warrozy: dodano dolną linię osi X, pogrubiono podpisy „Dzień pomiaru” i „Liczba roztoczy (jednostka)”, a wartości podziałek (daty pomiarów na osi X oraz liczby roztoczy na osi Y) oznaczono identyfikatorami `varroa-axis-x-tick`/`varroa-axis-y-tick`.
- Przerywana linia trendu wykładniczego per ul (2,5 px, `varroa-trend-line` z `data-hive-id`) jest opisana w tekście pod wykresem; dodano asercje E2E dla podpisów osi, wartości ticków i obecności trendu. Specyfikacja `varroa-monitoring` bez zmian merytorycznych (wymóg trendu i osi już ją obejmował), README przejrzane bez potrzeby aktualizacji.

## [2026-12-13] Kolor stanu ulika na liście trutowiska

- Napis stanu ulika weselnego na liście w widoku trutowiska używa teraz tego samego badge'a (`statusBadge`/`statusColors`) co podgląd pojedynczego ulika, więc ma identyczny kolor stanu (np. czerwony B, żółty M/N, zielony UNC) przy zachowanym czytelnym kontraście tekstu.
- Dodano test E2E sprawdzający, że kolor stanu na karcie listy i w podglądzie ulika jest taki sam.

## [2026-12-13] Wykres warrozy — zakres dat Od/Do i podpisy osi

- Dodano nad wykresem warrozy pola „Od” i „Do” filtrujące punkty, trendy, legendę i tabelę danych po dniu pomiaru (granice włącznie, puste pole = brak ograniczenia, walidacja zakresu „od ≤ do”, przycisk „Wyczyść”; zakres jest stanem sesyjnym i resetuje się przy zmianie pasieki/podwidoku).
- Podpisano osie wykresu zgodnie z ich znaczeniem: oś X „Dzień pomiaru” (etykiety dat z rokiem), oś Y „Liczba roztoczy” z jednostką metody; zaktualizowano testy Elm i E2E, specyfikację `varroa-monitoring`, README i kolejkę specyfikacji (korekta 4).

## [2026-12-13] Monitorowanie warrozy — domknięcie wykresu, walidacji i dostępności

- Uzupełniono wykres warrozy o „ładny” zakres osi Y, siatkę i etykiety dat/wyniku z jednostką metody, responsywny `viewBox` (bez przewijania na 375 px), nieaktywne wpisy legendy dla uli bez pomiarów oraz podsumowanie czasu podwojenia; wszystkie teksty wykresu są tłumaczone PL/EN.
- Dodano walidację dat pomiaru (poprawna data, brak dat z przyszłości), wspólny moduł `Varroa.Measurement` do formatowania i parsowania notatek (round-trip, przecinek dziesiętny, uszkodzone notatki) oraz cache odczytu pomiarów per pasieka.
- Dodano `role="img"` z tekstowym opisem i ukrytą tabelę danych dla czytników ekranu, a także testy Elm i E2E dla nowych zachowań.

## [2026-12-13] Monitorowanie warrozy — włączenie ula zapisuje się bez pierwszego pomiaru

- Naprawiono brak utrwalania flagi „Monitorowanie warrozy” ula towarowego: `mapHiveDoc` w `frontend/src/index.js` nie przekazywał pola `varroaMonitoringEnabled` z Firestore do Elm, więc każdy snapshot (odświeżenie listy uli po zapisie lub nawigacji) wracał z wartością `false` i sekcja pomiaru znikała. Pole jest teraz mapowane analogicznie do `breedingEvaluationEnabled`, więc włączenie w ustawieniach ula zapisuje się od razu, niezależnie od tego, czy ul ma już pomiar.
- Dodano testy regresji: dekoder flagi i jej przełączenie bez pomiaru w Elm (`VarroaTest`) oraz E2E „enabling varroa monitoring for a hive persists without a measurement” (włączenie, zapis w stanie, powrót do karty ula i przeładowanie strony — bez żadnej notatki pomiarowej).

## [2026-12-13] Tag „Do zrobienia” (TODO) na notatkach uli towarowych

- Dodano szósty standardowy tag notatek `todo` („Do zrobienia”/„To do”, pomarańczowy) do pickera `#`; limit tagów notatki wzrósł z 5 do 6, a aliasy „To do”/„Do zrobienia” normalizują się do `todo`.
- Karta ula towarowego pokazuje pomarańczowy wykrzyknik, dopóki choć jedna notatka ma tag `todo`; każda taka notatka generuje wpis informacyjny na liście To-Do (`Do zrobienia: <ul>`, klikalny do karty ula), a usunięcie tagu znika z listy i z karty.
- Zaktualizowano testy Elm (`NoteTagsTest`, `TodoTest`) i E2E (`note-tagging`, nowy `hive-note-todo-tag`), specyfikacje `hive-note-tagging`/`ui-ux-hive-detail`/`ui-ux-todo-view` + nową capability `hive-note-todo-tag`, README i lokalną kolejkę specyfikacji.

## [2026-12-13] Monitorowanie warrozy — wybór metody oceny w karcie rodziny (ula)

- Dodano wybór metody oceny porażenia warrozą bezpośrednio w sekcji „Monitorowanie warrozy” karty ula towarowego („Metoda oceny porażenia warrozą rodziny”: „Naturalny osyp (szt./dzień)” albo „Test pudrowy (roztocze na 100 pszczół)”); wybór zapisuje od razu metodę wspólną dla pasieki, przełącza pola formularza tego ula i czyści podgląd wyniku, a podpowiedź przy przełączniku w Ustawieniach wskazuje oba miejsca wyboru. Poprzednio w karcie ula była tylko statyczna etykieta metody, a wybór wymagał otwarcia edycji pasieki.
- Dodano komunikat `SetApiaryVarroaMethod` (normalizacja do `osyp`/`na100pszczol`, blokada dla trutowiska) w `Main.elm` i `Update.Apiary`; zaktualizowano testy Elm i E2E (wybór metody w karcie ula) oraz specyfikacje `monitorowanie-warrozy` i delta-spec warrozy.

## [2026-12-13] Monitorowanie warrozy — wybór metody pudrowej w edycji pasieki

- Dodano brakujący selektor metody pomiaru warrozy do okna edycji pasieczyska towarowego (✏️ na liście pasieczysk): „Naturalny osyp (szt./dzień)” albo „Test pudrowy (roztocze na 100 pszczół)”, wspólny dla wszystkich uli pasieki, domyślnie osyp i ukryty dla trutowiska; po wyborze testu pudrowego formularz pomiaru w karcie ula pokazuje datę, liczbę pszczół i liczbę roztoczy. Przy przełączniku monitorowania w Ustawieniach dodano podpowiedź, gdzie wybiera się metodę.
- Uporządkowano zapis metody: wartość jest normalizowana do `osyp`/`na100pszczol` w dekoderze pasieki i w `jsUpdateApiary` (`index.js`), a martwy moduł `Update.Apiary` nie nadpisuje już metody pustym stringiem; dodano test E2E wyboru metody pudrowej i uzgodniono główną specyfikację `monitorowanie-warrozy` z decyzją „metoda na pasiekę”.

## [2026-12-13] Monitorowanie warrozy — pomiar w karcie ula, wykres ze wszystkich uli pasieki

- Przeniesiono formularz nowego pomiaru warrozy z podwidoku pasieki do zwijanej sekcji „Monitorowanie warrozy” w karcie ula towarowego (jak sekcja „Ustawienia”): sekcja dotyczy tylko otwartego ula, jest widoczna przy globalnym włączeniu monitorowania i fladze tego ula, pola dostosowują się do metody pasieki (osyp: data włożenia/wyjęcia wkładki i liczba roztoczy; test pudrowy: data, liczba pszczół i liczba roztoczy), a zapis tworzy notatkę pomiarową tego ula.
- Podwidok „Monitorowanie warrozy” pasieczyska towarowego zawiera już tylko wykres, który zbiera pomiary ze wszystkich uli tej pasieki niezależnie od bieżącej flagi ula; zakładka jest widoczna przy samym globalnym włączeniu monitorowania.
- Naprawiono zerwane działanie wykresu i zapisu: podłączono subskrypcję `varroaMeasurementsReceived` z dekoderem ładunku, dodano callback `varroaMeasurementSaved` czyszczący formularz, odświeżający notatki ula i cache wykresu, ładowanie pomiarów przy wejściu do podwidoku, klikalną legendę i przycisk odświeżenia wykresu, czyszczenie filtra przy wyborze „Wszystkie ule” oraz zapisywanie/odczytywanie `enableVarroaMonitoring` w `index.js` (prod i E2E); dodano testy Elm (`VarroaTest`) i E2E (`e2e/varroa-monitoring.spec.js`) oraz zaktualizowano OpenSpec, kolejkę specyfikacji i README.

## [2026-12-13] Ustawienia pytań formularza oceny hodowlanej jako jedna pod drugą

- W formularzu „Przegląd do oceny” pola i pytania (data przeglądu, ocena ogólna, rekomendacja oraz każde pytanie w sekcjach) są teraz wyświetlane jedna pod drugą, bez układu w kolumnach — usunięto układ `sm:grid-cols-2` w `frontend/src/Views/HiveDetail.elm`.

## [2026-12-13] Refaktoryzacja Main.elm — wyekstrahowano moduły Update/* (faza 3)

- Podzielono monolityczny `updateModel` w `Main.elm` na 12 modułów w `frontend/src/Update/`:
  `System`, `Trello`, `Public`, `Auth`, `Settings`, `Data`, `QueenRearing`,
  `Apiary`, `Hive`, `Korpus`, `Ulik`, `Notes` (całkowicie ~3000 linii kodu)
- `Main.elm` deleguje teraz do routerów w `Update.*` zamiast obsługiwać ~130 wariantów `Msg` inline
- Naprawiono podpisy portów, niezgodności typów i wywołania funkcji pomocniczych (QueenDomain, Hive.Korpus)
- Wszystkie testy przechodzą: 282 testy jednostkowe, 114 testy E2E, 71 kontroli OpenSpec

## [2026-12-13] Naprawa flaky testów E2E zależnych od strefy czasowej

- W `commercial-hive-breeding-evaluation.spec.js` i `commercial-hive-work-frame.spec.js` zastąpiono daty UTC (`toISOString()`) lokalnymi datami kalendarzowymi zgodnymi z aplikacją (`frontend/src/index.js`): naprawia 5 testów padających po lokalnej północy (domyślna data oceny, walidacja daty przyszłej, zakres/nazwa eksportu CSV oraz granica „więcej niż 7 dni” ramki pracy).

## [2026-12-13] Naprawa builda produkcyjnego — usunięto `Debug` z wykresu warrozy

- Zastąpiono `Debug.todo` w `Varroa/Chart.elm` (`safeIndex`) bezpiecznym wariantem z wartością zapasową i usunięto import `Debug`, dzięki czemu kompilacja Elm z flagą `--optimize` (vite-plugin-elm) przechodzi; indeks spoza palety kolorów zwraca teraz kolor domyślny zamiast przerywać działanie.

## [2026-12-12] Ocena hodowlana uli towarowych — pełna implementacja

- Dokończono formularz „Przegląd do oceny” (23 pytania w 5 sekcjach z typowanymi kontrolkami, powtarzalne pożytki Q17 z sumą, wykluczające się objawy chorób Q20, walidacja pól i pary Q21) oraz zapis jednym potwierdzeniem (`jsSaveBreedingEvaluation`) zwykłej notatki organizowanej parserem/eksporterem w `Hive/BreedingEvaluation.elm`.
- Dodano eksport CSV ocen: dialog zakresu dat per-ul i dla wszystkich oznaczonych uli towarowych (Ustawienia), pobieranie notatek portem `jsLoadBreedingEvaluationNotes`, sortowanie/filter po dacie przeglądu, polskie/angielskie nagłówki i nazwy plików.
- Zsynchronizowano delta specs do głównych specyfikacji i zarchiwizowano zmianę `commercial-hive-breeding-evaluation`; dodano testy jednostkowe (`BreedingEvaluationTest`) i E2E (`commercial-hive-breeding-evaluation.spec.js`); `make test_all` zielony.

## [2026-12-12] Monitorowanie warrozy — wykres, trendy i podwidok pasieki towarowej

- Zaimplementowano monitorowanie warrozy (OpenSpec `varroa-monitoring-chart`): globalny i per-ul opt-in, metodę pomiaru wspólną dla pasieki (naturalny osyp / test pudrowy), obliczanie wyniku, zapis pomiaru jako notatki ula oraz podwidok z wykresem SVG, wykładniczymi trendami, pasmem 3–4 tygodni i filtrującą legendą.
- Zaktualizowano `Types/Core.elm` (pola `varroaMonitoringEnabled`, `varroaMonitoringMethod`, `enableVarroaMonitoring`, `CommercialHiveSubView`, pola modelu i 18 wariantów `Msg`), `Types/Decoders.elm`, `Ports.elm`/`index.js` (porty `jsSaveVarroaMeasurement`/`jsLoadVarroaMeasurements`, parser notatek), `ModelSync.elm`, `Main.elm` (obsługa wiadomości, inicjalizacja, `UserSettingsReceived`, `NavigateTo`), `Views/Settings.elm` (przełącznik globalny), `Views/HiveDetail.elm` (checkbox per ul), `Views/PasieczyskoTowarowe.elm` (przełącznik podwidoków + widok wykresu), nowe moduły `Varroa.Measurement` i `Varroa.Chart`, `I18n.elm` (teksty PL/EN).
- Zaktualizowano kolejkę OpenSpec (`SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`): zmienną `varroa-monitoring-chart` oznaczono jako zaimplementowaną, starą propozycję `monitorowanie-warrozy-ule-towarowe` jako zastąpioną.

## [2026-12-12] OpenSpec: podział I18n na moduły per widok

- Dodano zmianę `split-i18n-by-view`: podział monolitu `I18n.elm` (608 linii, 146 pól, ~298 gałęzi `localizeText`) na plastry per widok (`I18n/<View>.elm` + `Common`/`Errors`) spinane fasadą-kompozytorem, z mapą własności pól i literali w `design.md`; zastępuje fazę 9 `refactor-main-module-split`, bez zmiany tekstów PL/EN.
- Zaktualizowano kolejkę specyfikacji (`SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`): wpis zmiany, zastąpienie fazy 9, kolejność sekwencyjna względem `refactor-model-by-views` i ścieżka krytyczna.

## [2026-12-12] Analiza i aktualizacja OpenSpec: udostępnianie pasieczysk między użytkownikami

- Przeprojektowano `apiary-sharing-between-users` na model pól `memberEmails`/`memberRoles` w dokumencie pasieczyska: jeden `get()` w regułach na operację, zero dodatkowych odczytów, brak nowego indeksu i brak migracji; rola `editor` może zmieniać wszystkie ule i uliki udostępnionego pasieczyska.
- Dodano deltę `firestore-access-control` (rozszerzenie dostępu właściciela o role współpracowników, zniesienie zakazu współpracy) oraz zaktualizowano zadania, notatki grill-me i kolejkę OpenSpec.

## [2026-12-12] Ocena hodowlana uli towarowych — początek implementacji

- Dodano domyślnie wyłączone ustawienia globalne i per-ul oraz podstawową zwijaną formę zapisującą przegląd jako zwykłą notatkę.
- Zaktualizowano kolejkę OpenSpec; walidacja, pełny formularz i eksport CSV pozostają do implementacji.

## [2026-12-12] Archiwizacja OpenSpec: multi-page-routing

- Zsynchronizowano delta specs zmiany do głównych specyfikacji (nowa capability `url-routing` oraz zmodyfikowane wymagania historii nawigacji i routingu przeglądarki w `main-navigation`) i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-12-multi-page-routing`; zaktualizowano kolejkę specyfikacji i link do specyfikacji routingu w README.

## [2026-12-12] Odświeżanie To-Do i innych widoków po przejściach między listami, szczegółami i pasiekami

- Zweryfikowano pozostałe przejścia (To-Do → szczegóły ulika/ula → powrót, lista ulików → To-Do, lista pasiek, Analiza, Wstecz przeglądarki): wszystkie korzystają ze zsynchronizowanego cache modelu i tych samych portów ładujących, więc zmiany stanu oraz dodanie/usunięcie ulika/ula są widoczne od razu, bez przeładowania strony.
- Naprawiono wyścig w pobieraniu szczegółów pasiek dla To-Do/Analizy (`fetchChildrenForApiary`): odpowiedź zapytania sprzed commitu transakcji nie cofa już optymistycznej zmiany pola ani pomija świeżo utworzonego dziecka — nakładane są zapisy w trakcie (`pendingChildWrites`) i lokalnie utworzone elementy (`pendingCreatedChildren`), jak w subskrypcji listy.
- Dodano testy E2E: zmiana stanu ulika z poziomu To-Do usuwa zadanie po powrocie, a usunięcie ulika z listy usuwa je z To-Do po przejściu przez menu (bez przeładowania).

## [2026-12-12] Natychmiastowe odświeżanie listy ulików weselnych po dodaniu i usunięciu

- Naprawiono nieodświeżanie listy ulików weselnych (oraz analogicznie uli towarowych) po dodaniu/usunięciu bez przeładowania strony: strażnik niezmienionej sygnatury subskrypcji listy (`subscribeChildList`) sprawiał, że wymuszone ponowne subskrypcje po zapisie były pomijane, a odświeżenie zależało od zdarzenia listenera `onSnapshot`, które nie zachodzi, gdy nowy element wykracza poza bieżącą stronę zapytania lub usunięty istniał tylko w lokalnym `pendingCreatedChildren`; dodawanie, usuwanie i przenoszenie ulika/ula wymusza teraz świeży snapshot (nadal z nakładką zapisów w trakcie), bez zmiany stronicowania.
- Dodano testy E2E: nowy ulik weselny pojawia się od razu po dodaniu i znika od razu po usunięciu (także po przekroczeniu granicy strony) oraz identyfikatory `data-testid` przycisków usuwania ulika.

## [2026-12-12] Routing URL: Browser.application, Route.elm i strona 404

- Główna aplikacja przeszła z `Browser.element` na `Browser.application` z parsowaniem trasy przez `Url.Parser` w nowym `frontend/src/Route.elm`: trasy publiczne (`/`, `/login`, `/nasze-pasieki`, `/<slug>`) oraz nowy schemat panelu (`/panel/…`) dla widoków zalogowanych; nieznane URL-e renderują stronę 404 (`Views/NotFound.elm`), a `Main` wybiera stronę przez unię `Page` delegującą do modułów `Views/*` i ustawia tytuł dokumentu per strona.
- Nawigacja wpisała się w URL: lejek `applyNavigation` robi `pushUrl`/`replaceUrl`, wewnętrzne linki `<a>` obsługuje `LinkClicked`, a browser Wstecz/Dalej (`UrlChanged`) odtwarza widok, zachowując dotychczasową historię powrotów (cap 20) i wszystkie fallbacki; usunięto flagi `initialHash`/`initialPath`, porty `pathChanged`/`jsNavigatePublicPath`, moduł `PublicRoutes` i maszynerię public-path w `index.js` (hash deep-linki NFC działają bez zmian, odczyt z `url.fragment` i portu `hashChanged`).
- Pełne per-stronowe modele TEA (`Page/<Name>.elm` z własnym init/update) odroczono do czasu po zmianie `refactor-model-by-views` (decyzja grill-me, wariant A); testy: nowy `RouteTest`, scenariusze `UrlChanged` w `NavigationTest`, zaktualizowany test E2E trwałości języka (refresh odtwarza trasę `/panel/ustawienia`).

## [2026-12-12] Archiwizacja OpenSpec: commercial-hive-work-frame

- Zsynchronizowano delta specs zmiany do głównych specyfikacji (nowa capability `commercial-hive-work-frame` oraz wymaganie alertu zaległego wycięcia ramki pracy w `todo-view-issues-navigation`) i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-12-commercial-hive-work-frame`; zaktualizowano kolejkę specyfikacji i linki do specyfikacji ramki pracy w README.

## [2026-12-12] Archiwizacja OpenSpec: commercial-hive-note-tagging

- Zsynchronizowano delta specs zmiany do głównych specyfikacji (nowa capability `hive-note-tagging` oraz wymagania tagów notatek w `ui-ux-hive-detail`) i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-12-commercial-hive-note-tagging`; zaktualizowano kolejkę specyfikacji i link do specyfikacji tagowania w README.

## [2026-12-11] Naprawa cofania edycji uli i ulików po powrocie z widoku szczegółów

- Snapshoty Firestore sprzed commitu transakcji nie nadpisują już optymistycznie zmienionego stanu ulika ani ula na liście i w szczegółach: niezmienione zapytania list uli, ulików i notatek zachowują istniejący listener zamiast re-subskrypcji przy każdej nawigacji, a pola zapisów w trakcie (zmiany stanu i konfiguracji, pojedyncze pola, nazwy, kolejność, ramka pracy) nakłada się na snapshoty do czasu potwierdzenia przez serwer; po błędzie zapisu lista odświeża się do potwierdzonego stanu serwera.
- Payload pasieczysk z licznikami (puste listy dzieci) nie czyści już cache uli i ulików w modelu Elm, dzięki czemu nawigacja między widokami pokazuje bieżące dane bez odświeżania strony.

## [2026-12-11] Podział bundla Vite i lazy-load bibliotek widoku publicznego

- Zastąpiono zdeprecjonowane `build.rollupOptions` przez `build.rolldownOptions.output.codeSplitting` (Vite 8/Rolldown) z grupami chunków `firebase-firestore`, `firebase-auth`, `firebase-analytics`, `firebase` i `vendor`, żeby biblioteki miały własny hash cache'owany niezależnie od kodu aplikacji; podniesiono `chunkSizeWarningLimit` do 600 kB, bo monotoniczne chunki Elm (~496 kB) i wstępnie bundlowany `@firebase/firestore` (~503 kB, gzip ~154 kB) nie dadzą się podzielić bez zmiany architektury.
- Leaflet (z CSS) oraz `marked`/`DOMPurify` ładują się teraz przez dynamiczny `import()` dopiero przy inicjalizacji mapy katalogu publicznego i renderowaniu Markdown profilu publicznego, zamiast wchodzić w początkowy chunk — build dev i prod nie zgłaszają już ostrzeżenia o chunkach >500 kB, a początkowy JS zmalał z jednego pliku 1,34 MB do chunków startowych ~1,10 MB (reszta doczytuje się leniwie na widokach publicznych).

## [2026-12-11] OpenSpec: refactor modelu według widoków

- Dodano zmianę `refactor-model-by-views` (proposal/design/spec/tasks + grill-me): zachowujący zachowanie refactor płaskiego `Model` Elm (167 pól w `Types/Core.elm`) na 13 nazwanych plastrów `shell`/`data`/`config` + per widok/obszar, z pełną mapą własności pól, decyzjami grill-me (plastry zagnieżdżone, wspólny cache `data`, start po fazach 0–3 splitu modułu `Main`) oraz fazami migracji per plaster z bramkami `make elm_test`/`make e2e_test`; zaktualizowano lokalną kolejkę specyfikacji.

## [2026-12-11] OpenSpec: podział testów E2E na widoki

- Dodano zmianę `split-e2e-tests-by-view` (proposal/design/spec/tasks + grill-me): podział 18 plików E2E na pliki per widok (`ViewState`/podwidoki hodowli matek) w `e2e/views/<grupa>/` + `cross-cutting/` + współdzielone `helpers/`, powiązanie testów ze scenariuszami OpenSpec adnotacjami i macierzą pokrycia w `e2e/README.md` oraz reguła dopisywania testów E2E przy zmianach widoków.
- Zaproponowano katalog dodatkowych scenariuszy NEW-01…NEW-26: P0 (walidacja formularzy, wylogowanie, nieznane trasy i zimne wejścia NFC, stany puste, propagacja progów ustawień i metody hodowli), P1 (Escape/fokus, paginacja, responsive PL/EN/dark per widok, To-Do per źródło reguły) i P2 bramkowane aktywnymi zmianami funkcjonalnymi; zaktualizowano kolejkę specyfikacji (plik lokalny, ignorowany przez git).

## [2026-12-11] Rozszerzenie speca refactoru o pozostałe duże moduły

- Rozszerzono zmianę `refactor-main-module-split` o fazy 5–11 opisujące wszystkie wcześniej sugerowane refactorinngi: podział `QueenRearing/Domain.elm`, `Views/QueenRearing.elm`, `Views/HiveDetail.elm`, `Todo/Rules.elm`, `I18n.elm`, `frontend/src/index.js` oraz (bramkowaną osobną zgodą) `Types/Core.elm` — z mapami funkcji→moduł w `design.md`, wymaganiami i scenariuszami w `spec.md` oraz zadaniami w `tasks.md`; zaktualizowano też lokalną kolejkę specyfikacji.

## [2026-12-11] Nowy ul widoczny od razu po dodaniu

- Po zatwierdzeniu formularza nowy ul jest dołączany do aktywnego wyniku listy, także gdy wypada poza pełną stronę; bieżące stronicowanie pozostaje bez zmian.
- Dodano test E2E z pełną pierwszą stroną uli.

## [2026-12-11] Usunięty ul znika od razu z listy

- Po usunięciu ula odśwież aktywny wynik listy i usuń lokalnie dołączony wpis, bez zmieniania stronicowania.
- Rozszerzono test E2E o usunięcie ula spoza pełnej pierwszej strony.

## [2026-12-11] Synchronizacja danych ula i ulika po powrocie

- Nawigacja po edycji szczegółów korzysta ze zsynchronizowanej kopii pasieczyska, zachowując pozostałe ule i uliki.
- Dodawanie i usuwanie ulików poza limitem strony aktualizuje listę bez zmiany stronicowania; dodano testy powrotu po edycji matki ula i ulika.
- Zresetowano stan stronicowania przy zmianie pasieczyska i poprawiono hydratację widoku po deep linku.

## [2026-12-11] OpenSpec: refactor modułu Main

- Dodano zmianę `refactor-main-module-split` (proposal/design/spec/tasks + grill-me): fazowy, zachowujący zachowanie podział `frontend/src/Main.elm` (7001 linii) na `Ports`, moduły widoków `Views/*`, handlery `Update/*` oraz helpery `Navigation`/`Analytics`/`ModelSync`/`Hive.*`/`Ordering`, z budżetami linii i bramkami `make elm_test`/`make e2e_test` per faza.
- Wskazano kolejnych kandydatów na krótsze moduły jako osobne zmiany: `QueenRearing/Domain.elm` (2523 linie), `Views/QueenRearing.elm` (1647) i `frontend/src/index.js` (3459); zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik lokalny, ignorowany przez git).

## [2026-12-11] Synchronizacja zmian między widokami uli i ulików

- Synchronizuj snapshoty i lokalne edycje z projekcją pasieczyska, odświeżaj widoki To-Do/Performance oraz czyść stare listy przy nawigacji między pasiekami.
- Po błędzie zapisu uli lub ulików pokaż komunikat i ponownie wczytaj aktywny zakres; dodano E2E zmiany stanu ulika i powrotu do listy bez przeładowania.

## [2026-12-11] Korekta tagowania notatek: tylko standardowe, kolory, picker `#`

- Usunięto tagi własne i tag „Inne” oraz edytory tagów z formularza tworzenia i edycji notatki; dostępne jest pięć tagów standardowych, każdy z własnym kolorem (Warroza czerwony, Karmienie ciemnozielony, Matka jasnoniebieski, Przegląd żółty, Leczenie niebieski).
- Tag dodaje się wyłącznie do istniejącej notatki: przycisk `#` na karcie otwiera picker z tagami możliwymi do dodania, kliknięcie tagu dodaje go od razu, `X` zamyka listę; kliknięcie chipa tagu na notatce usuwa tag. Chipy są małe i zgrabne (małe paddingi, bez marginesów wokół napisów), także w trybie ciemnym i przy 375 px.
- Zaktualizowano wymagania OpenSpec (`commercial-hive-note-tagging`), testy jednostkowe Elm i E2E (`e2e/note-tagging.spec.js`) oraz kolejkę specyfikacji.

## [2026-12-11] Zwijana sekcja „Ramka pracy”

- Sekcja „Ramka pracy” w karcie ula towarowego jest teraz zwijana jak „Ustawienia” (domyślnie zwinięta, z licznikiem `∨`/`∧`), pozostając poza sekcją ustawień; zaktualizowano scenariusze E2E.

## [2026-12-11] Tagowanie notatek uli

- Notatki w kartach wszystkich uli mają opcjonalną listę tagów zapisywaną w istniejącym dokumencie notatki (bez nowej kolekcji, reguł ani indeksów Firestore); stare notatki bez pola `tags` działają bez migracji.
- Edytor tagów przy tworzeniu i edycji notatki: 6 tagów standardowych (Warroza/Karmienie/Matka/Przegląd/Leczenie/Inne, etykiety PL/EN przy stabilnych kluczach) oraz tagi własne (przycinane, do 24 znaków, maks. 5 na notatkę, deduplikacja bez wielkości liter, wpisy pasujące do standardu zamieniane na tag standardowy).
- Pasek filtrów w sekcji „Notatki” (jeden tag albo „Wszystkie”, filtrowanie wczytanych notatek, „Pokaż więcej” zachowuje filtr, reset przy zmianie ula), chipy tagów na kartach notatek ustawiające filtr, stan pusty filtra oraz dostępność (aria-pressed, fokus, cele 44 px, tryb ciemny); testy jednostkowe Elm (`NoteTagsTest`) i E2E (`e2e/note-tagging.spec.js`).

## [2026-12-11] Ramka pracy w uliach towarowych

- Dodano flagę „Używa ramki pracy” w ustawieniach karty ula towarowego oraz panel wycięcia sekcji (podpowiedź cyklu 1–2–3, data domyślnie dzisiejsza, walidacja daty przyszłej) zapisujący notatkę z tagiem „Ramka pracy” i znacznikami `[SEKCJA]`/`[DATA]`.
- Dodano pole `tags` do zapisu notatek (`jsSaveNote`/`jsUpdateNote`) oraz nowy port `jsCutWorkFrameSection` aktualizujący stan ula po skutecznym zapisie; wyłączenie flagi zachowuje historię i wznawia cykl po ponownym włączeniu.
- Dodano krytyczny alert To-Do `work-frame-overdue` po ponad 7 dniach od ostatniego wycięcia (lub od włączenia przed pierwszym wycięciem) z terminem odniesienie + 7 dni, wraz z testami jednostkowymi i scenariuszami E2E.

## [2026-12-11] Nowe pasieczysko widoczne na liście bez odświeżania strony

- Naprawiono brak natychmiastowego pojawiania się nowo dodanego pasieczyska na liście: po zalogowaniu widok listy nie był deklarowany jako aktywny (klucz `apiaries`), więc subskrypcja `onSnapshot` mogła zostać zwolniona; dodatkowo handler tworzenia oczekuje teraz listę po zapisie jawnie (jak w trybie E2E), a błąd listenera zwalnia subskrypcję zamiast zostawiać martwą.
- Nowe pasieczysko otrzymuje `order` równy liczbie istniejących pasieczysk (dopisywane na końcu listy) zamiast zawsze `0`.

## [2026-12-11] Fix E2E tests - remove incorrect back button clicks after login

- Fixed E2E tests that incorrectly expected a "← Powrót" button after login. The app goes directly to `ApiariesView` (showing "Twoje Pasieczyska") after authentication, without an intermediate view with a back button.
- Updated test files: `e2e/login-and-settings.spec.js` (3 tests), `e2e/privacy-and-consent.spec.js` (4 tests), `e2e/responsive-layout.spec.js` (1 test), `e2e/mating-apiaries.spec.js` (13 tests).

## [2026-12-10] Strona zadań jako pierwszy ekran po zalogowaniu

- Po zalogowaniu aplikacja otwiera widok "Zadania do zrobienia" (`TodoView`) zamiast listy pasieczysk (`ApiariesView`); dane ładują się asynchronicznie i zadania są odświeżane po chegada danych.
- Poprawiono testy E2E: po zalogowaniu nawigacja z widoku zadań do listy pasieczysk przez przycisk powrotu (zamiast bezpośrednio do widoku towarowego), co pozwala na wybór typu pasieczyska przy tworzeniu; zaktualizowano asercje nagłówków i nawigacji we wszystkich specach E2E.

## [2026-12-10] VITE_FIREBASE_API_KEY_PROD i VITE_GOOGLE_CLIENT_ID_PROD z GitHub Secrets, nie Vars

- Poprawiono `.github/workflows/deploy-prod.yml`: `VITE_FIREBASE_API_KEY_PROD` oraz `VITE_GOOGLE_CLIENT_ID_PROD` pobierane są teraz z `${{ secrets.* }}` zamiast `${{ vars.* }}`, zgodnie z tym gdzie zmienne faktycznie przechowuje GitHub.

## [2026-12-10] Automatyczne wdrożenie na dev przy każdym pushu po zielnych testach

- Dodano workflow `deploy-dev.yml`: wyzwalany przy każdym pushu, uruchamia testy Elm i E2E (workflow_call do `elm-tests.yml` i `e2e.yml`), a dopiero po ich sukcesie buduje aplikację dev (`npm run build`) i wdraża ją na `beelog-4ec14` przez `firebase deploy --project beelog-4ec14` z tajemnicą `FIREBASE_SERVICE_ACCOUNT_BEE_LOG` oraz zmiennymi `VITE_FIREBASE_*` (bez sufiksu `_PROD`).

## [2026-12-10] Naprawa akcji Elm na Node.js 24 w GitHub Actions

- Ustawiono `FORCE_JAVASCRIPT_ACTIONS_TO_NODE24=true` na poziomie jobu w workflowach `elm-tests`, `build`, `coverage` i `e2e`, aby akcja `jorelali/setup-elm@v6` (Node 20) działała na Node.js 24 i zniknął komunikat o deprecymacji Node 20.

## [2026-12-10] Fix permission-denied when toggling mating apiaries in settings

- Zmieniono regułę `allow update` dla `/users/{userId}` w `firestore.rules`: aktualizacja ustawień użytkownika (np. włączenie trutowisk/hodowli matek) jest teraz dozwolona gdy pole `publicProfileSlug` nie jest zmieniane w żądaniu; `validProfilePointerChange()` stosowane jest tylko gdy pole jest obecne w zapisie. Poprawia odrzucanie zapisu z `firestore/permission-denied` ("Brak uprawnień do wykonania tej operacji") dla użytkowników z opublikowanym profilem publicznym.

## [2026-12-10] Fix apiary order persistence in E2E tests

- Fixed `jsSaveApiaryOrders` in `frontend/src/index.js` to merge order updates with existing apiary data instead of replacing it, preserving name, apiaryType, adminId, and other fields
- Fixed `jsLoadApiaries` in E2E mode to sort apiaries by order field, matching production Firestore `orderBy("order")` behavior
- Both fixes ensure drag-and-drop reordering persists correctly across page reloads in E2E tests

## [2026-12-10] Fix e2e test initialization error

- Fixed `ReferenceError: Cannot access 'app' before initialization` in `frontend/src/index.js:317` by moving the `app.ports.jsSetActiveView` subscription after Elm app initialization

## [2026-12-10] Zasada aktualizacji kolejki speców dla agentów

- Dodano obowiązkową zasadę w `AGENTS.md`: po dodaniu lub zmianie speca, po jego zaimplementowaniu (całkowitym/częściowym) lub zarchiwizowaniu agent musi w tym samym zadaniu zaktualizować kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (przegląd, zależności, kolejność/fazy, ścieżka krytyczna).
- Zasadę odzwierciedlono w `AGENTS_WORKFLOW.md` (krok przy kończeniu zadania, tabela własności plików) oraz w nagłówku pliku kolejki.

## [2026-12-10] Ramka pracy w uliach towarowych (OpenSpec)

- Dodano zmianę OpenSpec `commercial-hive-work-frame` z propozycją, projektem, zadaniami, specyfikacjami i notatkami z review „Grill me”.
- Zmiana przewiduje flagę „Używa ramki pracy” per ul towarowy, cykl sekcji 1–2–3 z podpowiedzią kolejnej, zapis wycięcia jako notatki z tagiem „Ramka pracy” oraz krytyczny alert To-Do po ponad 7 dniach bez wycięcia.
- Wszystkie artefakty przechodzą `openspec validate --all --strict`.

## [2026-12-10] Nowy OpenSpec: akcje w ulu towarowym

- Dodano zmianę OpenSpec `akcje-ule-towarowe` z propozycją, designem, zadaniami, specyfikacją i notatkami/pytaniami dla działań pasiecznych w ulu towarowym: odkład bez matki, odkład z matką, zsyaniec, ścinanie mateczników i miodobranie.
- Odkład bez matki, odkład z matką i miodobranie otwierają popup z pytaniem o liczbę ramek; zsyaniec i ścinanie mateczników zapisują notatkę bezpośrednio bez popupu. Każda akcja tworzy jedną notatkę w `hives/{hiveId}/notes` ze znacznikiem `[BeeLog akcja ula]` i kluczami `[AKCJA]`, `[DATA]`, `[RAMEK]` (gdy dotyczy), `[AUTOR]`.
- Wszystkie artefakty przechodzą `openspec validate --all --strict`.

## [2026-12-10] OpenSpec: tagowanie notatek uli

- Uzupełniono pustą zmianę `commercial-hive-note-tagging` o propozycję, design, zadania, specyfikacje i notatki z review „Grill me”.
- Zakres obejmuje stałą listę tagów i tagi własne, limit 5 tagów na notatkę, zapis tagów w istniejących notatkach oraz filtr listy po jednym tagu dla wszystkich uli.
- Dodano wymaganie UI/UX dla edytora tagów, chipów, filtra, dostępności i trybu ciemnego; bez nowych kolekcji, reguł i indeksów Firestore.

## [2026-12-10] Nowy OpenSpec: wykres monitorowania warrozy w pasiece

- Dodano zmianę OpenSpec `varroa-monitoring-chart` z propozycją, designem, zadaniami, specyfikacjami i notatkami z review „Grill me”.
- Zakres obejmuje globalny i per-ul opt-in, metodę pomiaru wspólną dla pasieki (naturalny osyp lub test pudrowy), obliczanie wyniku, zapis pomiaru jako notatki oraz podwidok z wykresem, wykładniczymi trendami, pasmem 3–4 tygodni i filtrującą legendą.
- Uwspólniono zakres ze starszą propozycją `monitorowanie-warrozy-ule-towarowe`: jej metody i obliczenia są częścią nowej zmiany, a stara propozycja jest oznaczona jako zastąpiona.

## [2026-12-10] Monitorowanie warrozy w uliach towarowych

- Otwarto zmianę OpenSpec `monitorowanie-warrozy-ule-towarowe` z propozycją, projektem, zadaniami, specyfikacją i notatkami/pytaniami dla monitorowania roztoczy warrozy w uliach towarowych.
- Zmiana przewiduje tick „Włącz monitorowanie warrozy” w ustawieniach pasieczysk towarowych, wybór metody (test pudrowy, naturalny osyp) oraz zakładkę „Monitorowanie warrozy” w karcie ula z formularzem dostosowanym do metody i zapisem wyniku jako notatka ula.
- Wszystkie artefakty przechodzą `openspec validate --all --strict`.

## [2026-12-10] Seria speców UI/UX wszystkich widoków

- Dodano otwierającą zmianę OpenSpec `ui-ux-improvement-all-views` z propozycją, projektem, zadaniami i wynikami review „Grill me” dla poprawy UI i UX każdego widoku na telefonie i laptopie.
- Dodano 14 speców UI/UX per widok w `openspec/specs/ui-ux-*/` (strona startowa, pasieki, ule, uliki, hodowla matek, zasoby, wydajność, zadania, ustawienia, katalog i profil publiczny), każdy z analizą stanu obecnego i wymaganiami ze scenariuszami WHEN/THEN/AND.
- Wszystkie nowe specy i zmiana przechodzą `openspec validate --all --strict`.

## [2026-12-10] Specyfikacja oceny hodowlanej uli towarowych

- Dodano zmianę OpenSpec `commercial-hive-breeding-evaluation` z formularzem 23 pytań, zapisem wyniku jako normalnej notatki ula oraz eksportem CSV dla bieżącego ula i wszystkich uli w ocenie.
- Ustalono domyślnie wyłączone flagi globalną i per ul, stały format notatki do parsowania oraz zakresy i zasady eksportu.

## [2026-12-10] Zakres optymalizacji zapytań Firestore

- Zweryfikowano w kodzie zapytania wymagające optymalizacji i opisano je jako Q1–Q10 w specyfikacji zmiany `database-schema-optimization-and-load-testing`.
- Podzielono wymagania Q1–Q10 na 10 osobnych specyfikacji `q1-apiary-list-query` … `q10-queen-rearing-legacy-migration`, każda z pomysłami implementacyjnymi.
- Zaktualizowano inwentarz, decyzje i zadania, aby wykluczyć pełną historię w podkolekcji oraz zapytania już ograniczone.

## [2026-12-09] Mapa pasiek w katalogu publicznym

- Dodano nad listą katalogu „Nasze pasieki” mapę Leaflet/OpenStreetMap z markerami dla profili mających adres, dymkami z linkiem do profilu, atrybucją OSM i komunikatami stanu PL/EN.
- Adresy są geokodowane po stronie klienta przez Nominatim sekwencyjnie (maks. 1 zapytanie na sekundę), z progresywnymi markerami i wersjonowanym cache w `localStorage` (sukces 30 dni, brak wyniku 1 dzień).
- Dodano tryb deterministyczny dla testów E2E, testy jednostkowe `ApiaryMap`, testy E2E mapy oraz style responsywne i ciemny motyw.
- Zsynchronizowano wymagania do `openspec/specs/` i zarchiwizowano zmianę `apiary-map-from-address`.

## [2026-12-09] Usunięcie kodów QR

- Usunięto funkcję dynamicznych kodów QR: widok „Kody QR”, sekcje QR w ustawieniach zasobów, porty Elm/JS, reguły Firestore `qrMappings` oraz zależność `qrcode`.
- Usunięto zmianę OpenSpec `dynamic-qr-to-nfc-links` oraz wzmianki o kodach QR ze specyfikacji i dokumentacji; linki NFC pozostają bez zmian.

## [2026-12-08] Odrzucenie zmiany OpenSpec: eksport serii do Google Calendar

- Usunięto niezatwierdzoną zmianę `queen-rearing-google-calendar-export` wraz z jej propozycją, designem, specyfikacją i zadaniami; funkcja nie będzie realizowana.
- Usunięto wzmiankę o planowanym eksporcie z README i notatki w specyfikacji `queen-rearing`.

## [2026-12-08] Spójny przycisk powrotu

- Ujednolicono wszystkie przyciski powrotu w aplikacji przez wspólny komponent `Ui.backButton` (rola drugorzędna) w widokach Settings, Performance, Todo, pasieczysk, uli, trutowisk, dostępności matek i hodowli matek.
- Dodano test jednostkowy komponentu oraz zaktualizowano test E2E kolorów akcji w Settings.

## [2026-12-08] Archiwizacja OpenSpec: kontekstowa nawigacja powrotna

- Zsynchronizowano wymagania `main-navigation` z historią nawigacji i kontekstowymi przyciskami powrotu.
- Dodano testy jednostkowe historii nawigacji oraz test E2E powrotu z Settings i Performance do projekcji; zaktualizowano README.

## [2026-12-08] Naprawa testów nawigacji powrotnej

- Zaktualizowano testy E2E do nowej nawigacji kontekstowej (powrót do ostatnio odwiedzonego widoku) oraz poprawiono skanowanie NFC serii hodowlanej, aby zapisywało bieżący widok w historii.
- Zmieniono obsługę `popstate`, aby zmiana samego hasha nie przełączała aplikacji na publiczny landing przed obsługą linku NFC.

## [2026-12-07] Reguła aktualizacji dokumentacji przez agenta AI w projekcie docs

- Dodano do zmiany `project-documentation-and-features-guide` wymaganie „Obowiązkowa aktualizacja dokumentacji przez agenta AI” wraz ze scenariuszami i zadaniami.
- Rozszerzono zakres zmiany o sekcję „Documentation maintenance” w `AGENTS.md` oraz zaktualizowano decyzje, notatki i design.

## [2026-12-07] Archiwizacja OpenSpec: komasowanie mateczników serii

- Zsynchronizowano `openspec/specs/queen-rearing/spec.md` oraz dodano nową specyfikację `openspec/specs/queen-rearing/combining/spec.md`.
- Zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-07-queen-cell-combining-komasowanie`.

## [2026-12-07] Komasowanie serii: klikalne powiązania i suma przyjętych mateczników

- Przeniesiono przycisk „Skomasuj” obok „Przenieś do finishera” i dodano w modalu pole liczby przyjętych mateczników serii źródłowej.
- Komasowanie zapisuje teraz sumę przyjętych mateczników w `acceptedCount` (podnosząc `graftCount` tylko w razie potrzeby) oraz klikalne powiązania `combinedFrom` / `combinedInto` zamiast dopisywania tekstu do notatek.
- Zaktualizowano testy Elm i E2E, specyfikację OpenSpec oraz dodano notatki z przeglądu grill-me.

## [2026-12-07] Archiwizacja OpenSpec: skuteczność unasienniania od daty podłożenia matki

- Zsynchronizowano specyfikację `openspec/specs/mating-apiaries/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-07-mating-effectiveness-queen-introduction-date`.

## [2026-12-07] Hodowla matek: komasowanie mateczników i notatki serii

- Dodano pole `notes : String` do `RepeatingBatch` (`Types/QueenRearing.elm`, `Main.elm`, `index.js`) oraz edycję i zapis notatek w widoku szczegółów serii (`Views/QueenRearing.elm`, port `jsUpdateBatchNotes`).
- Zaimplementowano logikę komasowania serii z tego samego dnia (`eligibleCombineTargets`, `calculateCombinedGraftCount`, `appendCombineNote`, `validateCombine` w `QueenRearing/Domain.elm`), przycisk „Skomasuj”, modal wyboru i potwierdzenia (`CombinePopupState` w `Types/Core.elm`, `Views/QueenRearing.elm`) oraz atomowy zapis w transakcji (`jsCombineBatches` w `Main.elm` i `frontend/src/index.js`) ze zwolnieniem zasobów i inkrementacją `completedSeries` startera.
- Dodano testy jednostkowe w `frontend/tests/QueenRearingTest.elm` oraz test E2E w `e2e/queen-rearing.spec.js`.
- Przeniesiono przycisk „Skomasuj” obok przycisku „Przenieś do finishera” w formularzu serii w stanie `InStarter` (`Views/QueenRearing.elm`).
- Zmieniono format notatek przy komasowaniu: zamiast_appendingu "Skomosaowano z serią {numer}", zapisuje się teraz "Skomasowano z serią {numer}" do serii docelowej oraz "skomasowano do {numer}" do serii źródłowej (`Domain.elm`, `Main.elm`).
- Kalkulacja liczby nowych przełożonych larw teraz suma accepted mateczników z obu serii zamiast graftCount (`calculateCombinedGraftCount` w `Domain.elm`).

## [2026-12-07] Skuteczność unasienniania na podstawie daty podłożenia matki

- Dodano opcjonalne pole `queenIntroducedAt : Maybe String` do `UlikWeselny` (`Types/Core.elm`, `Types/Decoders.elm`, `Types/Helpers.elm`, `Main.elm`, `index.js`) oraz edycję z walidacją, przyciskiem „Ustaw na dzisiaj”, wpisem w historii i znacznikiem na osi czasu w `Views/UlikDetail.elm` i modalu poddania matecznika (`M`).
- Rozszerzono `Performance.elm`, `Views/Performance.elm` i eksport CSV (`exportApiaries`) o metryki czasu od podłożenia (`inseminationMetrics`, `apiaryInseminationMetrics`, przedziały 0-7, 7-14, 14-21, 21-30, 30+ dni, średni czas do unasiennienia, wskaźnik kompletności dat).
- Dodano testy jednostkowe w `PerformanceTest.elm` i `ApiaryTest.elm` oraz scenariusze E2E w `e2e/mating-apiaries.spec.js` i `e2e/performance.spec.js`.

## [2026-12-07] Archiwizacja OpenSpec: dzienna dostępność matek linii

- Zsynchronizowano specyfikację `openspec/specs/queen-line-daily-availability/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-07-queen-line-daily-availability`.
- Zaktualizowano link do specyfikacji w `README.md`.

## [2026-12-07] Dokończenie i archiwizacja OpenSpec: widok To-Do i nawigacja powrotna

- Dokończono integrację `TodoView` w `frontend/src/Main.elm` oraz widokach szczegółów (`Views/HiveDetail.elm`, `Views/UlikDetail.elm`, `Views/QueenRearing.elm`, `Views/PasieczyskoTowarowe.elm`, `Views/Trutowisko.elm`): przeliczanie przez `TodoRules.todoResult`, pełny licznik pilnych zadań w badge'u menu, ładowanie brakujących kolekcji oraz obsługę powrotu `todoReturnView` z czyszczeniem przy innej nawigacji; poprawiono dopasowanie typu ula `"lezak"` w `frontend/src/Todo/Rules.elm`.
- Dodano testy jednostkowe w `frontend/tests/TodoTest.elm` oraz testy E2E w `e2e/todo.spec.js` (wraz z poprawką kompilacji testu dostępności w `frontend/tests/QueenRearingTest.elm`).
- Zsynchronizowano specyfikację `openspec/specs/todo-view-issues-navigation/spec.md`, zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-07-todo-view-issues-navigation` i dopisano funkcję do `README.md`.

## [2026-12-07] Hodowla matek: podwidok dziennej dostępności linii matek

- Dodano podwidok `QueenAvailabilityView` (`QRSubViewAvailability`) w widoku Hodowli matek (`frontend/src/Views/QueenAvailability.elm`, `frontend/src/Views/QueenRearing.elm`, `frontend/src/Main.elm`, `frontend/src/Types/Core.elm`) z domyślnym zakresem 30 dni, limitem 120 dni, filtrem wielu linii, rozwijanymi szczegółami serii oraz eksportem CSV (`frontend/src/QueenRearing/Csv.elm`).
- Uzupełniono wyliczenia dostępności `(N)`/`(UNC)` w `frontend/src/QueenRearing/Domain.elm` (w tym `parseDate`) i dodano testy jednostkowe w `frontend/tests/QueenRearingTest.elm` oraz `frontend/tests/QueenRearingCsvTest.elm`.
- Dodano scenariusz E2E dla widoku dostępności w `e2e/queen-rearing.spec.js`.

## [2026-12-06] Archiwizacja OpenSpec: zapotrzebowanie na liście trutowisk i sortowanie ulików

- Zaktualizowano artefakty zmiany `widok-trutowsk-zapotrzebowanie` (`proposal.md`, `notes_and_questions.md`, `spec.md`) o potwierdzone decyzje i wymagania.
- Zsynchronizowano specyfikacje `openspec/specs/trutowsk-zapotrzebowanie/spec.md` oraz `openspec/specs/uliki-weselne-sorting/spec.md` i zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-06-widok-trutowsk-zapotrzebowanie`.
- Zaktualizowano link do specyfikacji zapotrzebowania w `README.md`.

## [2026-12-06] Zapotrzebowanie: naprawa wyświetlania nazwy pasieczyska i kontrastu przycisków

- Dodano brakujące pole `apiaryId` przy wczytywaniu ulików z Firestore w `frontend/src/index.js` oraz fallback `apiaryId` z pasieczyska w `frontend/src/Main.elm`, przywracając wyświetlanie nazwy trutowiska i grupowanie po pasieczysku.
- Nadano przyciskom wyników w `frontend/src/Views/Trutowisko.elm` klasę `ui-btn-secondary` (jasne tło w trybie jasnym) oraz poprawiono kontrast tekstu pomocniczego w obu motywach.

## [2026-12-06] Zapotrzebowanie: klikalne wiersze ulików

- Zmieniono wiersze wyników zapotrzebowania w `frontend/src/Views/Trutowisko.elm` na klikalne przyciski nawigujące do `UlikDetailView` wybranego ulika weselnego.
- Uzupełniono obsługę `NavigateTo (UlikDetailView ...)` w `frontend/src/Main.elm` o ładowanie `uliki` dla docelowego trutowiska (`jsLoadUliki` oraz zasilenie z `model.apiaries`).
- Dodano test kliknięcia wyniku i powrotu w `e2e/trutowsk-zapotrzebowanie.spec.js`.

## [2026-12-06] Zapotrzebowanie: nazwa trutowiska przy ulikach i w nagłówkach grup

- Dodano informację `Trutowisko: <nazwa>` przy każdym uliku na płaskiej liście wyników zapotrzebowania w `frontend/src/Views/Trutowisko.elm`.
- Zastąpiono przedrostek `Grupa: ` samą nazwą pasieczyska w nagłówkach grup wyników zapotrzebowania.
- Zaktualizowano asercje w `e2e/trutowsk-zapotrzebowanie.spec.js`.

## [2026-12-06] Rozszerzenie OpenSpec `comprehensive-test-scenarios` o brakujące testy Elm i E2E

- Zaktualizowano `openspec/changes/comprehensive-test-scenarios/proposal.md` oraz `openspec/changes/comprehensive-test-scenarios/tasks.md` o konkretne scenariusze testów jednostkowych Elm (`TodoRulesTest.elm`, `PublicRoutesTest.elm`, rozszerzenie `ApiaryTest.elm`) oraz E2E Playwright (`e2e/todo.spec.js`, rozszerzenia `form-validation.spec.js`, `commercial-apiaries.spec.js`, `login-and-settings.spec.js`, `public-profiles.spec.js`).

## [2026-12-06] Zapotrzebowanie: rasa i linia matki w wynikach zamiast filtra linii

- Usunięto pole filtrowania po linii matek z formularza sekcji „Zapotrzebowanie” (`frontend/src/Views/Trutowisko.elm`, `frontend/src/Types/TrutowskZapotrzebowanie.elm`, `frontend/src/Main.elm`).
- Dodano wyświetlanie rasy i linii matki (`breedLine`) na liście znalezionych ulików w wynikach zapotrzebowania (zarówno w widoku płaskim, jak i pogrupowanym).
- Zaktualizowano testy jednostkowe (`frontend/tests/TrutowskZapotrzebowanieTest.elm`) oraz E2E (`e2e/trutowsk-zapotrzebowanie.spec.js`).

## [2026-12-06] Przeniesienie sekcji Zapotrzebowanie nad listę trutowisk

- Przeniesiono zwijaną sekcję „Zapotrzebowanie” w `frontend/src/Views/ApiaryList.elm` bezpośrednio pod nagłówek z przyciskiem „Dodaj pasieczysko” i nad listę kart pasiek.
- Dodano asercję w `e2e/trutowsk-zapotrzebowanie.spec.js` weryfikującą położenie sekcji „Zapotrzebowanie” między przyciskiem „Dodaj pasieczysko” a listą trutowisk.

## [2026-12-06] Archiwizacja OpenSpec: analiza wydajności pasieczysk i serii hodowlanych

- Zsynchronizowano specyfikację `openspec/specs/apiary-and-series-performance/spec.md` oraz zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-06-apiary-and-series-performance`.
- Zaktualizowano link do specyfikacji analizy wydajności w `README.md`.

## [2026-12-06] Aktualizacja PUNC w zapotrzebowaniu widoku trutowska

- Zaktualizowano `frontend/src/Types/TrutowskZapotrzebowanie.elm` oraz tłumaczenie w `frontend/src/I18n.elm`, aby opcja „uwzględnij też PUNC” w trybie szukania matek czerwiących korzystała z dedykowanego stanu `"punc"` zamiast tymczasowego `"pusty_ulik"`.
- Zaktualizowano testy jednostkowe (`frontend/tests/TrutowskZapotrzebowanieTest.elm`) i E2E (`e2e/trutowsk-zapotrzebowanie.spec.js`) pod obsługę stanu `"punc"`.

## [2026-12-06] Archiwizacja OpenSpec: stany PNU i PUNC ulików weselnych

- Zsynchronizowano specyfikacje `openspec/specs/mating-apiaries/spec.md` i `openspec/specs/ui-theme-colors/spec.md` oraz zarchiwizowano zmianę jako `openspec/changes/archive/2026-12-06-mating-hive-pnu-punc-states`.

## [2026-12-06] Naprawa walidacji specyfikacji OpenSpec

- Uzupełniono brakujące bazowe scenariusze w blokach `MODIFIED Requirements` oraz przeniesiono nowe wymagania do `ADDED Requirements` w `openspec/changes/mating-effectiveness-queen-introduction-date/specs/mating-apiaries/spec.md`.
- Uzupełniono brakujące bazowe scenariusze w blokach `MODIFIED Requirements` w `openspec/changes/queen-cell-combining-komasowanie/specs/queen-rearing/spec.md`, przywracając zielony wynik `make test_openspec` (46/46).

## [2026-12-06] Stany PNU i PUNC ulików weselnych (implementacja)

- Dokończono implementację automatycznych przejść sterowanych datą (`M -> PNU`, `N/M/PNU -> PUNC`) z wpisami historii oraz zachowaniem danych matki i dat w `frontend/src/Types/Helpers.elm` i `frontend/src/Main.elm`.
- Dodano przyciski potwierdzenia `(N)`/`(UNC)` i style w `frontend/src/Views/UlikDetail.elm` oraz `frontend/src/styles.css`, reguły uwagi i filtr w `frontend/src/Views/Trutowisko.elm`, tłumaczenia w `frontend/src/I18n.elm` oraz kolumny/liczniki `PNU`/`PUNC` w `frontend/src/Performance.elm` i `frontend/src/Views/Performance.elm`.
- Dodano testy jednostkowe (`frontend/tests/UlikDetailTest.elm`, `frontend/tests/TrutowiskoTest.elm`, `frontend/tests/PerformanceTest.elm`) oraz test E2E (`e2e/mating-apiaries.spec.js`).

## [2026-12-06] Zapotrzebowanie w widoku trutowska

- Dodano zwijaną sekcję „Zapotrzebowanie” z wyszukiwaniem matek według liczby, linii, trybu oraz opcjonalnym grupowaniem po trutowiskach i uwzględnianiem PUNC.
- Posortowano uliki weselne rosnąco po dacie wygryzienia matki (bez daty na końcu) oraz dodano testy jednostkowe i E2E.

## [2026-12-06] Rezygnacja z mapy pasiek z adresu

- Odwołano wdrożenie funkcji mapy pasiek z geokodowaniem adresu (`apiary-map-from-address`) w katalogu „Nasze pasieki”; Google Maps odrzucone (klucz API, rozliczenia, prywatność adresów), Leaflet/OpenStreetMap było propozycją — funkcjonalność wstrzymana na później.

## [2026-12-06] Nowy OpenSpec: stany PNU/PUNC ulików weselnych

- Dodano change `mating-hive-pnu-punc-states` (proposal, specyfikacje delta `mating-apiaries` i `ui-theme-colors`, design, tasks, notatki) wprowadzający automatyczne stany `(PNU)` i `(PUNC)` sterowane datą; `make test_openspec` przechodzi w trybie strict.

## [2026-12-05] Emotki w menu głównym (hamburger)

- Dodano emotkę na początku każdej pozycji w menu z 3 kresek (`frontend/src/Main.elm`).
- Zaktualizowano selektory `button` w testach e2e (`e2e/apiary-lists.spec.js`, `e2e/responsive-layout.spec.js`, `e2e/queen-rearing.spec.js`, `e2e/login-and-settings.spec.js`, `e2e/firebase-usage-analytics.spec.js`) do nowych etykiet z emotkami.

## [2026-12-05] Usunięto przycisk wydajności z hodowli matek

- Usunięto przycisk „Wydajność” z nagłówka widoku Hodowli matek (`frontend/src/Views/QueenRearing.elm`).

## [2026-12-05] Nowy OpenSpec: mapa pasiek z adresu w „Nasze pasieki”

- Dodano change `apiary-map-from-address` (szkielet) z mapą katalogu geokodowaną z `addressText`; status `#TO_REVIEW`.

## [2026-12-05] Publiczna strona startowa przed logowaniem

- Dodano publiczny landing pod `/` z zakładkami „O projekcie” i „Nasze pasieki” oraz przyciskiem logowania do `/login`.
- Przeniesiono ekran logowania pod `/login`, wylogowanie synchronizuje adres na `/login`.
- Ujednolicono publiczny nagłówek (brand, zakładki, logowanie) dla `/`, `/nasze-pasieki` i profili publicznych.
- Nowy moduł `PublicRoutes.elm` do routingu publicznych tras; dodano `PublicLandingView` do `ViewState`.
- Widok „O projekcie” w `Views/Landing.elm` z dwujęzycznym opisem i listą funkcji.
- Zaktualizowano testy E2E: `login-and-settings.spec.js` sprawdza nowy pierwszy ekran.

## [2026-12-05] Propozycja OpenSpec: podwidok „Eksport” w hodowli matek

- Dodano zmianę `queen-rearing-export-subview` z deltami `queen-rearing-csv-export` i `firebase-usage-analytics`: sekcja eksportu CSV jako czwarty podwidok oraz zdarzenie `view_export`.
- Przeprowadzono przegląd Grill me; decyzje i brak pytań blokujących zapisano w `proposal.md` oraz `notes_and_questions.md`.

## [2026-12-05] Korekta OpenSpec: wydajność unasienniania tylko dla trutowisk

- Rozszerzono zmianę `apiary-and-series-performance`: akcja „Wydajność unasienniania” tylko w nagłówku trutowiska, bez akcji w pasiece towarowej.
- Zakładka „Pasieczyska” i eksport CSV obejmują wyłącznie trutowiska; usunięto metryki i kolumny właściwe pasiekom towarowym.

## [2026-12-05] Propozycja OpenSpec: stałe podsumowanie w szczegółach ulika weselnego

- Dodano zmianę `mating-hive-detail-summary` z deltą specyfikacji `collapsible-hive-settings`: oś czasu nad ustawieniami, podsumowanie terminów i opalitka pod ustawieniami, usunięcie nagłówków grup i wyrównany odstęp akcji stanu.
- Przeprowadzono przegląd Grill me; decyzje i brak pytań blokujących zapisano w `proposal.md` oraz `notes_and_questions.md`.

## [2026-12-05] Stabilizacja testu przenoszenia ulika

- Test potwierdza powrót do właściwego trutowiska i klika widoczny przycisk przenoszenia.

## [2026-12-05] Aktualizacja GitHub Actions do Node.js 24

- Zaktualizowano akcje workflowów do wydań obsługujących Node.js 24 oraz ustawiono Node.js 24 w workflowach Gemini.

## [2026-12-05] Naprawa testów E2E i profilu publicznego

- Poprawiono nawigację klawiaturą i test przenoszenia NFC oraz walidację markerów mapy i renderowania Markdown.

## [2026-12-05] Plan automatycznego wdrażania Firebase po CI

- Dodano OpenSpec dla wdrożenia Hosting, reguł i indeksów Firestore po zielonym pipeline na `main`, z wymaganiami dotyczącymi sekretu konta serwisowego.

## [2026-12-05] Automatyczne wdrożenie Firebase po zielonym CI

- Dodano końcowy job deployujący wszystkie zasoby Firebase po sukcesie CI na `main` i usunięto niezależny workflow deployu Hosting.

## [2026-12-05] Fix mating apiary move E2E setup

- Open the collapsed NFC section before asserting the mating hive NFC link during the move test.

## [2026-12-05] Zwijane sekcje ustawień uli

- Dodano sesyjne, niezależne sekcje ustawień w szczegółach ula i uliku oraz dostępny przycisk przełączania.

## [2026-12-05] Synchronizacja i archiwizacja specyfikacji kolorów przycisków

- Dodano główną specyfikację ról akcji oraz doprecyzowano zasady nawigacji z widoków pasiecznych i zachowania kolorów stanów ulików.

## [2026-12-04] Eksport CSV hodowli matek

- Dodano lokalne pobieranie CSV dla serii i zasobów hodowlanych z polskimi i angielskimi nagłówkami.
- Dodano testy generatora CSV oraz pobrań w przeglądarce.

## [2026-12-04] Ujednolicenie ról przycisków w pasiekach i ulach towarowych

- Ujednolicono role akcji NFC, nawigacji, zapisu, anulowania i usuwania oraz poprawiono stany ładowania i fokus.
- Dodano widoczne uchwyty zmiany kolejności uli i korpusów z obsługą klawiatury.

## [2026-12-04] Synchronizacja i archiwizacja linku NFC pasieczyska

- Dodano główną specyfikację `apiary-nfc-link` i zarchiwizowano ukończoną zmianę OpenSpec.

## [2026-12-04] Ustawienie stałego linku NFC pasieki

- Link jest generowany z ID pasieki i tylko do odczytu; usunięto czyszczenie, odczyt tagu i zapis własnego linku.
- Zaktualizowano testy E2E i reguł Firestore oraz wymagania OpenSpec.

## [2026-12-04] Naprawa testu reguł Firestore dla brakujących serii

- Zmieniono asercję przegranej rezerwacji, aby sprawdzała listę dokumentów właściciela bez bezpośredniego odczytu nieistniejącego rekordu.

## [2026-12-04] Dodanie linków NFC dla pasieczysk

- Dodano edycję i zapis linku NFC, kopiowanie oraz odczyt i zapis tagów Web NFC z ręcznym fallbackiem.
- Dodano nawigację `#apiary/{id}`, walidację duplikatów i ostrzeżenia o kolizjach oraz testy Elm i E2E.

## [2026-12-04] Add mandatory Grill me review for OpenSpec

- Added the reusable review template and repository guidance for substantive OpenSpec changes.

## [2026-12-04] Uzupełnienie planów zmian OpenSpec

- Rozstrzygnięto pytania z aktywnych zmian OpenSpec oraz uzupełniono ich propozycje, projekty techniczne i listy zadań zgodnie ze schematem.

## [2026-12-04] Uzupełnienie planu synchronizacji README

- Rozstrzygnięto pytania dotyczące języka, badge'a, linków planowanych funkcji i docelowej długości README oraz uzupełniono proposal, design i tasks w OpenSpec.

## [2026-12-04] Rozszerzenie testów formularzy i jednostkowych

- Dodano test E2E `e2e/form-validation.spec.js` oraz rozszerzono testy jednostkowe dekoderów, dat i historii w `frontend/tests/ApiaryTest.elm`.
- Wyeksportowano funkcje korpusów z `Main.elm` na potrzeby testów i dodano obsługę usuwania konta w trybie `__E2E__`.
- Zaktualizowano zadania w `openspec/changes/add-comprehensive-tests/tasks.md`.

## [2026-12-04] Import propozycji OpenSpec z dokumentu zbiorczego

- Dodano 17 propozycji zmian OpenSpec (`proposal.md`, delta specyfikacja w `specs/<capability>/spec.md`, a dla części zmian `notes_and_questions.md`) wyodrębnionych z `zbiorczy_eksport_openspec_i_pomys_w_beelog.md`.
- Uzupełniono słowa kluczowe RFC 2119 (`SHALL` / `MUST NOT`) w nowych specyfikacjach, aby `make test_openspec` przechodził w trybie `--strict`.

## [2026-12-04] Naprawa dyktowania notatek w ulach towarowych

- Przycisk `🎤 Dyktuj` działa teraz jako przełącznik: pierwsze kliknięcie rozpoczyna nasłuch, a drugie kończy go i automatycznie zapisuje notatkę.
- Ujednolicono obsługę `SpeechRecognition` w `frontend/src/index.js`: ciągłe rozpoznawanie, pomijanie nieszkodliwych błędów `aborted`/`no-speech` oraz sygnał zakończenia do Elma.
- Rozszerzono test E2E o weryfikację automatycznego zapisu notatki po drugim kliknięciu.

## [2026-12-04] Ikona pszczoły w karcie przeglądarki

- Dodano favicon BeeLog jako osadzony SVG data URI z emoji 🐝 w `frontend/index.html`.
- Dodano test E2E `e2e/branding.spec.js` weryfikujący deklarację ikony w nagłówku strony.

## [2026-12-04] Naprawa joba pomiaru coverage w GitHub Actions

- Podniesiono `elm-test` z przestarzałego `0.19.1` do `0.19.1-revision16`, który jest zgodny z fixture'em portów `elm-coverage@0.4.1`.
- Przywrócono Node 24 w jobie `coverage` i udokumentowano w workflow zależność między wersjami `elm-coverage` oraz `elm-test`.

## [2026-12-03] Implementacja responsywnego układu widoków (mobile i desktop)

- Rozbudowano [frontend/src/styles.css](frontend/src/styles.css) o globalne zabezpieczenie przed poziomym przepełnieniem (`overflow-x: hidden`, `overflow-wrap: anywhere`, `min-width: 0`) oraz reguły `@media (max-width: 640px)` i `@media (min-width: 768px)` dla kart, nagłówków stron, formularzy i modali.
- Poprawiono zawijanie wierszy i `min-width` w widokach `Views/Settings.elm`, `Views/ApiaryList.elm`, `Views/PasieczyskoTowarowe.elm` oraz `Views/HiveDetail.elm`.
- Dodano testy E2E `e2e/responsive-layout.spec.js` weryfikujące brak poziomego overflow, dopasowanie modali i cele dotykowe na viewportach mobilnym (`375x812`) oraz desktopowym (`1280x800`).

## [2026-12-03] Specyfikacja responsywnego układu widoków (OpenSpec)

- Dodano kanoniczną specyfikację `openspec/specs/ui-responsive-layout/spec.md` określającą wymagania dla obecnych i kolejnych widoków na telefonie oraz laptopie/komputerze (brak poziomego przepełnienia, układ mobile-first, ergonomia desktopu, cele dotykowe, obsługa tabel/modali oraz weryfikacja E2E na obu viewportach).

## [2026-12-03] Naprawa niestabilnego selektora finishera w teście E2E hodowli matek

- Zawężono selektor karty finishera w `e2e/queen-rearing.spec.js` do sekcji `finisherSection`, eliminując kolizję z wygenerowanym identyfikatorem NFC ramki hodowlanej zawierającym liczbę `30`.

## [2026-12-03] Integracja z darmowym Trello dla hodowli matek (OpenSpec)

- Dodano konfigurację klucza API i tokena Trello, wybór darmowej tablicy i listy domyślnej oraz mapowanie list etapów (`W starterze`, `W finisherze`, `W cieplarce`, `Zakończona`) w `Views/Settings.elm`, `Main.elm`, `Types/Core.elm`, `Types/Decoders.elm` i `frontend/src/index.js`.
- Zaimplementowano budowanie darmowego ładunku karty Trello (`buildTrelloCardPayload` w `QueenRearing/Domain.elm` i `trelloCardPayloadEncoder` w `Types/QueenRearing.elm`) obejmującego nazwę karty, bogaty opis tekstowy, termin wygryzienia (`due`), darmowe etykiety (matka, starter, finisher, listwa w cieplarce) oraz datowaną checklistę `[DD/MM/YYYY] - <Czynność>`.
- Dodano eksport i bezduplikatową aktualizację karty z poziomu szczegółów serii w `Views/QueenRearing.elm`, automatyczne przenoszenie karty między listami przy zmianie etapu serii w `frontend/src/index.js`, testy jednostkowe (`QueenRearingTest.elm`) oraz test E2E (`e2e/queen-rearing.spec.js`).

## [2026-12-03] Ukrycie pola kodu NFC przy dodawaniu ramki hodowlanej

- Usunięto pole wpisania kodu NFC z formularza dodawania nowej ramki hodowlanej w `frontend/src/Views/QueenRearingResources.elm` (pole pozostaje dostępne podczas edycji istniejącej ramki; przy dodawaniu kod NFC generuje się automatycznie).
- Zaktualizowano testy E2E w `e2e/queen-rearing.spec.js`, weryfikując brak pola kodu NFC przy dodawaniu ramki oraz możliwość jego edycji w szczegółach ramki.

## [2026-12-03] Ramki hodowlane z kodem NFC i inteligentnym routingiem (OpenSpec)

- Dodano model zasobu ramki hodowlanej (`BreedingFrame`: numer, liczba larw do przełożenia, kod NFC, link NFC) oraz jego obsługę w Elm, `frontend/src/index.js` i regułach `firestore.rules` wraz z walidacją unikalności i blokadą usunięcia dla aktywnych serii.
- Dodano sekcję zarządzania ramkami hodowlanymi i kopiowanie linku NFC w `Views/QueenRearingResources.elm` oraz wymóg wyboru ramki hodowlanej przy rozpoczynaniu i aktualizacji serii hodowlanych w `Views/QueenRearing.elm`.
- Zaimplementowano inteligentny routing NFC (`#breeding-frame/{id|nfcTagId}`): aktywna seria -> najbliższa zaplanowana seria -> lista serii, dodano testy jednostkowe Elm (`QueenRearingTest.elm`), testy E2E (`e2e/queen-rearing.spec.js`) oraz zaktualizowano `openspec/specs/queen-rearing/spec.md`.

## [2026-12-03] Synchronizacja i archiwizacja przypisywania startera i finishera (OpenSpec)

- Zsynchronizowano i zweryfikowano zgodność specyfikacji `openspec/specs/queen-rearing/spec.md` ze zmianą `queen-rearing-starter-finisher-assignment`.
- Zarchiwizowano zmianę `queen-rearing-starter-finisher-assignment` jako `openspec/changes/archive/2026-12-03-queen-rearing-starter-finisher-assignment` oraz potwierdzono walidację OpenSpec (`make test_openspec`).

## [2026-12-03] Zakończenie procesu OpenSpec dla pionowego kalendarza prac (OpenSpec)

- Utworzono dokumentację projektową (`design.md`) i listę zadań (`tasks.md`) dla zmiany `vertical-queen-rearing-work-calendar`.
- Rozszerzono test E2E w `e2e/queen-rearing.spec.js` o weryfikację pionowego układania wielu wydarzeń w tym samym dniu oraz zweryfikowano pełny zestaw testów (`make all_test`).
- Zaktualizowano kanoniczną specyfikację `openspec/specs/queen-rearing/spec.md` i zarchiwizowano zmianę jako `2026-12-03-vertical-queen-rearing-work-calendar`.

## [2026-12-03] Pionowy układ kalendarza prac w hodowli matek

- Poprawiono specyfikację delta w `openspec/changes/vertical-queen-rearing-work-calendar/specs/queen-rearing/spec.md`, przywracając nazwę scenariusza `Przegląd terminów tygodnia`, dzięki czemu `make test_openspec` przechodzi bez błędów.
- Zmieniono siatkę tygodnia w `frontend/src/Views/QueenRearing.elm` na pionowy układ dni (`flex flex-col gap-3`) oraz układ wydarzeń jedno pod drugim (`flex flex-col gap-1.5`) i dodano weryfikację w `e2e/queen-rearing.spec.js`.

## [2026-12-03] Analityka użycia i geografii Firebase Analytics (OpenSpec)

- Wyeksportowano `logEvent` i `setUserProperties` w `src/firebase.js` oraz dodano bramkowane zgodą funkcje `trackAnalyticsEvent` i `setAnalyticsUserProperties` w `frontend/src/index.js` z obsługą błędów i brakiem danych osobowych (PII).
- Dodano porty `jsTrackAnalyticsEvent` i `jsSetAnalyticsUserProperties` w `frontend/src/Main.elm`, rejestrując `app_section_view` (bez duplikatów przy niezwiązanych aktualizacjach), `feature_used` dla Hodowli matek, Trutowisk i Pasieczysk Towarowych oraz właściwości użytkownika (`app_language`, `uses_queen_rearing`, `uses_mating_hives`, `uses_commercial_hives`).
- Dodano testy E2E Playwright (`e2e/firebase-usage-analytics.spec.js`), utworzono specyfikację `openspec/specs/firebase-usage-analytics/spec.md` i zarchiwizowano zmianę jako `2026-12-03-firebase-usage-analytics`.

## [2026-12-03] Zestawienia skuteczności hodowli matek (OpenSpec)

- Dodano podwidok „Zestawienia” (`QRSubViewAnalytics`) w module Hodowli matek z sumami ukończonych serii, wskaźnikami przyjęcia i wygryzień (wraz z licznikiem i mianownikiem) oraz pomijaniem brakujących wartości zamiast traktowania ich jako zera.
- Dodano łączone filtry zakresu dat przełożenia (`graftedAt`) i matki reproduktorki, obsługę trybu jasnego/ciemnego i tłumaczeń PL/EN oraz nawigację z pozycji zestawienia do szczegółów serii.
- Dodano testy jednostkowe Elm (`QueenRearingTest.elm`) i testy E2E Playwright (`e2e/queen-rearing.spec.js`), zaktualizowano `openspec/specs/queen-rearing/spec.md` oraz zarchiwizowano zmianę jako `2026-12-03-queen-rearing-outcome-analytics`.

## [2026-12-03] Integracja Google Analytics z zarządzaniem zgodami (OpenSpec)

- Dodano warunkową inicjalizację Firebase Analytics (`getAnalytics`, `isSupported`) oraz synchronizację `setAnalyticsCollectionEnabled` ze stanem zgody analitycznej (`beelog_consent`) w `src/firebase.js` i `frontend/src/index.js`.
- Dodano testy jednostkowe Elm (`PrivacyConsentTest.elm`) oraz testy E2E Playwright (`e2e/privacy-and-consent.spec.js`) weryfikujące brak aktywacji przed zgodą, włączenie po akceptacji oraz natychmiastowe wyłączenie po cofnięciu zgody.
- Zaktualizowano specyfikację `openspec/specs/privacy-and-consent/spec.md` i zarchiwizowano zmianę jako `2026-12-03-google-analytics-integration`.

## [2026-12-03] Zasoby wychowu matek pszczelich (OpenSpec)

- Zweryfikowano oczyszczenie głównego widoku „Hodowla matek” z formularzy i list zasobów przy zachowaniu zarządzania seriami oraz zaktualizowano listę zadań zmiany `queen-rearing-resources`.
- Poprawiono deltę specyfikacji `queen-rearing-resources` (przeniesienie wymagania głównego widoku do `ADDED Requirements`), utworzono kanoniczną specyfikację `openspec/specs/queen-rearing-resources/spec.md` i zarchiwizowano zmianę jako `2026-12-03-queen-rearing-resources`.

## [2026-12-03] Synchronizacja i archiwizacja zmiany kolorów przycisków pasieczysk i uli (OpenSpec)

- Zsynchronizowano delty specyfikacji dla `apiary-views`, `commercial-hive-ordering`, `hives` oraz `nfc-and-data` i zarchiwizowano zmianę `commercial-apiary-hive-button-colors` jako `2026-12-03-commercial-apiary-hive-button-colors`.

## [2026-12-03] Kalendarz zajętości starterów i finisherów (OpenSpec)

- Zweryfikowano implementację kalendarza zajętości starterów i finisherów (obliczanie przedziałów, walidacja nakładania z wyjątkiem dnia granicznego, dostępność przy wyborze zasobów oraz szczegóły kalendarza zasobu).
- Zaktualizowano zadania i zarchiwizowano zmianę `starter-finisher-availability-calendar` jako `2026-12-03-starter-finisher-availability-calendar` wraz z aktualizacją `openspec/specs/queen-rearing/spec.md`.

## [2026-11-28] Usuń pusty katalog zmiany OpenSpec dla konsolidacji serii

- Usunięto nieużywany, pusty katalog `openspec/changes/queen-rearing-batch-consolidation`, naprawiając walidację OpenSpec (`make test_openspec`).

## [2026-11-28] Filtry i wyszukiwanie serii hodowlanych

- Dodano wyszukiwanie serii po numerze oraz numerze ula reproduktorki, a także filtr statusu cyklu życia z opcją „Wszystkie”.
- Zapewniono zachowanie kolejności pilności wśród przefiltrowanych wyników, czytelny stan braku wyników oraz akcję resetowania filtrów.
- Zaktualizowano specyfikację OpenSpec, zarchiwizowano zmianę i dodano testy jednostkowe Elm oraz testy E2E Playwright z obsługą i18n PL/EN.

## [2026-11-28] Alerty działań dla serii hodowlanych

- Dodano czerwony wykrzyknik przy numerze aktywnej serii hodowlanej, której termin kolejnego działania przypada dziś lub jest zaległy, z zachowaniem granic dnia dla strefy czasowej.
- Zapewniono dostępność alertu przez podpowiedź (tooltip) oraz etykietę czytnika ekranu (aria-label) z nazwą działania i terminem w języku polskim oraz angielskim.
- Dodano testy jednostkowe reguł alertu w Elm oraz scenariusz E2E w Playwright i zaktualizowano specyfikację OpenSpec.

## [2026-11-28] Kalendarz prac w hodowli matek

- Dokończono implementację kalendarza prac w hodowli matek (`queen-rearing-work-calendar`): naprawiono nadpisanie stylów przycisków kalendarza w `styles.css` (`.qr-custom-btn`), aby wydarzenia bieżące, zaległe i przyszłe miały wyraźne rozróżnienie wizualne
- Doprecyzowano obliczanie i sortowanie dat etapów w `QueenRearing/Domain.elm` oraz dodano testy jednostkowe i E2E (w tym weryfikację kolorów tła dla terminów zaległych, bieżących i przyszłych)
- Zaktualizowano specyfikację `openspec/specs/queen-rearing/spec.md` i zarchiwizowano zmianę `2026-11-28-queen-rearing-work-calendar`

## [2026-11-28] Fix OpenSpec validation errors

- Fixed `spec/queen-rearing-methods` by adding required Purpose and Requirements sections, RFC 2119 keywords, and scenario formatting to meet strict OpenSpec validation
- Fixed `change/google-analytics-integration` delta syntax by introducing structured Requirement and Scenario blocks for privacy-and-consent capability

## [2026-11-28] Settings buttons color guidelines

- Fixed section-toggle buttons to display a lime (light-green) surface in both light and dark mode by removing the `bg-transparent` override from `settings-section-toggle` CSS class
- Added the four new color-role requirements (dark-green nav/add/theme-toggle, lime section toggles, red destructive actions, keyboard focus contrast) to the canonical `ui-theme-colors` spec
- Extended the E2E test `settings actions keep semantic colors and keyboard focus in both themes` to assert a non-transparent background on section-toggle buttons in both themes

## [2026-11-21] Walidacja nowych specyfikacji OpenSpec

- Doprecyzowano scenariusze filtrów, niepełnych danych analitycznych, eksportu Google oraz powiązanie zmian kolorów z istniejącymi wymaganiami.

## [2026-11-21] Specyfikacja eksportu serii do Google Calendar

- Dodano zmianę OpenSpec opisującą eksport terminów serii hodowlanej jako wydarzeń Google Calendar i zadań Google Tasks.

## [2026-11-21] Specyfikacja alertów serii hodowlanych

- Dodano zmianę OpenSpec opisującą czerwony wykrzyknik przy aktywnych seriach z działaniem zaplanowanym na dziś lub po terminie.

## [2026-11-21] Standard komponentów i przycisków

- Dodano propozycję OpenSpec ujednolicenia wyglądu komponentów oraz rozmieszczenia akcji.

## [2026-11-21] Propozycje usprawnień Hodowli matek

- Dodano osobne zmiany OpenSpec dla wyszukiwania i filtrowania serii, kalendarza prac oraz zestawień skuteczności hodowli.

## [2026-11-21] Powrót po usunięciu zasobu hodowlanego

- Kliknięcie kosza w szczegółach serii, matki reprodukcyjnej, startera lub finishera wraca do odpowiedniej listy.

## [2026-11-21] Naprawa ustawień i testów E2E hodowli matek

- Przywrócono odczyt ustawienia włączającego hodowlę matek i zaktualizowano scenariusze E2E do tworzenia zaplanowanych serii.

## [2026-11-21] Naprawa testów Elm hodowli matek

- Dostosowano testy walidacji harmonogramu i sortowania serii do aktualnych reguł domenowych.

## [2026-11-21] Numer serii z rokiem i licznikiem rocznym

- Numery serii mają format `RRRR/N`, a kolejny numer jest przydzielany osobno dla każdego roku.

## [2026-11-21] Serie hodowlane od najwyższego numeru

- Lista serii jest sortowana malejąco według numeru, niezależnie od statusu i terminu kolejnego działania.

## [2026-11-21] Dane serii wymagane przy rozpoczęciu

- Planowaną serię można utworzyć bez wyboru matki reproduktorki i liczby larw; oba pola są wymagane przy jej rozpoczęciu.

## [2026-11-21] Doprecyzowanie przeniesienia do finiszera

- Oś czasu pokazuje przeniesienie do finiszera w dniu następującym po czasie pracy startera.

## [2026-11-21] Doprecyzowanie dnia 0 harmonogramu matek

- Opisano dzień 0 jako przekładanie larw i umieszczenie ich w starterze.

## [2026-11-21] Domyślny harmonogram hodowli matek

- Dopasowano domyślny czas w starterze do 1 dnia, izolację do 10. dnia i wygryzienie do 12. dnia zgodnie z kalendarzem Starter–Finisher.

## [2026-11-21] Poprawa asercji testów hodowli matek

- Zaktualizowano oczekiwane komunikaty błędów E2E do polskich tłumaczeń wyświetlanych przez aplikację.

## [2026-11-21] Ujednolicenie pól szczegółów serii hodowlanej

- Pola tekstowe i dropdowny w szczegółach serii mają teraz ten sam rozmiar i kolorystykę co pola w szczegółach ula.

## [2026-11-21] Tłumaczenie komunikatów błędów według języka

- Dodano polskie komunikaty dla błędów walidacji, operacji hodowlanych i typowych błędów Firebase; okno usuwania konta korzysta z tych samych tłumaczeń.

## [2026-11-21] Polskie tłumaczenie błędu odwołania do dokumentu

- Błąd nieprawidłowej ścieżki dokumentu Firestore jest wyświetlany po polsku przy polskim języku aplikacji.

## [2026-11-21] Naprawa tworzenia serii wychowu

- Numer serii jest przydzielany z licznika odczytywanego w transakcji Firestore, bez próby pobierania zapytania kolekcji w transakcji.

## [2026-11-21] Naprawa nieaktualnych scenariuszy E2E

- Uodporniono test zgody na zapisany wybór i zaktualizowano test edycji matki reprodukcyjnej do widoku szczegółowego.

## [2026-11-21] Szczegóły matek reprodukcyjnych

- Dodano widok szczegółowy matki z informacjami o jej oznakowaniu, statusie i powiązanych seriach oraz akcjami edycji i usuwania.

## [2026-11-21] Uproszczenie list zasobów hodowlanych

- Usunięto przyciski edycji z list matek reprodukcyjnych, starterów i finisherów, a usuwanie oznaczono ikoną kosza.

## [2026-11-21] Podział testów E2E według widoków

- Rozdzielono scenariusze E2E na pliki dotyczące list pasiek, pasiek towarowych, trutowisk, hodowli matek oraz logowania i ustawień.

## [2026-11-21] Aktualizacja selektorów E2E hodowli matek

- Dostosowano testy E2E formularzy reproduktorek, starterów i finisherów do identyfikatorów pól zawierających typ zasobu.

## [2026-11-21] Poprawa typu formularza zasobów

- Poprawiono adnotację typu słownika formularza, aby kompilacja Elm przechodziła przed uruchomieniem testów.

## [2026-11-21] Ikony akcji szczegółów zasobów

- Przyciski edycji i usuwania startera oraz finishera zastąpiono ikonami ołówka i kosza.

## [2026-11-21] Ukrycie listy zasobów w szczegółach

- Szczegóły startera i finishera pokazują wyłącznie wybrany zasób, kalendarz serii oraz akcje edycji i usuwania.

## [2026-11-21] Edycja startera i finishera w szczegółach

- Usunięto formularz dodawania ze szczegółów zasobu; pola nazwy i numeru ula pojawiają się tylko podczas edycji i znikają po zapisie lub anulowaniu.

## [2026-11-21] Rozdzielenie pól zasobów hodowlanych

- Pola numeru ula i nazwy w formularzach starterów, finisherów i matek hodowlanych przechowują teraz niezależne wartości.

## [2026-11-21] Polskie tłumaczenie błędu daty przekładania

- Komunikat o nieprawidłowej dacie przekładania larw jest wyświetlany po polsku przy polskim języku aplikacji.

## [2026-11-21] Usunięcie pola strefy czasowej z serii hodowlanej

- Usunięto pole IANA strefy czasowej z formularza startu serii i szczegółów serii.

## [2026-11-21] Poprawa walidacji specyfikacji kalendarza zasobów

- Uzupełniono zmieniony wymóg rezerwacji o zachowane scenariusze z głównej specyfikacji.

## [2026-11-21] Szczegóły starterów i finisherów

- Kliknięcie zasobu otwiera kalendarz serii, które go używają; startery i finishery mają też edytowalne nazwy.

## [2026-11-21] Widok szczegółów serii wychowu

- Lista serii pokazuje numer, stan i daty, a kliknięcie otwiera pełny widok serii z ikoną kosza.

## [2026-11-21] Testy E2E widoku serii wychowu

- Scenariusze E2E uwzględniają przechodzenie między listą a szczegółami serii.

## [2026-11-21] Aktualizacja testu Elm zasobów wychowu

- Test kodowania kolonii uwzględnia teraz pole nazwy startera lub finishera.

## [2026-11-21] Kalendarz zajętości starterów i finisherów

- Dodano OpenSpec dla kalendarza dostępności zasobów z regułą ponownego użycia od dnia zakończenia poprzedniej serii.

## [2026-11-21] Numerowanie serii hodowlanych

- Serie hodowlane otrzymują kolejne numery naturalne, niezależnie od roku.

## [2026-11-21] Oś czasu serii hodowli matek

- Każda seria pokazuje etapy przekładania larw, startera, finishera, opcjonalnego inkubatora i wygryzienia.

## [2026-11-21] Poprawa dat w testach E2E wychowu matek

- Dostosowano wartości pól daty w scenariuszach E2E do formatu `YYYY-MM-DD`.

## [2026-11-21] Testy harmonogramu wychowu matek

- Zaktualizowano testy Elm dla dat przekładania i etapów serii bez godziny.

## [2026-11-21] Szybsze aktualizacje hodowli matek

- Dane hodowli matek są aktualizowane na bieżąco przez nasłuch Firestore; migracja starych danych uruchamia się tylko przy pierwszym wczytaniu.

## [2026-11-21] Data przekładania larw bez godziny

- Seria wychowu matek zapisuje i wyświetla datę przekładania larw bez wyboru godziny i minut.

## [2026-11-21] Styl pola aktywnej matki reprodukcyjnej

- Ujednolicono wygląd wyboru aktywnej matki reprodukcyjnej z wyborem typu uliku weselnego.

## [2026-11-21] Naprawa pomiaru coverage w CI

- Ustawiono Node 20 w jobie `elm-coverage`, aby uniknąć błędu inicjalizacji portów `elm-test` na Node 24.

## [2026-11-21] Uproszczenie listy reproduktorek

- Usunięto akcję „Wycofaj” oraz widoczny status aktywności reproduktorek z widoku zasobów.

## [2026-11-21] Aktualizacja asercji E2E kolorów opalitków

- Dostosowano oczekiwany tekst reproduktorki do ujednoliconych etykiet kolorów.

## [2026-11-21] Ujednolicone kolory opalitków

- Dodano kolorowe emotikony i tłumaczenia kolorów opalitków w ulach, ulikach oraz hodowli matek.

## [2026-11-21] Sekcje zasobów hodowli matek jak w ustawieniach

- Ujednolicono nagłówki i strzałki zwijania sekcji zasobów ze stylem sekcji w Ustawieniach.

## [2026-11-21] Numery uli hodowli matek jako liczby całkowite

- Zmieniono numery uli reproduktorek, starterów i finisherów na wartości całkowite w modelu i zapisie Firestore.

## [2026-11-21] Główne kolekcje hodowli matek

- Przeniesiono matki reprodukcyjne, startery, finishery i serie hodowlane do kolekcji głównych Firestore z kontrolą właściciela przez `userId` oraz migracją istniejących danych.

## [2026-11-21] Odświeżanie danych hodowli matek

- Po udanych zmianach w hodowli matek i zasobach aplikacja ponownie pobiera dane z Firestore.

## [2026-11-21] Styl przycisku przenoszenia ulika

- Dopasowano rozmiar i wygląd przycisku „Przenieś” do przycisku „Zapisz”, zachowując żółte kolory akcji z ikoną 🚚.

## [2026-11-21] Równa wysokość przycisków zmiany stanu

- Ustawiono jednakową wysokość przycisków zmieniających stan ulika.

## [2026-11-21] Równa szerokość przycisków edycji notatki

- Ustawiono taką samą szerokość przycisków „Zapisz” i „Anuluj” podczas edycji notatki.

## [2026-11-21] Ukrywanie przycisku Google po zalogowaniu

- Wyczyść przycisk Google Identity Services po zalogowaniu i dodaj test jego usunięcia z widoku aplikacji.

## [2026-11-21] Renderowanie przycisku Google po wylogowaniu

- Ponownie renderuj oficjalny przycisk logowania po powrocie z widoków aplikacji.

## [2026-11-21] Testy logowania Google

- Zaktualizowano testy e2e dla przycisku Google Identity Services i ustabilizowano jego renderowanie po uruchomieniu Elm.

## [2026-11-21] Oficjalny przycisk logowania Google

- Zastąpiono własny przycisk przyciskiem Google Identity Services i połączono go z logowaniem Firebase.

## [2026-11-21] Ciemnoniebieskie tło przycisku logowania Google

- Ustawiono wyraźnie ciemniejszy, nasycony niebieski kolor tła przycisku logowania Google.

## [2026-11-21] Niebieski przycisk logowania Google

- Dopasowano wymiary i zaokrąglenie przycisku logowania Google do stylu przycisku „Zasoby”, zachowując niebieski kolor.

## [2026-11-21] Żółty przycisk zabierania matki

- Dopasowano wygląd przycisku „zabieram matkę (B)” do przycisku „Zaopalitkuj”.

## [2026-11-21] Zaokrąglone przyciski akcji destrukcyjnych

- Zaokrąglono rogi czerwonych przycisków akcji, w tym „❌ Matecznik się nie wygryzł (B)”.

## [2026-11-21] Żółte przyciski przenoszenia ulików

- Ustawiono żółte tło wszystkich przycisków z ikoną ciężarówki.

## [2026-11-21] Wskaźnik ładowania pasieczysk

- Podczas pobierania pasieczysk wyświetlaj krótkie animowane kółko zamiast komunikatu o pustej liście.

## [2026-11-21] Styl przycisku wygryzienia matki

- Dopasowano kolor i wygląd przycisku „🦋 Matka się wygryzła (N)” do przycisku „Zasoby”.

## [2026-11-21] Żółte przyciski edycji

- Ujednolicono tło, kolor i obramowanie przycisków z ikoną ✏️ ze stylem „🏷️ Zaopalitkuj”.

## [2026-11-21] Styl przycisków anulowania

- Ujednolicono kolor i wygląd przycisków „Anuluj” ze stylem przycisku „Usuń konto”.

## [2026-11-21] Czerwone przyciski usuwania

- Ustawiono czerwone tło wszystkich przycisków z ikoną kosza.

## [2026-11-21] Uproszczenie edytora korpusów

- Przeniesiono opis edytora korpusów do dymku informacyjnego obok tytułu.

## [2026-11-21] Wysokość przycisków akcji destrukcyjnych

- Ustawiono minimalną wysokość przycisku „Matecznik się nie wygryzł (B)” na 36 px, zgodnie z przyciskiem opróżniania ulika.

## [2026-11-21] Wysokość przycisku usuwania konta

- Ustawiono minimalną wysokość przycisku „Usuń konto” na 36 px, zgodnie z przyciskiem opróżniania ulika.

## [2026-11-21] Styl przycisku nieudanego matecznika

- Dopasowano przycisk „❌ Matecznik się nie wygryzł (B)” do stylu „🧹 Opróżnij ulik (P)”.

## [2026-11-21] Styl przycisku dyktowania

- Dopasowano kolor i wygląd przycisku „🎤 Dyktuj” do przycisku „Zaopalitkuj”.

## [2026-11-21] Styl przycisku zrzutu ula

- Dopasowano kolor i wygląd przycisku „📸 Zrzut Ula” do przycisku „Zaopalitkuj”.

## [2026-11-21] Styl przycisku zapisywania notatki

- Ujednolicono wygląd przycisku „Zapisz Notatkę” ze stylem przycisków zapisu w widoku Zasobów.

## [2026-11-21] Pionowy układ przycisków stanu ulika

- Ułożono przyciski zarządzania stanem ulika weselnego jeden pod drugim.

## [2026-11-21] Aktualizacja testu edytora korpusów

- Dostosowano oczekiwaną kolejność po upuszczeniu korpusu pod korpusem z matką.

## [2026-11-21] Przyciski stanów ulika w dwóch kolumnach

- Ułożono akcje zarządzania stanem ulika weselnego obok siebie w siatce dwóch kolumn.

## [2026-11-21] Styl przycisku opróżniania ulika

- Dopasowano wygląd i kolor przycisku „Opróżnij ulik (P)” do przycisku „Usuń konto”.

## [2026-11-21] Styl przycisku utraty matki

- Dopasowano wygląd i kolor przycisku „Matka strutowiała / zniknęła (B)” do przycisku „Usuń konto”.

## [2026-11-21] Styl przycisku unasiennienia matki

- Ujednolicono wygląd i kolor przycisku „Matka się unasienniła (UNC)” z przyciskiem „Zasoby”.

## [2026-11-21] Przeciąganie korpusów ula

- Ujednolicono przeciąganie i upuszczanie korpusów z mechanizmem używanym na listach pasieczysk i uli.

## [2026-11-21] Styl przycisku zaopalitkowania

- Dopasowano wygląd przycisku „Zaopalitkuj” do przycisku „Poddano matecznik”.

## [2026-11-21] Styl przycisku opróżniania ulika

- Dopasowano wygląd przycisku „Opróżnij ulik” do przycisku „Poddano matecznik”.

## [2026-11-21] Kolor przycisku unasiennienia matki

- Dopasowano tło przycisku „Matka się unasienniła” do przycisku „Zasoby”.

## [2026-11-21] Zaokrąglony przycisk usuwania konta

- Dopasowano zaokrąglenie przycisku „Usuń konto” do przycisku „Zasoby”.

## [2026-11-21] Akcje ulików weselnych obok nazwy

- Przeniesiono przyciski przenoszenia, edycji i usuwania do nagłówka karty ulika, obok jego nazwy.

## [2026-11-21] Akcje pasieczysk obok taga

- Przeniesiono edycję i usuwanie pasiek towarowych oraz trutowisk do wiersza z tagiem typu pasieki, po jego prawej stronie.

## [2026-11-21] Akcje trutowisk w nagłówku karty

- Przeniesiono edycję i usuwanie do prawej strony wiersza z tagiem, zaraz po nazwie.

## [2026-11-21] Akcje pasiek towarowych w nagłówku karty

- Przeniesiono edycję i usuwanie obok taga typu pasieki, a tag ustawiono zaraz po nazwie.

## [2026-11-21] Uproszczenie akcji na kartach uli towarowych

- Usunięto przycisk edycji nazwy i przeniesiono kosz obok nazwy ula, po prawej stronie.

## [2026-11-21] Uzupełnienie specyfikacji kolorów

- Zastąpiono placeholder w sekcji Purpose specyfikacji `ui-theme-colors` opisem jej zakresu.

## [2026-11-21] Semantyczne kolory akcji w Ustawieniach

- Ujednolicono kolory nawigacji, dodawania, przełączania motywu, zwijania sekcji oraz czerwonych akcji usuwania i anulowania.
- Dodano test E2E stylów, fokusu klawiatury i motywów jasnego oraz ciemnego.

## [2026-11-21] Specyfikacja kolorów akcji pasieczysk i uli

- Dodano zmianę OpenSpec opisującą semantyczne kolory akcji w pasieczyskach i ulach towarowych w obu motywach.

## [2026-11-21] Specyfikacja kolorów przycisków Ustawień

- Przeniesiono brief z TODO do zmiany OpenSpec opisującej role kolorów przycisków Ustawień w obu motywach.

## [2026-11-20] Wyraźniejsze przyciski zapisu

- Wzmocniono wygląd przycisków zapisu w formularzach i oknach dialogowych.

## [2026-11-20] Zielona paleta i kolory stanów ulików

- Ujednolicono zielone akcje, czerwone usuwanie oraz kolory i wyróżnienie aktualnego stanu uliku weselnego.

## [2026-11-20] Przyciemnienie przycisków

- Zmieniono wspólny kolor przycisków na ciemny grafit, dopasowany do ikony menu.

## [2026-11-20] Poprawka trybów kolorystycznych Tailwind

- Powiązano wariant `dark:` Tailwinda z klasą `.dark` i synchronizowano ją z zapamiętanym ustawieniem motywu.

## [2026-11-20] Zmiana koloru przycisków

- Ustawiono wspólny kolor przycisków na `oklch(52.7% 0.154 150.069)`, zachowując wcześniej ustalone wyjątki.

## [2026-11-20] Doprecyzowanie przycisku przenoszenia ulika

- Zmieniono nazwę testową kontrolki na `MoveMatingHive` i dodano podpowiedź „Przenieś ulik na inne trutowisko”.

## [2026-11-20] Ulepszony przycisk zmiany motywu

- Dodano opis kierunku zmiany motywu oraz gwiazdki w przycisku trybu ciemnego; przycisk trybu jasnego ma jasne tło i ikonę słońca.

## [2026-11-20] Ujednolicenie kolorów przycisków

- Ustawiono lime dla przycisków akcji, głęboki czerwony dla usuwania konta oraz wspólny styl powrotu z zasobów hodowli matek.

## [2026-11-20] Jasnozielony interfejs i przyciski korpusów

- Ujednolicono przyciski dodawania korpusu nad i pod przy pomocy klas Tailwind oraz rozjaśniono tło aplikacji w trybie jasnym.

## [2026-11-20] Wydzielenie zasobów hodowli matek

- Dodano widok z trzema zwijanymi sekcjami do zarządzania reproduktorkami, starterami i finisherami.
- Przeniesiono formularze i listy zasobów z widoku serii, dodano obsługę ras i linii z ustawień oraz dostosowano testy E2E.

## [2026-11-20] Usunięcie przycisku Ustawienia z hodowli matek

- Usunięto przycisk „Ustawienia” z nagłówka widoku hodowli matek.

## [2026-11-20] Ujednolicenie stylu przycisków

- Dodano wspólny styl Tailwind dla przycisków oraz zielone kolory akcji i czerwone dla anulowania, odrzucania i usuwania.

## [2026-11-20] Dokończenie polityki prywatności

- Domknięto dwujęzyczny dialog polityki, testy tej zmiany i synchronizację specyfikacji przed archiwizacją.

## [2026-11-20] Prywatność i zgody

- Dodano dwujęzyczną politykę prywatności, baner wyboru pamięci oraz ustawienia zgód z zapisem w localStorage.
- Dodano testy tłumaczeń Elm i scenariusze E2E dla polityki oraz wyborów prywatności.

## [2026-11-20] Aktualizacja README na podstawie OpenSpec

- Przepisano README.md z pełnym opisem dostępnej i planowanej funkcjonalności na podstawie wszystkich specyfikacji OpenSpec (`main-navigation`, `apiary-views`, `hives`, `mating-apiaries`, `queen-rearing`, `nfc-and-data`, `settings-and-user`, `account-deletion`, `firestore-access-control`, `privacy-and-consent`).

## [2026-11-20] Stabilizacja testu przeciągania kart

- Dodano pośrednie kroki ruchu myszy w przeciąganiu kart, aby stabilnie wywoływać zdarzenia dragover.

## [2026-11-20] Synchronizacja i archiwizacja usuwania konta

- Zsynchronizowano wymagania samodzielnego usuwania konta z główną specyfikacją i zarchiwizowano zmianę OpenSpec.

## [2026-11-20] Poprawione upuszczanie kafelków na końcu listy

- Zapamiętuj ostatnią kartę pod kursorem podczas przeciągania, aby umożliwić przeniesienie kafelka na ostatnią pozycję.

## [2026-11-20] Poprawa frazy potwierdzającej usunięcie konta

- Poprawiono literówkę „koto” na „konto” w dialogu, walidacji i specyfikacjach usuwania konta.

## [2026-11-20] Samodzielne usuwanie konta bez Functions

- Usunięto Firebase callable function i przełączono usuwanie konta na Firebase client SDK.

## [2026-11-19] Synchronizacja i archiwizacja kontroli dostępu

- Dodano główne specyfikacje kontroli dostępu Firestore i kolejności pasieczysk oraz zarchiwizowano zmianę `firestore-access-control`.

## [2026-11-19] Usunięcie udostępniania pasiek

- Usunięto współdzielenie i odczyty współpracowników; listę pasiek ograniczono do własności zalogowanego użytkownika i pobiera się szybciej równolegle.
- Zmieniono reguły Firestore na dostęp właściciela oraz zaktualizowano OpenSpec, dokumentację i testy.

## [2026-11-19] Synchronizacja i archiwizacja podsumowania alertów trutowiska

- Zsynchronizowano główną specyfikację mating-apiaries o wymagania alertów na karcie trutowiska i zarchiwizowano zmianę mating-apiary-attention-summary w OpenSpec.

## [2026-11-19] Synchronizacja danych po powrocie z list i szczegółów

- Przy powrocie do listy pasieczysk zsynchronizuj aktualne ule i uliki z kartami pasieczysk, aby podsumowania odzwierciedlały ostatnie zmiany.

## [2026-11-19] Odświeżanie podsumowania trutowiska

- Synchronizuj listę ulików w danych trutowiska po odebraniu zmian, aby liczba ulików i zliczenia stanów były aktualne.

## [2026-11-19] Podsumowanie alertów ulików na karcie trutowiska

- Dodano czerwony wykrzyknik przy karcie trutowiska z listą nazw alertowych ulików w tooltipie i etykiecie dostępności.
- Wydzielono wspólną logikę sprawdzania alertów dla ulików i zachowano brak alertu dla pasiek towarowych oraz trutowisk bez wymagających akcji ulików.
- Dodano testy jednostkowe Elm dla filtrowania nazw ulików i formatowania podsumowania oraz test E2E weryfikujący wyświetlanie, fokus i brak nawigacji po kliknięciu wykrzyknika.

## [2026-11-19] Animacja przeciągania korpusów

- Dodano animowane podświetlenie przeciąganego korpusu, płynne reakcje stref upuszczania i efekt uchwytu z klasami Tailwind.

## [2026-11-19] Widoczna instrukcja edytora korpusów

- Przeniesiono opis zarządzania i instrukcję przeciągania korpusów z dymku do widocznej treści edytora.

## [2026-11-19] Synchronizacja i archiwizacja styli ustawień oraz Tailwind CSS

- Zaktualizowano główną specyfikację settings-and-user o wymagania spójnego wyglądu kontrolek liczbowych i przełączników modułów.
- Zarchiwizowano zmianę standardize-settings-controls-and-tailwind w OpenSpec.

## [2026-11-19] Implementacja i archiwizacja alertów uwagi ulików weselnych

- Zaimplementowano weryfikację alertów uwagi na liście ulików weselnych oraz rozszerzono testy E2E o termin 30 dni i wielokrotne powody.
- Zsynchronizowano główną specyfikację mating-apiaries i zarchiwizowano zmianę mating-hive-attention-alerts w OpenSpec.

## [2026-11-19] Propozycja ujednolicenia styli ustawień

- Dodano zmianę OpenSpec dla integracji Tailwind CSS i spójnego wyglądu pól liczbowych oraz przełączników modułów.

## [2026-11-19] Synchronizacja i archiwizacja obsługi języków

- Przeniesiono wymagania wyboru języka do głównej specyfikacji i zarchiwizowano zmianę OpenSpec.

## [2026-11-19] Dostosowany test przeciągania korpusów

- Test edytora korpusów korzysta z uchwytu przeciągania i nowych stref upuszczania.

## [2026-11-19] Poprawione przeciąganie korpusów

- Dodano uchwyt do przeciągania i ustalanie miejsca upuszczenia po pozycji kursora lub palca.

## [2026-11-19] Aktualizacja oczekiwań testów ustawień

- Dopasowano testy E2E do krótszej etykiety ustawień.

## [2026-11-19] Krótsza etykieta ustawień

- Zmieniono polską etykietę sekcji ustawień na „Ustawienia”.

## [2026-11-19] Porządki dokumentacji i testy reguł Firestore

- Zaktualizowano instrukcje uruchamiania testów, usunięto nieaktualną dokumentację widoków i dodano osobny cel testów reguł Firestore.

## [2026-11-19] Polskie tłumaczenie hodowli matek

- Przetłumaczono formularze, statusy, terminy i akcje w widoku hodowli matek.

## [2026-11-19] Poprawione testy E2E hodowli matek

- Dostosowano asercje i selektory scenariuszy hodowli matek do polskich tłumaczeń interfejsu.

## [2026-11-19] Testy E2E w obu językach

- Dodano angielski wariant testu list pasieczysk, poprawiono polskie asercje i ustabilizowano selektory akcji niezależnie od tłumaczeń.

## [2026-11-19] Dokończenie tłumaczeń widoków

- Przetłumaczono etykiety, podpowiedzi, osie czasu, historię i okna dialogowe szczegółów uli, ulików oraz pasieczysk.
- Przekazano aktywne tłumaczenia do nawigacji, powiadomień, okien dialogowych i widoku hodowli matek.

## [2026-11-19] Kontynuacja tłumaczeń widoków

- Zastąpiono część polskich podpowiedzi przycisków akcji uli i ulików wspólnymi tłumaczeniami.
- Ujednolicono etykietę pozycji hodowli matek w nawigacji z aktywnym językiem.

## [2026-11-19] Tłumaczenie ustawień aplikacji

- Dodano tłumaczenia polskie i angielskie etykiet, opisów, podpowiedzi i pól konfiguracji na ekranie ustawień.

## [2026-11-19] Tłumaczenie listy pasiek

- Przeniesiono etykiety stanów, podsumowania uli i podpowiedzi na liście pasiek do wspólnego modułu tłumaczeń.

## [2026-11-19] Przekazanie tłumaczeń do ekranów szczegółów

- Przekazano aktywny rekord tłumaczeń do ekranów uli, ulików weselnych, trutowiska i listy uli oraz przetłumaczono ich podstawowe akcje i nawigację.

## [2026-11-19] Typowany wybór języka aplikacji

- Dodano typ `Language`, centralne tłumaczenia PL/EN, selector ustawień oraz trwałość języka w localStorage i ustawieniach użytkownika.
- Dodano testy Elm i E2E dla kompletności tłumaczeń, dekodowania języka oraz zachowania po odświeżeniu i ponownym logowaniu.

## [2026-11-19] Stabilizacja testów przełączników pasiek

- Ustabilizowano dwa testy E2E przełączania modułów pasieczysk i doprecyzowano wybór przycisku nawigacji.

## [2026-11-19] Filtr ulików wymagających akcji

- Dodano propozycję OpenSpec dla opcjonalnego filtrowania ulików weselnych, których termin przypada dziś lub już minął.

## [2026-11-19] Alerty na poziomie trutowisk

- Dodano propozycję OpenSpec dla wykrzyknika przy trutowisku z listą nazw ulików wymagających natychmiastowej akcji.

## [2026-11-19] Specyfikacja sortowania drag-and-drop

- Dodano zmianę OpenSpec opisującą zastąpienie strzałek przeciąganiem i upuszczaniem dla pasiek, uli towarowych i ulików weselnych.

## [2026-11-19] Menu górne dopasowane do języka i układu

- Przeniesiono hamburger na lewą stronę górnego paska, ułożono pozycje menu pionowo i przeniesiono do niego ustawienia oraz wylogowanie.
- Etykiety menu zmieniają się zgodnie z wybranym językiem.

## [2026-11-19] Wybór języka i zwinięte sekcje ustawień

- Dodano wybór polskiego lub angielskiego języka z zapisem preferencji w ustawieniach użytkownika i przeglądarce.
- Ustawiono domyślne zwijanie sekcji ustawień.

## [2026-11-19] Tłumaczenie ustawień hodowli matek

- Przetłumaczono opisy, przełącznik i etykiety pól sekcji hodowli matek na język polski.

## [2026-11-19] Polska nazwa sekcji hodowli matek

- Zmieniono nagłówek sekcji Queen Rearing w ustawieniach na „Hodowla matek”.

## [2026-11-19] Katalog TODO na pomysły

- Dodano katalog `TODO/` jako lokalne brudnopisy (pominięty przez git via `.gitignore`)
- Przeniesiono opis zadania `firebase_environments.md` do `TODO/`

## [2026-11-19] Collapsible settings sections

- Added `SettingsSection` union type and `expandedSettingsSections` field to `Model`; all sections start expanded by default.
- Each section heading in Settings is now a clickable toggle button with a ∨/∧ chevron icon and `aria-expanded` attribute.
- Added `ToggleSettingsSection` message handled in `Main.elm` to collapse/expand individual sections.
- Updated `openspec/specs/settings-and-user/spec.md` with collapsible-sections requirements.
- Added two Playwright E2E scenarios covering default-expanded state and collapse/expand behaviour.

## [2026-11-19] Archive queen rearing and apiary navigation

- Synced the apiary views, main navigation, queen rearing, settings, and CI deltas into the main specs and archived the completed change.

## [2026-11-19] Powrót do aktualnego trutowiska uliku

- Zachowano identyfikator trutowiska przy wczytywaniu uliku z Firestore, aby powrót z linku NFC prowadził do jego obecnego miejsca.

## [2026-11-19] Ujednolicone kontrolki ustawień

- Dodano integrację Tailwind z Vite oraz wspólne style pól liczbowych i przełączników modułów w ustawieniach.

## [2026-11-19] Jednowierszowe przełączniki pasiek

- Przeniesiono checkboxy pasieki towarowej i trutowiska do jednego wiersza z ich etykietami.

## [2026-11-19] Navigation and voice fixes

- Synced current-apiary back navigation and commercial-hive voice dictation behavior into the main specs; added E2E coverage for relocation navigation and dictated note text.

## [2026-11-19] Filtr ulików wymagających akcji

- Dodano checkbox filtrujący uliki weselne według terminów przypadających dziś lub wcześniej oraz stanu bezmatek.
- Dodano stan pustego wyniku i testy Elm oraz Playwright.

## [2026-11-19] Self-service account deletion proposal

- Added an OpenSpec proposal for confirmed account deletion, including Firebase Authentication and associated Firestore data.

## [2026-11-20] Przeciąganie i upuszczanie kolejności

- Dodano trwałe przeciąganie pasiek, uli i ulików weselnych z zachowaniem elementów ukrytych filtrem oraz testy Elm i E2E.

## [2026-11-20] Naprawa testów E2E

- Testy aplikacji akceptują niezbędną pamięć, a sortowanie uli zachowuje osobną kolejność dla każdej pasieki.

## [2026-11-21] Ujednolicenie stylu przycisków

- Przyciski dodawania, zapisywania i przenoszenia ulika otrzymały wspólny styl akcji z widoku hodowli matek.

## [2026-11-21] Styl przycisku kopiowania NFC

- Przyciski kopiowania linku NFC mają teraz ten sam żółty styl co „Zaopalitkuj”.

## [2026-11-21] Pionowy formularz nowej serii matek

- Pola i przycisk tworzenia serii w widoku Hodowla matek są teraz ułożone jeden pod drugim.

## [2026-11-21] Oś czasu harmonogramu hodowli matek

- Ustawienia hodowli matek pokazują oś czasu z opisem dnia przekładania, przeniesienia do startera, izolacji i wygryzienia.

## [2026-11-21] Domyślna liczba larw w serii

- Formularz uruchamiania serii uzupełnia liczbę przełożonych larw wartością z ustawień hodowli matek.

## [2026-11-21] Naprawa testu usuwania serii matek

- Test E2E sprawdza automatyczny powrót do listy po usunięciu serii.

## [2026-11-21] Specyfikacja obecnej hodowli matek

- Uaktualniono bazową specyfikację OpenSpec do aktualnych wartości domyślnych harmonogramu i sortowania serii.

## [2026-12-03] Unify component and button standards

- Added shared semantic button, form, card, section header, modal, and action-group styles in `frontend/src/styles.css` and `frontend/src/Ui/Components.elm`.
- Migrated `Main.elm`, `Settings.elm`, `ApiaryList.elm`, `PasieczyskoTowarowe.elm`, `HiveDetail.elm`, `Trutowisko.elm`, `UlikDetail.elm`, `QueenRearing.elm`, and `QueenRearingResources.elm` to the unified standards while preserving domain-specific status, NFC, and voice colors.
- Reconciled `commercial-apiary-hive-button-colors` with the unified button roles and added component/E2E tests (`UiComponentsTest.elm`, `e2e/component-standards.spec.js`).

## [2026-12-03] Add OpenSpec for Firebase user geography and module usage analytics

- Added OpenSpec change `firebase-usage-analytics` (`proposal.md`, `design.md`, `tasks.md`, and `specs/firebase-usage-analytics/spec.md`) specifying consent-gated Firebase Analytics for user geography/language and usage tracking across Queen Rearing, Mating Hives Management, and Commercial Hives Management (*ule towarowe*).

## [2026-12-03] Independent starter/finisher assignment, conflict warnings, and Trello export data model

- Added independent starter and finisher assignment (`AssignRearingBatchResources` / `jsAssignRearingBatchResources`) in any batch status without modifying batch `status`, with real-time conflict warnings and same-day handover (`EndA == StartB`) support.
- Updated finisher reservation checks so `W_STARTERZE` batches with pre-assigned finishers reserve their finisher period, and added `checkColonyAssignment`, `isHandover`, `buildTrelloBatchExport`, and `trelloBatchExportEncoder` as the structured foundation for Trello card export.
- Added Elm unit tests, Playwright E2E tests, and updated `openspec/specs/queen-rearing/spec.md`.

## [2026-12-03] Archive OpenSpec change 2026-12-03-breeding-frames-and-nfc

- Synced and archived `openspec/changes/2026-12-03-breeding-frames-and-nfc` to `openspec/changes/archive/2026-12-03-breeding-frames-and-nfc` (main `queen-rearing` spec was already in sync).

## [2026-12-03] Archive OpenSpec change queen-rearing-trello-integration

- Synced `openspec/changes/queen-rearing-trello-integration/specs/queen-rearing/spec.md` into `openspec/specs/queen-rearing/spec.md` (+1 requirement added) and archived the change to `openspec/changes/archive/2026-12-03-queen-rearing-trello-integration`.

## [2026-12-04] Fix date handling in mating apiary E2E tests

- Updated `e2e/mating-apiaries.spec.js` date helpers to use local dates, matching the app's `currentDate`, so alert/filter tests are stable around midnight and in non-UTC timezones.

## [2026-12-04] Tag and clarify uncommitted OpenSpec changes

- Tagged all 17 uncommitted spec files with `#TO_REVIEW`.
- Clarified `allowed-emails-login-restriction` proposal, spec, and notes with allowlist decisions (Firestore storage, console-only management, fail behavior, UI, and sharing interaction).

## [2026-12-04] Doprecyzowanie pozostałych propozycji OpenSpec

- Dopisano decyzje projektowe, wymagania i scenariusze do 16 pozostałych propozycji OpenSpec oraz uzupełniono ich pliki `notes_and_questions.md`.
- Zdjęto znacznik `#TO_REVIEW` ze wszystkich doprecyzowanych specyfikacji i naprawiono ostrzeżenia `openspec validate --strict` (zbyt długie wymagania).

## [2026-12-04] Dodanie odpowiedzi do propozycji OpenSpec

- Dodano sekcje pytań i odpowiedzi do 17 aktywnych propozycji na podstawie ich `notes_and_questions.md`, zapisując przyjęte decyzje bez otwartych rekomendacji.

## [2026-12-04] Synchronizacja README i reguła dla agentów AI

- Uaktualniono README do bieżących funkcji i komend oraz dodano do AGENTS.md wymóg jego weryfikacji przy każdym zadaniu.

## [2026-12-05] Analiza wydajności pasieczysk i serii hodowlanych

- Dodano widok wydajności z filtrami okresu, metrykami pasieczysk weselnych i serii hodowlanych oraz eksportem CSV.
- Zachowano kontekst i czas notatek już wczytanych dla ulików weselnych; dodano testy metryk i przepływów E2E.

## [2026-12-05] Publiczny profil pszczelarza i katalog

- Dodano publiczne profile z edycją, bezpiecznym opisem Markdown, katalogiem z mapą oraz regułami prywatnego mapowania właściciela.

## [2026-12-05] Zwijane ustawienia uli

- Dodano niezależnie rozwijane, dostępne sekcje konfiguracji ula towarowego i ulika weselnego.

## [2026-12-05] Synchronizacja specyfikacji zwijanych ustawień

- Zsynchronizowano wymagania zwijanych sekcji ula i ulika do głównej specyfikacji OpenSpec.

## [2026-12-05] Połączenie ustawień ula w jedną sekcję

- Zastąpiono osobne zwijane grupy jednym przełącznikiem „Ustawienia” w widokach ula i ulika; zaktualizowano specyfikację oraz selektory testów.

## [2026-12-05] Naprawa kompilacji w jobie deploy

- Dodano instalację Elm 0.19.1 w jobie deploy przed budowaniem aplikacji.

## [2026-12-05] Archiwizacja zwijanych ustawień ula

- Zsynchronizowano pojedynczą sekcję ustawień z główną specyfikacją i zarchiwizowano change OpenSpec.

## [2026-12-05] Publiczna strona startowa (OpenSpec)

- Dodano change `public-landing-page` z propozycją, designem i specyfikacją landingu przed logowaniem.

## [2026-12-05] Document missing Firebase IAM role for CI deploy

- Added Service Usage Consumer role to the required service account roles in README.md to resolve Firebase project lookup failure in GitHub Actions.

## [2026-12-05] Move CSV export to "Export" subview in queen rearing

- Moved the queen rearing CSV export section into a new fourth "Export" subview reachable from the subview switcher.

## [2026-12-05] Archive deploy-after-green-ci OpenSpec change

- Marked task 2.2 complete, synced spec delta to main specs, and archived the change.

## [2026-12-10] Skuteczność leczenia warrozy (OpenSpec)

- Dodano nowy OpenSpec change `skutecznosc-leczenia-warrozy` opisujący ocenę skuteczności leczenia na podstawie dwóch pomiarów warrozy (przed i po zabiegu).

## [2026-12-10] Deploy dev/prod z parametrem FIREBASE_ENV

- `make deploy` przyjmuje `FIREBASE_ENV=dev|prod` (domyślnie dev → `beelog-4ec14`); aliasy `make deploy-dev`/`deploy-prod`/`build-dev`/`build-prod` budują przez `vite --mode dev|prod` i wdrażają z explicite `--project`.
- Dodano fail-fast walidację `.env.prod` (komplet zmiennych `_PROD` i `VITE_GOOGLE_CLIENT_ID_PROD`) oraz weryfikację `dist/` po buildzie; `.env.prod` przepisano z snipetu JS na format zmiennych Vite.
- `googleClientId` przycisku Google Sign-In pochodzi teraz z env (`VITE_GOOGLE_CLIENT_ID`/`_PROD`) zamiast hardcoded ID projektu dev; `deploy-prod.yml` buduje z repo variables `_PROD`.

## [2026-12-10] Naprawa workflowów firebase-hosting (vite: not found)

- `firebase-hosting-merge.yml` i `firebase-hosting-pull-request.yml` (auto-generowane przez Firebase CLI) wykonywały `npm run build` bez setup Node/Elm i `npm ci`, więc na runnerze padały po 1 s błędem `vite: not found`.
- Oba workflowy mają teraz te same kroki wstępne co `build.yml` (Node 24, Elm 0.19.1, cache `~/.elm`, `npm ci`) oraz kanoniczny build prod z `deploy-prod.yml`: zmienne `VITE_FIREBASE_*_PROD` z repo variables i `npm run build:prod`.

## [2026-12-10] Usunięcie zduplikowanych workflowów deployujących prod

- Usunięto autogenerowane `firebase-hosting-merge.yml` i `firebase-hosting-pull-request.yml`, które po pushu na `main` wyścigały się z `deploy-prod.yml` (inny sekret konta serwisowego, sam hosting bez testów). Jedynym deployem prod jest teraz `deploy-prod.yml` (pełny deploy: hosting, reguły Firestore i indeksy, po `make test_all`); preview deploye na PR-y zostały usunięte wraz z nimi.

## [2026-12-10] Fix openspec placeholder Purpose

- Replaced TBD placeholder Purpose in spec/monitorowanie-warrozy with a real description.

## [2026-12-10] Deploy prod czeka na testy Elm i E2E przed wdrożeniem

- `deploy-prod.yml` rozbite na joby `elm-tests` i `e2e` (reusable workflows) oraz `deploy` z `needs: [elm-tests, e2e]` — wdrożenie na `bee-log-prod` następuje dopiero po przejściu obu jobów testowych.
- Zaktualizowano opis wdrażania w `README.md`.

## [2026-12-11] Commercial hive note tagging (core model)

- Added `tags : List String` to `Note`, updated decoder with default empty list.
- Added form/filter model fields and `Notes.Tags` module; extended save/update ports with tags.

## [2026-12-11] Cross-view data sync openspec and e2e test

- Dodano zmianę OpenSpec `cross-view-data-sync` (propagacja mutacji między widokami bez odświeżania strony).
- Dodano test E2E `e2e/cross-view-data-sync.spec.js` weryfikujący brak przeładowania strony.

## [2026-12-12] Archiwizacja OpenSpec: add-comprehensive-tests

- Zsynchronizowano delta spec `testing-and-ci` (dodano wymaganie kompleksowego pokrycia testami) do `openspec/specs/testing-and-ci/spec.md` i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-12-add-comprehensive-tests`; zaktualizowano kolejkę specyfikacji.

## [2026-12-12] Archiwizacja OpenSpec: cross-view-data-sync

- Zsynchronizowano delta spec do nowej głównej specyfikacji `openspec/specs/cross-view-data-sync/spec.md` (8 wymagań, 24 scenariusze) i zarchiwizowano zmianę w `openspec/changes/archive/2026-12-12-cross-view-data-sync`.
- Zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (zmiana oznaczona jako zarchiwizowana) i link w `README.md` do głównej specyfikacji.

## [2026-12-13] Default view changed to TodoView

- Po zalogowaniu aplikacja otwiera domyślnie widok "Zadania do zrobienia" (`TodoView`) zamiast listy pasieczysk.

## [2026-12-13] Naprawa testów E2E po zmianie widoku domyślnego na To-Do

- Zaktualizowano specyfikacje E2E (`apiary-lists`, `commercial-apiaries`, `commercial-hive-breeding-evaluation`, `commercial-hive-work-frame`, `component-standards`, `cross-view-data-sync`, `firebase-usage-analytics`, `hive-note-todo-tag`, `login-and-settings`, `mating-apiaries`, `note-tagging`, `performance`, `privacy-and-consent`, `responsive-layout`, `varroa-monitoring`), które po zalogowaniu oczekiwały listy pasieczysk: przechodzą teraz z widoku To-Do do połączonej listy pasieczysk przyciskiem wstecz (helper `openApiariesList` lub równoważny krok w helperze inicjalizacji/boot).
- Pełny zestaw `make e2e_test` przechodzi (120 testów); README przejrzane — zmiana wyłącznie w testach, bez wpływu na opisane tam funkcje, cele ani konfigurację.

## [2026-12-14] Varroa chart hidden table header

- Made the hidden data table header row ("Ul", "Data", "Liczba roztoczy") invisible in the varroa chart.

## [2026-12-14] Varroa chart whole season button

- Added "Cały sezon" button in varroa chart date filter setting range to Mar 1–Nov 30 of current year.

## [2026-12-14] Nowy OpenSpec: progi bezpieczeństwa i alarmowe warrozy

- Dodano zmianę OpenSpec `progi-warrozy` (proposal, design, tasks, notes z sesją Grill me i dwie delta-specyfikacje) opisującą edytor progów w sekcji „Monitorowanie warrozy” w Ustawieniach: dwie zwijane tabele (naturalny osyp, test pudrowy) z kolumnami miesiąca, poziomu bezpiecznego i alarmowego dla marca–listopada.
- Wykres warrozy ma rysować progi metody bieżącej pasieki jako linie łamane interpolowane między miesiącami (styczeń–luty = wartość marcowa, grudzień = listopadowa) oraz trzy zacieniowane strefy (jasnozielona, żółta, czerwona) i legendę wyjaśniającą progi oraz strefy; wartości zapisywane globalnie w `users/{uid}.varroaThresholds` z domyślnymi wartościami orientacyjnymi.
- Zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja 9a, zależności i ścieżka krytyczna); README przejrzane — funkcja jest dopiero propozycją, więc opis pozostał bez zmian.

## [2026-12-14] Wykres warrozy — ukryta tabela danych

- Cała tabela „Dane wykresu warrozy” (podpis, nagłówki „Ul”, „Data”, „Liczba roztoczy” i wiersze pomiarów) jest teraz wizualnie ukryta przez opakowanie `varroa-data-table-wrapper`; pozostaje w DOM jako tekstowy opis wykresu dla czytników ekranu.
- Dodano asercję E2E sprawdzającą, że tabela danych wykresu warrozy istnieje, ale jest ukryta wizualnie.

## [2026-12-14] Nowy OpenSpec: równoległe uruchamianie testów E2E (`parallel-e2e-tests`)

- Dodano zmianę OpenSpec `parallel-e2e-tests` (`proposal.md`, `design.md`, `specs/parallel-e2e-tests/spec.md`, `tasks.md`, `notes_and_questions.md`) oraz domknięto przegląd Grill me (zdjęto `#TO_REVIEW`).
- Zatwierdzono kierunek: `fullyParallel: true`, `2` workery w CI / `4` (lub `50%`) lokalnie z nadpisaniem przez `PLAYWRIGHT_WORKERS` lub `--workers`, `npm run preview` w CI vs `npm run dev` lokalnie, bez shardingu w tej zmianie.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` oraz zweryfikowano `make test_openspec` (`72 passed, 0 failed`).

## [2026-12-15] Nowy OpenSpec: zwalczanie warrozy w ulu towarowym

- Dodano nową zmianę OpenSpec `zwalczanie-warrozy-ule-towarowe` (`proposal.md`, `design.md`, `specs/zwalczanie-warrozy-ule-towarowe/spec.md`, `tasks.md`, `notes_and_questions.md`) dla zakładki „Zwalczanie Warrozy”, formularza „Zabieg” (Odymianie Apiwarolem, Sublimacja kwasu szczawiowego, Odparowywanie kwasu mrówkowego, Zastosowanie pasków) zapisującego notatkę z tagiem `leczenie`, oznaczania wyjęcia pasków oraz alertu `(!)` To-Do po terminie.
- Zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja 11 / krok 7c odblokowujący `skutecznosc-leczenia-warrozy` v2); `README.md` przejrzane — bez zmian, dopóki funkcja pozostaje propozycją OpenSpec.

## [2026-12-15] Parallel E2E tests

- Enabled `fullyParallel: true` with 4 workers locally / 2 in CI, overridable via `PLAYWRIGHT_WORKERS`.
- CI webServer now uses `npm run preview` on built `dist/`; local keeps `npm run dev`.

## [2026-12-16] Nowy OpenSpec: zakładki w Zasobach hodowli matek

- Dodano zmianę OpenSpec `zasoby-hodowli-matek-zakladki` (`proposal.md`, `design.md`, `specs/queen-rearing-resources/spec.md`, `tasks.md`, `notes_and_questions.md`) z przeglądem Grill me: cztery zakładki („Matki reproduktorki” domyślna, „Startery”, „Finishery”, „Ramki hodowlane”) zamiast zwijanych sekcji w widoku Zasobów hodowli matek, wzorem paska podwidoków Hodowli matek.
- Zaktualizowano kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (nowa pozycja 13 / krok 11b); `README.md` przejrzane — bez zmian, dopóki funkcja pozostaje propozycją OpenSpec.

## [2026-12-18] Nowy OpenSpec: ujednolicenie wyglądu elementów UI (`ui-visual-consistency`)

- Dodano zmianę OpenSpec `ui-visual-consistency` (`proposal.md`, `design.md`, `specs/ui-visual-consistency/spec.md`, `tasks.md`, `notes_and_questions.md`) obejmującą wszystkie widoki (w tym publiczne) i wszystkie powtarzalne elementy UI przez rozszerzenie `Ui.Components` i klas `.ui-*`.
- Przeprowadzono przegląd Grill me (decyzje 1A–4A: wszystkie widoki, rozszerzenie istniejącego modułu, wszystkie elementy, zachowanie palety i `data-testid`); zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `README.md` przejrzane — bez zmian (zmiana wyłącznie wewnętrzna/prezentacyjna).

## [2026-12-18] Zarchiwizowanie i zsynchronizowanie zmiany Kolory opalitków z emotkami

- Zweryfikowano implementację zmiany `kolory-opalitkow-emotikony` w kodzie (i18n `Common.elm`/`HiveDetail.elm`, selektory w `HiveDetail.elm`/`UlikDetail.elm`/`Modals.elm`, `markingColorLabel` i formularz w `QueenRearingResources.elm`, `opalitText` w `Hive/Snapshot.elm`, testy `LanguageTest.elm` i asercje E2E); `make elm_test` 585/585, `make test_openspec` 81/81 (w tym `change/kolory-opalitkow-emotikony`).
- Zsynchronizowano delta spec do nowego głównego specu `openspec/specs/kolory-opalitkow-emotikony/spec.md`; `openspec validate --specs` 72/72.
- Zarchiwizowano zmianę do `openspec/changes/archive/2026-12-18-kolory-opalitkow-emotikony/`; zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, zmiana lokalna).

## [2026-12-20] Wycofanie udostępniania pasieczysk

- Usunięto współdzielenie pasieczysk z UI, klienta, reguł Firestore, testów i dokumentacji; dostęp do pasieczysk jest wyłącznie właścicielski. `make elm_test` (626/626) i `make e2e_test` (254/254) przechodzą.

## [2026-12-20] Aktualizacja analizy podziału Modelu

- Zaktualizowano OpenSpec `refactor-model-by-views` do bieżących 251 pól i 15 plastrów, dodając osobny stan pasieki towarowej i trutowiska; mapa pól zweryfikowana bez braków i duplikatów.

## [2026-12-20] Refaktoryzacja Modelu według widoków

- Przeniesiono 251 pól do 15 typowanych slice’ów Modelu i zaktualizowano inicjalizację, widoki, handlery oraz testy. `make all_test`: Elm 626/626, E2E 254/254, OpenSpec 80/80 i JS 4/4.

## [2026-12-20] Synchronizacja i archiwizacja refactor-model-by-views

- Zsynchronizowano deltę `refactor-model-by-views` do nowego głównego specu `openspec/specs/model-by-view-slices/spec.md` (9 wymagań ADDED, `openspec validate --specs` 78/78).
- Zarchiwizowano change do `openspec/changes/archive/2026-12-20-refactor-model-by-views/`; zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md` (plik gitignorowany, nie commitowany).

## [2026-12-20] Dopasowanie OpenSpec UI do codebase

- Zaktualizowano artefakty `ui-visual-consistency`, by odzwierciedlały wdrożone API komponentów, aliasy CSS i testy.
- Zweryfikowano testy Elm i E2E przez Make.

## [2026-12-21] Uodpornienie testu strony startowej na zmiany treści

- Test landingu sprawdza nagłówki sekcji zamiast konkretnego przykładu funkcji, który może zmieniać się wraz z opisem.

## [2026-12-28] Weryfikacja testów E2E

- Uruchomiono `make e2e_test` — wszystkie 255 testów Playwright przechodzi. Bez zmian w kodzie; README i kolejka OpenSpec nie wymagały aktualizacji.

## [2026-12-29] Synchronizacja i archiwizacja zmian Lighthouse

- Zsynchronizowano delty `lighthouse-audit-fixes` i `lighthouse-v2-audit-fixes` do głównych speców `openspec/specs/lighthouse-audit-fixes/spec.md` i `openspec/specs/lighthouse-v2-audit-fixes/spec.md`.
- Zarchiwizowano obie zmiany w `openspec/changes/archive/2026-12-29-*`; zaktualizowano lokalną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`. `README.md` przejrzane — bez zmian.

## [2026-12-29] Synchronizacja i archiwizacja `lighthouse-v3-mobile-performance`

- Zsynchronizowano deltę `lighthouse-v3-mobile-performance` do głównego specu `openspec/specs/lighthouse-v3-mobile-performance/spec.md` (9 wymagań; `openspec validate --specs` 82/82 PASS, `--strict` PASS dla nowego specu).
- Zarchiwizowano zmianę do `openspec/changes/archive/2026-12-29-lighthouse-v3-mobile-performance/` (z 1 nieukończonym zadaniem `6.3`: brak audytu Lighthouse 13.5.0 mobile dla zalogowanego `/panel/ustawienia`).
- Zaktualizowano lokalną, gitignorowaną kolejkę `SPEC_DEPENDENCIES_AND_IMPLEMENTATION_ORDER.md`; `README.md` przejrzane — bez zmian.

## [2026-12-29] Tryb offline i instalowalne PWA (`offline-pwa-mode`)

- Dodano `public/manifest.webmanifest`, ikony PWA (`public/icons/`), linkowanie w `frontend/index.html`, nagłówki `Cache-Control: no-cache` dla `/sw.js` i `/manifest.webmanifest` w `firebase.json`, generator Service Workera (`scripts/generate-sw.mjs`) oraz odroczoną rejestrację w `frontend/src/js/pwa.mjs`.
- Przełączono `src/firebaseFirestore.js` na `persistentLocalCache` (`persistentMultipleTabManager`) z fallbackiem do `memoryLocalCache()`, dodano `clearOfflinePersistence()` przy wylogowaniu/usunięciu konta oraz wskaźniki `isOffline`, `hasPendingWrites` i `swUpdateAvailable` w UI (PL/EN, `dark:`) i opis pamięci offline w `Views/PrivacyPolicy.elm`.
- Dodano testy JS (`frontend/tests/js/offlinePwa.test.mjs`), Elm (`frontend/tests/OfflinePwaTest.elm`) i E2E (`e2e/cross-cutting/offline-pwa.spec.js`); `make build-dev` i `make all_test`: Elm 644/644, E2E 262/262, OpenSpec 88/88, JS 18/18.

## [2026-12-29] quick-notes-accumulate draft tags

- Added `draftNoteTags` to hive detail model and pass accumulated tags on note save.

## [2026-12-29] Akumulacja szybkich notatek

- Szybkie akcje ula i pogoda dopisują tekst oraz tagi do szkicu; zapis tworzy jedną notatkę.
- Dodano tag „Pogoda” PL/EN i zaktualizowano README oraz kolejkę OpenSpec.

## [2026-12-29] Naprawa startu aplikacji w E2E

- Przywrócono stronę Vite jako wejście aplikacji z wymaganymi flagami Elm; zaktualizowano E2E szybkich akcji do zapisu szkicu.

## [2026-12-29] Aktualizacja testów tagów notatek

- Dopasowano testy pickera do ośmiu tagów predefiniowanych, w tym tagu „Pogoda”, i sprawdzania jego koloru.

## [2026-12-29] Uzupełnienie karmienia i zimowli

- Zapisano decyzję o opcjonalnym module, poprawiono sumę sezonową na karcie ula i przypisanie sezonu zimowli oraz dodano sprawdzenia regresyjne.

## [2026-12-29] Grupowe akcje pasieki towarowej

- Dodano grupowe karmienie, pyłek, leczenie i akcje ula z niezależnym zapisem per ul, podsumowaniem wyników oraz ponawianiem błędów.
- Dodano walidację, lokalizację PL/EN i testy; poprawiono zapis ustawienia karmienia i zimowli.

## [2026-12-29] Archiwizacja grupowych akcji pasieki

- Zsynchronizowano wymagania do głównej specyfikacji i zarchiwizowano ukończoną zmianę OpenSpec.
- Zaktualizowano README i odwołanie E2E do specyfikacji głównej.

## [2026-12-29] Sync and archive quick-notes-accumulate and feeding-and-wintering OpenSpec changes

- Synced delta specs to main specs and archived both changes
