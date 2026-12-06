# Design

## Context

Główny workflow `.github/workflows/ci.yml` składa się z reusable jobs: OpenSpec, Elm, build, E2E, coverage oraz publikacji badge'a na `main`. Osobny `.github/3-firebase-deploy.yml` reaguje na push do `main`, uruchamia własne `npm test` i deployuje tylko Hosting przez `FIREBASE_TOKEN`. Konfiguracja `firebase.json` deklaruje również Firestore rules i indexes.

## Goals / Non-Goals

**Goals:** jedno wdrożenie produkcyjne po pełnym sukcesie CI; wdrożenie wszystkich zasobów z bieżącego `firebase.json`; jawne wymagania dotyczące sekretu.

**Non-Goals:** wdrożenia preview dla pull requestów, automatyczny rollback, provisioning Firebase, migracje danych ani zmiany w logice aplikacji.

## Decisions

- Dodać job `deploy` do `ci.yml` z zależnością od wszystkich jobów jakościowych oraz `publish-coverage-badge`. Ograniczyć go warunkiem do pushu na `refs/heads/main`.
- Job wdrożeniowy sam instaluje zależności, buduje aplikację i uruchamia `firebase deploy --non-interactive --project beelog-4ec14`; nie uruchamia ponownie testów, bo zależy od ich zakończonych sukcesem jobów CI.
- Użyć Firebase CLI z poświadczeniami konta serwisowego w GitHub Actions secret `FIREBASE_SERVICE_ACCOUNT`. Wdrożenie powinno korzystać z krótkotrwałego poświadczenia federacyjnego (Workload Identity Federation), jeśli repozytorium i Google Cloud są tak skonfigurowane; w przeciwnym razie sekret przechowuje JSON klucza konta serwisowego. Nie używać tokenu użytkownika Firebase CLI, ponieważ ta metoda jest oznaczona jako deprecated.
- Ograniczyć uprawnienia konta serwisowego do Firebase Hosting Admin (`roles/firebasehosting.admin`), Firebase Rules Admin (`roles/firebaserules.admin`) oraz Cloud Datastore Index Admin (`roles/datastore.indexAdmin`). Nie przyznawać roli Owner tylko dla wygody.
- Usunąć dotychczasowy workflow deployu albo sprowadzić go do wywołania tego samego procesu, tak aby tylko jedna ścieżka mogła wdrażać produkcję.
- Job deployu nie może wymagać `contents: write`; uprawnienie do aktualizacji badge'a pozostaje ograniczone do joba publikującego badge. Wymagane permissions GitHub dla auth należy deklarować na jobie deployu.

## Risks / Trade-offs

- Błąd reguł Firestore może zablokować dostęp użytkownikom → zmiany reguł i indeksów przechodzą przez ten sam pełny CI; tylko zielony pipeline dopuszcza wdrożenie.
- Błędne poświadczenia lub role zatrzymają job deployu → nazwa wymaganego sekretu i wymagane dostępy są opisane jawnie; logi nie mogą wypisywać zawartości sekretu.
- Klucz JSON jest długotrwałym sekretem → preferować Workload Identity Federation; przy kluczu przechowywać go wyłącznie jako sekret GitHub i rotować po ujawnieniu.
- Job publikujący badge może być pominięty w pull requestach lub na `master` → wdrożenie jest ograniczone do `main`, gdzie job badge'a jest uruchamiany; warunek deployu musi poprawnie obsługiwać warunki jobów zależnych.
