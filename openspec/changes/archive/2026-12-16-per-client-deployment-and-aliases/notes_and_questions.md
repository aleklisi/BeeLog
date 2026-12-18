# Notatki i pytania — wdrożenie per klient i aliasy środowisk

## Decyzje (potwierdzone)

- **Domyślnie multi-tenant:** jedno wspólne wdrożenie (`beelog-4ec14`); single-tenant tylko jako opcja z uzasadnieniem.
- **Konfiguracja:** `VITE_FIREBASE_*` w `src/firebase.js`; fallbacki dla `beelog-4ec14` zostają dla wdrożenia domyślnego; build klienta wymaga jawnych wartości i fail-fast przy brakach.
- **Sekrety:** `.env`, `.env.*` w `.gitignore`; commitowany tylko `.env.example` z placeholderami. Konfiguracja web Firebase jest publiczna, ale nie commitujemy danych klientów.
- **Aliasy:** `.firebaserc` wymaga `default`; `dev`, `prod` i `client-<name>` są dodawane dopiero po utworzeniu odpowiednich projektów. Wdrożenie wskazuje istniejący alias przez `firebase use <alias>` / `TARGET=...`. `client-example` jest fikcyjnym przykładem w dokumentacji i nie musi istnieć w `.firebaserc`; do testów builda wystarczy tryb `client-example` z przykładowym env.
- **Env files:** `.env.development`, `.env.production`, `.env.client-<name>`; branding przez `VITE_DEPLOYMENT_NAME` i `VITE_APP_NAME`; bez forków kodu. Dla testów `client-example` użyć commitowanego `.env.client-example.example` (placeholdery) kopiowanego do `.env.client-example`; rzeczywiste pliki klienckie pozostają lokalne.
- **Make:** `make build MODE=...`, `make deploy TARGET=...`; bez parametrów działa jak dotychczas.
- **Hosting:** domena per klient, rewrite `** -> /index.html`, opcjonalne kanały preview.
- **Izolacja:** osobny projekt = osobne Firestore, Auth, allowlista, reguły, indeksy; brak współdzielenia danych.
- **Utrzymanie:** checklist pull/test/build/deploy/smoke; monitoring limitów i kosztów; backup/eksport Firestore.
- **Dokumentacja:** przykład `client-example` tylko fikcyjny; brak realnych identyfikatorów i danych.
- **Poza zakresem:** automatyczne provisionowanie, rozliczanie, panel admina, migracja danych między projektami.

## Pytania rozstrzygnięte

## Przyjęte rozstrzygnięcia

- Aliasów `dev`/`prod` nie dodajemy przed utworzeniem projektów; dokumentacja wskazuje przyszłe miejsce mapowania.
- `make deploy` zachowuje dotychczasowe testy jako domyślne; `SKIP_TESTS=1` jest jawnym awaryjnym obejściem.
- `VITE_APP_NAME` zmienia nagłówek, tytuł strony i PWA; etykiety funkcji i wspólna dokumentacja zachowują nazwy BeeLog.
- Dokumentacja jest wspólna dla klientów. Preview channel jest domyślną ścieżką weryfikacji; stały staging jest wymaganiem konkretnego klienta.
- Nie narzucamy globalnej retencji backupów; klient/administrator określa bucket i okres przechowywania.
- Domyślnym hostingiem pozostaje Firebase Hosting; zewnętrzny CDN/proxy wymaga osobnego zakresu.

