# parallel-e2e-tests Specification

## Purpose
Analiza oraz bezpieczne włączenie równoległego uruchamiania testów E2E Playwright w celu skrócenia czasu wykonania `make e2e_test` i pipeline'u CI przy zachowaniu pełnej deterministyczności, izolacji między testami oraz kompatybilności z pracą w wielu worktree.

## Requirements

### Requirement: Równoległe wykonywanie testów E2E Playwright
Konfiguracja Playwrighta SHALL włączać pełną równoległość (`fullyParallel: true`) oraz wykonywanie przez więcej niż jednego workera (`workers > 1`), tak aby pojedyncze scenariusze ze wszystkich plików były przydzielane dynamicznie do wolnych workerów bez zależności od kolejności plików ani testów w obrębie pliku.

#### Scenario: Uruchomienie pełnej suity E2E z wieloma workerami
- **WHEN** deweloper lub pipeline CI uruchamia `make e2e_test` (lub `npm run test:e2e`)
- **THEN** Playwright wykonuje pojedyncze scenariusze równolegle (`fullyParallel: true`) z użyciem skonfigurowanej liczby workerów większej niż 1 (domyślnie `2` w CI oraz `4` lub `'50%'` lokalnie)
- **AND** wszystkie testy kończą się powodzeniem bez konieczności ręcznego wymuszania `workers: 1`

#### Scenario: Możliwość nadpisania liczby workerów z linii poleceń lub zmiennej środowiskowej
- **WHEN** użytkownik lub skrypt przekazuje nadpisanie liczby workerów (np. przez `PLAYWRIGHT_ARGS="--workers=1"` lub zmienną środowiskową `PLAYWRIGHT_WORKERS`)
- **THEN** Playwright respektuje wskazane ograniczenie równoległości
- **AND** wynik testów jest identyczny jak przy domyślnej konfiguracji równoległej

### Requirement: Pełna izolacja stanu i zasobów między równoległymi workerami
Każdy scenariusz testowy uruchamiany równolegle SHALL być odizolowany pod względem stanu aplikacji (`localStorage`, `sessionStorage`, `window.__E2E_STATE__`), plików tymczasowych oraz zewnętrznych zależności sieciowych, tak aby współbieżne uruchomienie nie powodowało wyścigów ani efektów ubocznych między testami.

#### Scenario: Niezależne konteksty przeglądarki dla równoległych testów
- **WHEN** dwa testy modyfikują `__E2E_STATE__`, język lub motyw ciemny w tym samym czasie na różnych workerach
- **THEN** każdy test działa w osobnym `BrowserContext` z własnym `localStorage` i `sessionStorage`
- **AND** stan ustawiony w jednym teście nie jest widoczny w drugim teście

#### Scenario: Brak kolizji portów między równoległymi workerami i worktree
- **WHEN** testy E2E są uruchamiane równolegle w jednym z katalogów roboczych (głównym lub worktree agenta)
- **THEN** wszystkie workery danego uruchomienia łączą się z serwerem aplikacji przypisanym do tego katalogu roboczego
- **AND** nie dochodzi do konfliktu portów z innym katalogiem roboczym ani z innymi workerami

### Requirement: Stabilność serwera aplikacji i brak flakiness przy równoległym ruchu
Serwer WWW obsługujący testy E2E oraz konfiguracja timeoutów SHALL obsługiwać współbieżne żądania ze wszystkich aktywnych workerów bez niestabilności i bez przekroczeń czasu oczekiwania wynikających wyłącznie z równoległości. W środowisku CI serwer SHALL serwować zbudowaną paczkę (`npm run preview`), a lokalnie używać serwera deweloperskiego (`npm run dev`).

#### Scenario: Wielokrotne uruchomienie równoległe bez błędów niestabilności
- **WHEN** pełna suita testów E2E jest uruchamiana równolegle w powtarzanym przebiegu weryfikacyjnym
- **THEN** żaden test nie kończy się błędem wynikającym z wyścigu przy ładowaniu aplikacji, kompilacji lub kontencji zasobów
- **AND** czas wykonania pełnej suity jest krótszy niż przy wykonaniu sekwencyjnym (`workers: 1`)

### Requirement: Dokumentacja i raport porównawczy równoległości
Zmiana SHALL udokumentować wyniki analizy równoległości (w tym zidentyfikowane potencjalne źródła kolizji, zastosowane mitygacje oraz zmierzone czasy wykonania dla `workers: 1` vs tryb równoległy lokalnie i w CI).

#### Scenario: Wyniki benchmarku i reguły równoległości są zapisane w repozytorium
- **WHEN** zmiana jest gotowa do wdrożenia i weryfikacji
- **THEN** dokumentacja testów E2E zawiera opis konfiguracji równoległej oraz zasad pisania testów bezpiecznych dla wielu workerów
- **AND** w artefaktach zmiany zapisano zmierzone czasy wykonania przed i po włączeniu równoległości
