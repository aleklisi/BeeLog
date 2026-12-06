# Proposal: Automatyczne wdrożenie Firebase po zielonym CI

## Why
Po zmianie na `main` aplikacja powinna trafić do Firebase dopiero wtedy, gdy wszystkie wymagane kontrole CI zakończą się powodzeniem. Obecny workflow deployujący działa osobno, uruchamia własny zestaw testów i publikuje wyłącznie Hosting, więc nie gwarantuje zależności od całego pipeline'u.

## What Changes
- Dodać końcowy job wdrożeniowy do głównego workflow CI, uruchamiany wyłącznie dla pushy do `main`.
- Uzależnić wdrożenie od pomyślnego zakończenia OpenSpec, testów Elm, builda, E2E, coverage i publikacji badge'a coverage.
- Wykonać pełne `firebase deploy`, obejmujące Hosting, reguły Firestore i indeksy z `firebase.json`.
- Uwierzytelniać wdrożenie przez GitHub Actions secret zawierający konto serwisowe Firebase; nie używać przestarzałego `FIREBASE_TOKEN`.
- Usunąć lub zastąpić osierocony workflow `.github/3-firebase-deploy.yml`, aby nie powstała druga, niezależna ścieżka deployu.

## Decisions

1. **Zakres wdrożenia:** wdrażane są wszystkie zasoby Firebase skonfigurowane w `firebase.json` — Hosting, reguły i indeksy Firestore. Potwierdzone przez użytkownika podczas Grill me.
2. **Warunek uruchomienia:** wdrożenie wykonuje się wyłącznie po pushu do `main`, po sukcesie wszystkich kontroli CI oraz publikacji badge'a coverage. Pull requesty i `master` nie wdrażają.
3. **Uwierzytelnianie:** użyć poświadczeń konta serwisowego jako sekretu repozytorium GitHub `FIREBASE_SERVICE_ACCOUNT` albo skonfigurować Workload Identity Federation. Przy kluczu JSON przypisać konto do projektu `beelog-4ec14` i nadać mu role Firebase Hosting Admin, Firebase Rules Admin oraz Cloud Datastore Index Admin. Sekret jest JSON-em klucza konta serwisowego; nie umieszczać go w repozytorium ani w konfiguracji Vite.
4. **Build:** job wdrożeniowy buduje aplikację w swoim środowisku po sukcesie CI, używając tej samej wersji Node i komend builda co job CI. Zmiany w `firebase.json`, `firestore.rules` i `firestore.indexes.json` należą do tego samego commita i trafiają razem z aplikacją.

## Capabilities

### Modified Capabilities
- `testing-and-ci`: CI wdraża wszystkie skonfigurowane zasoby Firebase po zielonym pipeline na `main`.

## Impact
- GitHub Actions: `.github/workflows/ci.yml` oraz usunięcie/zastąpienie `.github/3-firebase-deploy.yml`.
- GitHub repository settings: wymagany sekret `FIREBASE_SERVICE_ACCOUNT` z kluczem konta serwisowego projektu `beelog-4ec14`.
- Firebase: wymagane uprawnienia konta serwisowego do deployu Hosting i publikacji reguł/indeksów Firestore.
