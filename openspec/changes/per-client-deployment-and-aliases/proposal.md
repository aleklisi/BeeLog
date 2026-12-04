# Proposal

## Why
Domyślnym i rekomendowanym modelem dla BeeLog pozostaje pojedyncze wdrożenie współdzielone (*multi-tenant*). W uzasadnionych przypadkach — pełna izolacja danych, dedykowane środowisko klienta, osobne rozliczanie lub wymagania organizacyjne — potrzebne jest wdrożenie per klient (*single-tenant*) bez rozwidlania logiki aplikacji. Obecnie konfiguracja Firebase jest częściowo zaszyta w kodzie (fallbacki w `src/firebase.js`), a `.firebaserc` ma tylko alias `default`, co utrudnia bezpieczne wdrożenia i zwiększa ryzyko pomyłki.

## What Changes
- Zdefiniowanie modelu wdrożeń: domyślne multi-tenant oraz opcjonalne single-tenant per klient.
- Uporządkowanie konfiguracji przez zmienne środowiskowe Vite (`VITE_FIREBASE_*`) z zachowaniem obecnych fallbacków dla wdrożenia domyślnego.
- Dodanie `.env.example` oraz plików środowiskowych `.env.development`, `.env.production`, `.env.client-<name>` (te ostatnie poza repozytorium).
- Dodanie aliasów Firebase w `.firebaserc`: `default`, `dev`, `prod`, `client-<name>`.
- Dodanie parametrowanych celów `make build MODE=...` i `make deploy TARGET=...`.
- Dodanie zmiennych brandingowych `VITE_DEPLOYMENT_NAME` i `VITE_APP_NAME` bez forkowania kodu.
- Opis hostingu: domena per klient, opcjonalne kanały preview, obecne rewrite’y.
- Opis izolacji danych, allowlisty per projekt i wdrażania reguł per projekt.
- Checklista utrzymania, limity/koszty projektów i backup/eksport.
- Przykładowy alias `client-example` wyłącznie w dokumentacji, bez realnych danych klientów.
- Zachowanie spójności z architekturą BeeLog (Elm + Vite PWA, Firebase, testy `make test_openspec`, `make elm_test`, `make e2e_test`).