1. **Czy aliasy `dev` i `prod` mają wskazywać na istniejące projekty, czy pozostają placeholderami do czasu utworzenia?** Obecnie `.firebaserc` ma tylko `default`. Rekomendacja: dodać `dev`/`prod` dopiero po utworzeniu projektów; w dokumentacji opisać placeholder.
2. **Czy `make deploy` ma zawsze uruchamiać pełne `all_test`, czy tylko szybki zestaw?** Obecny `deploy` zależy od `all_test build`. Decyzja: zachować testy, ale umożliwić `SKIP_TESTS=1` dla awaryjnego wdrożenia — do potwierdzenia.
3. **Czy `VITE_APP_NAME` ma zastąpić wszystkie hardkodowane „BeeLog” w UI, czy tylko nagłówek/tytuł?** Pełne zastąpienie wymaga przeglądu i18n; rekomendacja: nazwa aplikacji w nagłówku, tytule strony i PWA, bez zmiany nazw funkcji/dokumentacji.
4. **Czy klienci single-tenant mają wspólną czy osobną bazę wiedzy/dokumentację?** Poza zakresem; dokumentacja jest wspólna w repozytorium.
5. **Czy potrzebny jest staging dla każdego klienta?** Opcjonalnie; decyzja kosztowa. Rekomendacja: kanał preview zamiast pełnego stagingu, chyba że klient wymaga.
6. **Jak długo przechowywać backupy i gdzie?** Wymaga decyzji organizacyjnej (GCS bucket, retencja). Dokumentacja powinna podać domyślną rekomendację, ale nie narzucać polityki klienta.
7. **Czy domena klienta ma być obsługiwana przez Firebase Hosting, czy przez zewnętrzny CDN/proxy?** Domyślnie Firebase Hosting; inne warianty poza zakresem.

## Uwagi implementacyjne

- **`src/firebase.js`:** pozostawić obecne fallbacki, ale dodać walidację: jeśli `import.meta.env.MODE` zaczyna się od `client-` (lub ustawiono `VITE_DEPLOYMENT_NAME` różne od `beelog`), wymagane pola muszą być niepuste; w przeciwnym razie rzucić czytelny błąd na starcie/buildzie. Uwaga: Vite podstawia zmienne w czasie builda, więc walidacja może być w kodzie lub w skrypcie buildowym.
- **`.env.example`:** wypisać wszystkie `VITE_FIREBASE_*`, `VITE_DEPLOYMENT_NAME`, `VITE_APP_NAME` z komentarzami; bez prawdziwych wartości. Obecny `.gitignore` zawiera `.env.*`, więc dodać `!.env.example`, aby przykład był commitowany.
- **`.firebaserc`:** struktura `projects` z aliasami; `firebase use <alias>` zapisuje wybór w `.firebaserc` (uwaga: może modyfikować plik) — lepiej używać `firebase deploy --project <alias>` lub `firebase use` w CI z jawnym aliasem. Udokumentować, że `firebase use` zmienia lokalny stan.
- **Make:** `MODE ?= production`, `TARGET ?= default`; `build` ustawia `--mode $(MODE)` dla Vite; `deploy` wykonuje `firebase use $(TARGET)` lub `firebase deploy --project $(TARGET)`. Zachować istniejące `all_test` i `build`. Uważać na `cp -r dist/frontend/* dist/` w obecnym skrypcie build.
- **Vite:** pliki `.env.client-<name>` są wczytywane przez `--mode client-<name>`; upewnić się, że nazwa trybu jest zgodna z nazwą pliku. `VITE_*` są publiczne — nie umieszczać w nich sekretów (np. kluczy admina).
- **Hosting:** `firebase.json` ma rewrite `** -> /index.html`; nie zmieniać bez potrzeby. Dla domeny klienta dodać wpis w konsoli Firebase Hosting; ewentualne nagłówki cache dla `index.html` ustawić ostrożnie.
- **Preview:** `firebase hosting:channel:deploy <channel>`; kanały wygasają, więc nie używać ich jako stałego środowiska.
- **Izolacja:** każdy projekt ma własne `firestore.rules` i `firestore.indexes.json` wdrażane tym samym pipeline’em; allowlista (`allowedEmails`, `config/accessControl`) jest per projekt.
- **Backup:** `gcloud firestore export gs://<bucket>/<date>` (wymaga uprawnień i bucketu); udokumentować przywracanie i retencję. Nie commituj eksportów.
- **Dokumentacja:** umieścić w `docs/deployment.md` lub równoważnym; sekcje: model wdrożeń, wymagania, konfiguracja, aliasy, build/deploy, domena, checklist, limity/koszty, backup, troubleshooting. Przykład `client-example` musi być wyraźnie fikcyjny.
- **Testy:** `make test_openspec`; build `MODE=development`, `MODE=production`, `MODE=client-example` (z testowym env); przegląd dokumentacji. Nie uruchamiać runnerów bezpośrednio.
