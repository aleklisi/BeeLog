# Design: Analiza i wdrożenie równoległych testów E2E

## Stan obecny (fakty zweryfikowane w repozytorium)

1. **Konfiguracja Playwrighta (`playwright.config.js`)**:
   - `testDir: './e2e'`, `timeout: 30000`, `workers: 1`.
   - Brak `fullyParallel` (domyślnie `false` — testy w obrębie jednego pliku idą sekwencyjnie, a przy `workers: 1` cała suita idzie sekwencyjnie).
   - `webServer`: `command: 'npm run dev'`, `url: ${baseURL}/frontend/index.html`, `timeout: 120 * 1000`, `reuseExistingServer: !process.env.CI`.
   - Mapowanie portów per katalog roboczy (`BeeLog`: `3000`, `BeeLog-agent-*`: `5174`–`5178`), nadpisywane przez `VITE_PORT`, `PLAYWRIGHT_PORT`, `PLAYWRIGHT_BASE_URL`.
2. **Skala suity (`e2e/`)**:
   - 36 plików `.spec.js`, łącznie 157 przypadków `test(...)`.
   - Brak użycia `test.describe.serial`, `browser.newContext` czy własnych fixture współdzielących stan między testami.
3. **Izolacja stanu**:
   - Testy korzystają z trybu `window.__E2E__ = true` i zapisują stan w `localStorage` (`__E2E_STATE__`, `beelog_language`, `beelog_darkMode`, `beelog_geocode_cache_v1`) oraz `sessionStorage` (`__PRESERVE_LANGUAGE__`).
   - Domyślna izolacja Playwrighta tworzy nowy `BrowserContext` dla każdego `test(...)`, dzięki czemu `localStorage`, `sessionStorage` i cookies są odseparowane między testami i workerami.
   - Jedyny zapis/odczyt plikowy to `fs.readFileSync(await download.path(), 'utf8')` w `e2e/views/commercial/hive-detail.spec.js`, który korzysta z izolowanej ścieżki pobierania danego kontekstu Playwrighta.
4. **Sieć i zależności zewnętrzne**:
   - Stubowanie `https://accounts.google.com/gsi/client` w `e2e/helpers/session.js` i kilku plikach widoków.
   - Mockowanie `https://api.trello.com/1/**` w `e2e/views/queen-rearing/export.spec.js`.
   - Mockowanie `**/nominatim.openstreetmap.org/**` w `e2e/views/public/directory.spec.js`.
   - Ryzyko do zweryfikowania w trakcie audytu: ewentualne żądania do zewnętrznych zasobów (np. kafelki mapy Leaflet/OpenStreetMap, czcionki lub skrypty), które przy równoległym ruchu mogą podlegać limitom zewnętrznych serwerów (rate limiting) lub spowalniać testy.
5. **CI (`.github/workflows/e2e.yml`)**:
   - `runs-on: ubuntu-latest`, przed `npm run test:e2e` wykonywany jest `npm run build`, ale `playwright.config.js` i tak uruchamia `npm run dev` (serwer deweloperski Vite + `vite-plugin-elm`).

## Analiza możliwości zrównoleglenia

### Poziomy zrównoleglenia
1. **Równoległość między plikami (`workers > 1`, `fullyParallel: false`)**:
   - 36 plików może wykonywać się jednocześnie w N workerach (np. 2–4).
   - Minimalne ryzyko kolizji, bo każdy plik ma niezależne `test.beforeEach` i nie dzieli stanu między plikami.
2. **Pełna równoległość na poziomie testów (`fullyParallel: true`)**:
   - Wszystkie 157 testów mogą być przydzielane dynamicznie do workerów, co lepiej równoważy obciążenie (długie pliki takie jak `hive-detail.spec.js` nie blokują końca kolejki).
   - Wymaga pewności, że żaden plik nie zakłada kolejności testów w obrębie jednego `describe` ani nie dzieli zmiennych modułowych mutowanych podczas testu.
3. **Sharding w CI (`--shard=x/y`)**:
   - Opcjonalny podział suity na wiele równoległych runnerów GitHub Actions (`strategy.matrix`).
   - Daje największe przyspieszenie w CI kosztem narzutu uruchomienia runnerów (`npm ci`, `npm run build`, `playwright install`).

### Czynniki techniczne i ryzyka
- **Współdzielony serwer Vite (`npm run dev` vs `vite preview`)**:
  - Przy `workers > 1` wiele instancji Chromium jednocześnie pobiera moduły z jednego serwera Vite. W trybie `dev` Vite kompiluje/serwuje moduły na żądanie; w trybie `preview` serwuje gotową paczkę z `dist/`.
- **Kontencja CPU/RAM na `ubuntu-latest` oraz lokalnie**:
  - Zbyt duża liczba równoległych przeglądarek Chromium na maszynie z 2 vCPU może wydłużyć czasy ładowania i wywołać timeouty (obecny limit: 30s na test).
- **Wielo-worktree'owe uruchamianie przez agentów**:
  - Równoległe uruchamianie testów *wewnątrz* jednego worktree nie może kolidować z testami innego agenta w innym worktree (mechanizm portów per worktree musi pozostać nienaruszony).

## Podejście wdrożeniowe (wstępne, do doprecyzowania w Grill me)
1. Audyt wszystkich 36 plików `.spec.js` pod kątem zmiennych współdzielonych, kolejności testów i niezmokowanych żądań zewnętrznych.
2. Pomiar bazowy czasu wykonania przy `workers: 1` (lokalnie i w CI).
3. Konfiguracja równoległych workerów i ewentualnie `fullyParallel` / `vite preview` zgodnie z decyzjami z Grill me.
4. Test stabilności (`--repeat-each` lub wielokrotne uruchomienie pełnej suity) potwierdzający brak regresji i flakiness.