## Decisions
1. **Domyślnie jedno wdrożenie multi-tenant.** Wspólny projekt Firebase (`beelog-4ec14`) i jedna aplikacja obsługują wszystkich użytkowników. Single-tenant jest opcją, nie domyślnym trybem, i wymaga uzasadnienia (izolacja, rozliczanie, dedykowane środowisko).
2. **Konfiguracja przez zmienne środowiskowe.** `src/firebase.js` czyta `VITE_FIREBASE_API_KEY`, `VITE_FIREBASE_AUTH_DOMAIN`, `VITE_FIREBASE_PROJECT_ID`, `VITE_FIREBASE_STORAGE_BUCKET`, `VITE_FIREBASE_MESSAGING_SENDER_ID`, `VITE_FIREBASE_APP_ID` i opcjonalnie `VITE_FIREBASE_MEASUREMENT_ID`. Obecne fallbacki dla `beelog-4ec14` pozostają dla zgodności wdrożenia domyślnego, ale buildy dla aliasów klienckich wymagają jawnych wartości i kończą się błędem, jeśli ich brakuje.
3. **Brak sekretów w repozytorium.** Konfiguracja web Firebase jest publiczna z natury, ale pliki `.env`, `.env.*` i dane klientów pozostają w `.gitignore`. Wyjątkiem jest `.env.example`, który jest commitowany (wymaga reguły `!.env.example`, ponieważ obecny wzorzec `.env.*` obejmuje także ten plik). Repozytorium zawiera wyłącznie `.env.example` z pustymi/placeholderowymi wartościami i komentarzem, że wypełnione pliki są lokalne.
4. **Aliasy Firebase.** `.firebaserc` wymaga `default`; aliasy `dev`, `prod` i `client-<name>` są dodawane dopiero po utworzeniu odpowiadających im projektów Firebase. Wdrożenie odbywa się przez `firebase use <alias>` (lub równoważny parametr w Make), a nie przez ręczną edycję kodu. `client-example` pozostaje fikcyjnym przykładem w dokumentacji i nie wymaga wpisu w `.firebaserc`.
5. **Pliki środowiskowe.** Vite używa `.env.development` i `.env.production`; wdrożenia klienckie używają `.env.client-<name>`. Pliki klienckie z rzeczywistymi wartościami nie są commitowane. Dla fikcyjnego przykładu `client-example` repozytorium MAY zawierać `.env.client-example.example` z placeholderami, kopiowany w testach/CI do `.env.client-example`. Wspólne zmienne brandingowe: `VITE_DEPLOYMENT_NAME` (np. `beelog`, `client-example`) i `VITE_APP_NAME` (nazwa wyświetlana w UI). Brak forków kodu — różnice wyłącznie przez konfigurację.
6. **Cele Make.** `make build MODE=development|production|client-<name>` wybiera plik env i buduje aplikację. `make deploy TARGET=<alias>` domyślnie uruchamia testy, buduje z właściwym env i wdraża na wskazany alias Firebase; `SKIP_TESTS=1` jest dostępnym wyłącznie jako jawne awaryjne obejście. Domyślne wywołanie bez parametrów zachowuje dotychczasowe zachowanie (`default`/`production`).
7. **Hosting i domeny.** Każde wdrożenie klienckie może mieć własną domenę niestandardową podłączoną w Firebase Hosting. Obecny rewrite `** -> /index.html` obsługuje routing path-based. Kanały preview (`firebase hosting:channel:deploy`) są opcjonalne i służą do testów przed wdrożeniem produkcyjnym.
8. **Izolacja danych.** Osobny projekt Firebase oznacza osobną bazę Firestore, Auth, reguły i allowlistę. Nie ma zapytań ani współdzielenia danych między projektami. Reguły `firestore.rules` i indeksy są wdrażane per projekt.
9. **Utrzymanie.** Każde wdrożenie klienckie wymaga tej samej procedury: `git pull`, testy, build z właściwym env, deploy, smoke test (logowanie, lista pasieczysk, widok publiczny, zapis). Należy monitorować limity i koszty projektu oraz regularnie wykonywać eksport/backup Firestore.
10. **Zakres dokumentacji.** Dokumentacja wdrożeniowa opisuje model multi-tenant vs single-tenant, konfigurację env, aliasy, cele Make, domeny, checklistę i backup. Przykład `client-example` nie zawiera realnych identyfikatorów projektów ani danych klientów.
11. **Poza zakresem:** automatyczne provisionowanie projektów, automatyczne rozliczanie, panel administracyjny do zarządzania klientami, migracja danych między projektami, fork kodu per klient.
12. **Testy:** `make test_openspec` dla specyfikacji, build dla każdego trybu (`development`, `production`, `client-example` z fikcyjną konfiguracją testową) oraz przegląd dokumentacji pod kątem kompletności i braku danych klientów.

## Capabilities

### New Capabilities

- `per-client-deployment`: Configurable, isolated BeeLog deployments for multiple clients.

### Modified Capabilities

None.

## Impact
- Affected specs: `per-client-deployment`
- Affected code: `src/firebase.js` (walidacja konfiguracji), `vite.config.*`/`frontend/vite.config.*` (tryby i env), `.firebaserc`, `firebase.json` (hosting, ewentualne nagłówki), `Makefile` (`build MODE`, `deploy TARGET`), `.env.example`, `.gitignore`, dokumentacja wdrożeniowa, testy `make test_openspec`, `make elm_test`, `make e2e_test`.
- Poza zakresem: kod aplikacji domenowej, schemat Firestore, Cloud Functions, automatyczna infrastruktura.

## Pytania i odpowiedzi

1. **Czy aliasy `dev` i `prod` mają wskazywać na istniejące projekty?** Dodajemy je dopiero po utworzeniu odpowiednich projektów; do tego czasu dokumentacja opisuje je jako przyszłe aliasy.
2. **Czy `make deploy` uruchamia testy?** Tak, domyślnie zachowujemy pełny zestaw testów. `SKIP_TESTS=1` jest dostępnym wyłącznie jako jawne obejście awaryjne.
3. **Jaki zakres obejmuje `VITE_APP_NAME`?** Nagłówek, tytuł strony i PWA; nazwy funkcji oraz wspólna dokumentacja zachowują markę BeeLog.
4. **Czy klienci mają osobną dokumentację?** Nie; dokumentacja pozostaje wspólna w repozytorium.
5. **Czy każdy klient potrzebuje stałego stagingu?** Nie. Domyślnie używamy kanałów preview; stały staging jest wymaganiem konkretnego klienta.
6. **Jak długo i gdzie przechowujemy backupy?** Propozycja nie narzuca wspólnej retencji ani bucketu; politykę ustala administrator danego projektu, a dokumentacja podaje rekomendację.
7. **Jak obsługujemy domenę klienta?** Firebase Hosting jest domyślny; zewnętrzny CDN lub proxy wymaga osobnego zakresu.
