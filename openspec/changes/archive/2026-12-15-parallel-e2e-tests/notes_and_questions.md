# Notatki i pytania — równoległe uruchamianie testów E2E (`parallel-e2e-tests`)

## Fakty zweryfikowane w repozytorium (AI-resolvable)

- **Konfiguracja Playwright (`playwright.config.js`):** obecnie `workers: 1`, `timeout: 30000`, `fullyParallel` nieustawione (domyślnie `false`). `webServer` uruchamia `npm run dev` na porcie zależnym od nazwy katalogu roboczego (`BeeLog`: `3000`, `BeeLog-agent-*`: `5174`–`5178`) z `reuseExistingServer: !process.env.CI`.
- **Skala suity (`e2e/`):** 36 plików `.spec.js`, łącznie 157 przypadków `test(...)`.
- **Izolacja kontekstu:** brak użycia `test.describe.serial`, `browser.newContext` ani `test.use(...)` w `e2e/`. Stan aplikacji w trybie `__E2E__` jest trzymany w `localStorage` (`__E2E_STATE__`, `beelog_language`, `beelog_darkMode`, `beelog_geocode_cache_v1`) i `sessionStorage` (`__PRESERVE_LANGUAGE__`), które Playwright izoluje per `BrowserContext` dla każdego testu.
- **Zapis plików:** jedyne użycie `fs` w `e2e/` to `fs.readFileSync(await download.path(), 'utf8')` w `e2e/views/commercial/hive-detail.spec.js` (tymczasowa ścieżka pobierania per test).
- **Mocki sieciowe:** stub GSI (`https://accounts.google.com/gsi/client`) w `e2e/helpers/session.js` i kilku plikach widoków; mock Trello API (`https://api.trello.com/1/**`) w `e2e/views/queen-rearing/export.spec.js`; mock Nominatim (`**/nominatim.openstreetmap.org/**`) w `e2e/views/public/directory.spec.js`.
- **CI (`.github/workflows/e2e.yml`):** uruchamia `npm run build`, instaluje przeglądarki Playwrighta i uruchamia `npm run test:e2e` na `ubuntu-latest`.

## Niejednoznaczności, założenia i ryzyka

- **Niejednoznaczność 1 (Granulacja równoległości):** czy chcemy wyłącznie zrównoleglenia między plikami (`workers > 1`, `fullyParallel: false`), czy także między testami wewnątrz jednego pliku (`fullyParallel: true`)?
- **Niejednoznaczność 2 (Liczba workerów lokalnie vs CI):** nie jest jeszcze ustalone, ile workerów jest bezpieczne na `ubuntu-latest` (zwykle 2–4 vCPU) i lokalnie bez powodowania timeoutów.
- **Niejednoznaczność 3 (Tryb serwera WWW):** `npm run dev` (Vite dev server) vs `npm run preview` (serwowanie zbudowanego `dist/`). W CI `npm run build` już i tak jest wykonywane przed `npm run test:e2e`.
- **Niejednoznaczność 4 (Sharding w CI):** czy wystarczy kilka workerów na jednym runnerze CI, czy rozważamy macierz shardów w GitHub Actions?
- **Ryzyko 1:** Kontencja CPU/RAM w CI lub lokalnie przy zbyt dużej liczbie instancji Chromium może powodować losowe timeouty (30s).
- **Ryzyko 2:** Ewentualne niezmokowane zewnętrzne żądania (np. kafelki mapy OSM w `directory.spec.js`) mogą powodować opóźnienia lub rate-limiting przy jednoczesnym ruchu z kilku workerów.

## Obszary z checklisty Grill me

- **Zachowanie produktu i przepływ użytkownika:** nie dotyczy bezpośrednio (zmiana dotyczy wyłącznie infrastruktury testów E2E i CI, bez zmiany zachowania aplikacji dla użytkownika końcowego).
- **Model danych oraz Cloud Firestore:** nie dotyczy (testy E2E działają w trybie `window.__E2E__` bez połączenia z Firestore).
- **Uprawnienia i bezpieczeństwo:** nie dotyczy (reguły Firestore testuje osobny cel `make rules_test`, poza zakresem równoległego Playwrighta).
- **Przypadki brzegowe i stany błędów:** dotyczy w zakresie wyścigów, timeoutów, błędów ładowania modułów pod obciążeniem oraz zachowania przy przerwaniu testów.
- **Offline, PWA, urządzenia mobilne i tryb ciemny (`dark:`):** nie dotyczy nowej funkcjonalności UI; istniejące testy responsywności i `dark:` muszą przechodzić tak samo w trybie równoległym.
- **Wydajność oraz koszt odczytów i zapisów:** dotyczy w zakresie czasu wykonania suity E2E, zużycia CPU/RAM oraz liczby workerów lokalnie i w CI.
- **Testy i kryteria akceptacji:** kluczowy obszar — benchmark przed/po, wielokrotne uruchomienie równoległe (brak flakiness) oraz zielone `make all_test`.

## Decyzje (potwierdzone)

1. **Pełna równoległość (`fullyParallel: true`):** testy są rozdzielane między workery na poziomie pojedynczych przypadków `test(...)` (`fullyParallel: true`), nie tylko per plik; poprzedza to audyt 36 plików `.spec.js` pod kątem braku zależności kolejności.
2. **Liczba workerów lokalnie vs CI:** w CI limit `2` workery, lokalnie `4` (lub `'50%'` rdzeni CPU), z możliwością nadpisania przez `PLAYWRIGHT_WORKERS` oraz flagę `--workers`.
3. **Serwer WWW (`dev` vs `preview`):** w CI `npm run preview` na zbudowanym `dist/`, lokalnie `npm run dev` z `reuseExistingServer: true`.
4. **Sharding w CI (`--shard`):** poza zakresem tej zmiany; pojedynczy runner `ubuntu-latest` z `2` workerami i `npm run preview`.

## Otwarte pytania (blokujące zdjęcie `#TO_REVIEW`)

*(Brak — wszystkie pytania blokujące zostały rozstrzygnięte w sesji Grill me.)*
