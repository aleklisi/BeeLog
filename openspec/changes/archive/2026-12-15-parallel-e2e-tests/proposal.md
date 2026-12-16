# Proposal

## Why
Suita testów E2E Playwright liczy obecnie 36 plików i 157 scenariuszy, a `playwright.config.js` wymusza `workers: 1` oraz domyślnie uruchamia wszystkie testy w jednym procesie sekwencyjnie. W miarę rozbudowy testów (`comprehensive-test-scenarios` oraz kolejne funkcje) czas wykonania `make e2e_test` oraz joba CI `e2e` rośnie liniowo, co spowalnia lokalną weryfikację i pętlę PR.

Analiza kodu testów i konfiguracji pokazuje, że testy w trybie `__E2E__` przechowują stan w `localStorage` (`__E2E_STATE__`) i `sessionStorage` per `BrowserContext`, nie zapisują współdzielonych plików poza tymczasowymi plikami pobrań Playwrighta i w większości stubują zewnętrzne zapytania sieciowe (`page.route`). Potrzebna jest formalna specyfikacja analizująca i definiująca bezpieczne uruchomienie równoległe (zarówno lokalnie, jak i w CI) wraz z mierzalnym benchmarkiem, regułami izolacji oraz kryteriami stabilności.

## What Changes
- Analiza techniczna i udokumentowanie gotowości obecnych 36 plików E2E do równoległego wykonania (izolacja kontekstów, `webServer`, zewnętrzne żądania sieciowe, limity zasobów CPU/RAM).
- Definicja docelowego trybu równoległego uruchamiania testów Playwright (`workers > 1` / `fullyParallel` / opcjonalny sharding w CI) w `playwright.config.js`, `Makefile` i `.github/workflows/e2e.yml`.
- Zdefiniowanie reguły izolacji testów E2E na potrzeby równoległości (brak współdzielonych plików na dysku, brak zależności od kolejności, niezależne konteksty przeglądarki, deterministyczne mocki sieciowe).
- Wymaganie powtarzalnego testu stabilności (np. wielokrotne uruchomienie równoległe bez flaky failures) oraz porównania czasu wykonania przed i po włączeniu równoległości.
- Zachowanie kompatybilności z uruchamianiem w worktree agentów (mapowanie portów w `playwright.config.js` i `vite.config.mjs`) oraz z `make e2e_test` / `make all_test`.

## Decisions
1. **Pełna równoległość (`fullyParallel: true`).** Konfiguracja Playwrighta włącza `fullyParallel: true` oraz `workers > 1`, dzięki czemu pojedyncze testy ze wszystkich 36 plików są dynamicznie rozdzielane między workery. Wymaga to jednorazowego audytu wszystkich plików `.spec.js` pod kątem braku współdzielonego stanu modułowego i zależności od kolejności.
2. **Osobny limit workerów dla CI i środowiska lokalnego.** W CI domyślna liczba workerów wynosi `2`, a lokalnie `4` (lub `'50%'` rdzeni CPU, z możliwością nadpisania przez `PLAYWRIGHT_WORKERS` lub flagę `--workers`). Zapobiega to kontencji CPU/RAM na runnerze CI przy zachowaniu wysokiego przyspieszenia lokalnie.
3. **Tryb serwera WWW zależny od środowiska.** Lokalnie Playwright nadal uruchamia `npm run dev` (z `reuseExistingServer: true` i kontrolą `/frontend/index.html`), natomiast w CI używa `npm run preview` na zbudowanym wcześniej `dist/` (z kontrolą `/`), co eliminuje kompilację na żądanie pod równoległym ruchem workerów.
4. **Bez shardingu w CI w tej zmianie.** Suita w CI nadal wykonuje się na jednym runnerze `ubuntu-latest` (z `2` workerami i `npm run preview`), bez dzielenia na macierz `--shard=x/y`; ewentualny sharding pozostaje poza zakresem do czasu wyraźnego wzrostu czasu testów.

## Capabilities

### New Capabilities
- `parallel-e2e-tests`: Równoległe uruchamianie testów E2E Playwright, izolacja workerów, konfiguracja serwera WWW dla równoległych żądań oraz stabilność lokalna i w CI.

### Modified Capabilities
- `testing-and-ci`: Rozszerzenie wymagań wykonania suity Playwright o tryb równoległy i bramkę stabilności bez regresji.
- `e2e-test-organization`: Dookreślenie wymogów izolacji na poziomie pojedynczego testu i workerów przy wykonywaniu równoległym.

## Impact
- `playwright.config.js` — konfiguracja `workers`, `fullyParallel`, ewentualnie `retries` lub `webServer` (`npm run dev` vs `npm run preview`).
- `.github/workflows/e2e.yml` — ewentualne parametry równoległości lub shardingu w CI.
- `Makefile` — zachowanie interfejsu `make e2e_test` oraz ewentualne zmienne sterujące liczbą workerów.
- `e2e/` — ewentualne poprawki pojedynczych testów, jeśli audyt lub uruchomienie równoległe ujawni zależności ukryte lub wyścigi (flakiness).
