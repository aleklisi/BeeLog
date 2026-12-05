# Grill me — notatki i pytania

## Fakty sprawdzone w repozytorium

- Główny CI (`.github/workflows/ci.yml`) uruchamia OpenSpec, testy Elm, build, E2E i coverage; na `main` publikuje też badge coverage.
- Istniejący `.github/3-firebase-deploy.yml` reaguje na push do `main`, uruchamia `npm test`, buduje aplikację i deployuje tylko Hosting z `FIREBASE_TOKEN`.
- `firebase.json` konfiguruje Hosting oraz `firestore.rules` i `firestore.indexes.json`; pełne `firebase deploy` publikuje wszystkie te zasoby.
- Repozytorium przypina w głównym CI Node.js 24. README opisuje aktualny `make deploy` jako ręczne wdrożenie po testach i buildzie.
- Źródła: `.github/workflows/ci.yml`, `.github/3-firebase-deploy.yml`, `firebase.json`, `Makefile`, `README.md`.

## Decyzje (potwierdzone)

1. **Zakres Firebase:** wdrażać wszystkie zasoby zadeklarowane w `firebase.json`, w tym Hosting, reguły i indeksy Firestore. Użytkownik potwierdził „wszystkie zasoby”. Wpływ: workflow wymaga uprawnień Firebase do wszystkich tych zasobów.
2. **Moment deployu:** po zielonym całym CI na `main`; PR i `master` nie deployują. Zgodne z prośbą użytkownika o commit na `main` i zielony pipeline.
3. **Sekret:** użyć `FIREBASE_SERVICE_ACCOUNT` zamiast istniejącego `FIREBASE_TOKEN`. Administrator projektu Firebase/Google Cloud tworzy konto serwisowe w IAM projektu `beelog-4ec14`, nadaje mu role Firebase Hosting Admin, Firebase Rules Admin i Cloud Datastore Index Admin, a następnie generuje klucz JSON (lub konfiguruje Workload Identity Federation bez klucza). Wartość klucza dodaje się w GitHub: repozytorium → **Settings → Secrets and variables → Actions → New repository secret**, nazwa `FIREBASE_SERVICE_ACCOUNT`, wartość pełnego JSON-u. JSON nie trafia do repo ani do `VITE_*`.

## Grill me — ocena obszarów

- Zachowanie i przepływ: dotyczy procesu CI/CD, nie zachowania użytkownika aplikacji; zakres jasno ograniczony do produkcyjnego `main`.
- Model danych i Firestore: wdrażane są tylko deklaracje rules/indexes z repozytorium; wdrożenie nie migruje danych.
- Uprawnienia i bezpieczeństwo: użyć osobnego konta serwisowego i minimalnych ról, preferować Workload Identity Federation; klucz JSON wyłącznie jako sekret, jeśli federacja nie jest dostępna.
- Błędy i przypadki brzegowe: niepowodzenie dowolnej kontroli blokuje deploy; błędna konfiguracja sekretu lub ról kończy job błędem bez ujawniania poświadczeń.
- Offline, PWA, mobile i dark mode: poza zakresem — zmiana nie modyfikuje klienta aplikacji.
- Wydajność i koszt: brak wpływu na odczyty/zapisy Firestore; deployment reguł/indexów nie jest migracją danych.
- Testy i akceptacja: zaakceptować wyłącznie, gdy deploy ma zależności od każdego joba CI, jest ograniczony do pushu na `main`, deployuje wszystkie zasoby, a `make test_openspec` przechodzi.

## Pytania otwarte

Brak. Sekret `FIREBASE_SERVICE_ACCOUNT` i role wymagane dla konta są wymaganiami wdrożeniowymi do skonfigurowania w ustawieniach GitHub/Google Cloud podczas implementacji.
