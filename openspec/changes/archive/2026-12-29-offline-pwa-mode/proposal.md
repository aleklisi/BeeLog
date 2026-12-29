# Proposal: Tryb offline i instalowalne PWA (`offline-pwa-mode`)

## Why

BeeLog jest używany w terenie — na pasieczyskach i trutowiskach, które często leżą w lasach lub na obrzeżach wsi ze słabym lub zerowym zasięgiem komórkowym. Obecnie:

- `public/` nie zawiera manifestu aplikacji webowej (`manifest.webmanifest`) ani Service Workera, więc BeeLog nie jest instalowalny jako PWA i nie otwiera się bez sieci.
- `src/firebaseFirestore.js` wywołuje `getFirestore(app)` bez trwałej pamięci podręcznej (`persistentLocalCache`), więc po odświeżeniu bez sieci dane pasiek i uli nie są dostępne, a zapisy w terenie nie są kolejkowane.

Dodanie trybu PWA i offline persistence Firestore sprawi, że pszczelarz będzie mógł otworzyć aplikację na pasiece bez internetu, przeglądać ostatnio wczytane pasieki/ule/notatki oraz dodawać notatki i przeglądy, które zsynchronizują się automatycznie po odzyskaniu połączenia.

## What Changes

- **Web App Manifest i ikony PWA:** dodanie `public/manifest.webmanifest` (nazwa, `short_name`, `start_url: "/"`, `display: "standalone"`, `theme_color`, `background_color`, ikony 192×192 i 512×512) oraz podlinkowanie w `frontend/index.html`.
- **Service Worker (app shell caching):** lekki Service Worker (np. generowany przy buildzie Vite lub `vite-plugin-pwa` / własny `sw.js`) cache'ujący statyczny app shell (`/assets/**`, `index.html`, manifest, ikony) ze strategią cache-first dla hashowanych assetów i network-first z fallbackiem do cache dla nawigacji SPA. Bez cache'owania żądań do API Firebase/Google/Trello/Nominatim.
- **Trwała pamięć podręczna Firestore:** przejście w `src/firebaseFirestore.js` z `getFirestore(app)` na `initializeFirestore(app, { localCache: persistentLocalCache({ tabManager: persistentMultipleTabManager() }) })` (z bezpiecznym fallbackiem do `memoryLocalCache()` w przeglądarkach/trybach prywatnych bez IndexedDB).
- **Wskaźnik stanu połączenia i synchronizacji w UI:** subtelny, dostępny banner/status offline w nagłówku (PL/EN, tryb jasny i ciemny) pokazujący stan „Tryb offline — zmiany zsynchronizują się po powrocie sieci” oraz informację o oczekujących zapisach (jeśli występują).
- **Odświeżanie wersji aplikacji:** komunikat o dostępnej nowej wersji (toast/banner „Dostępna nowa wersja — odśwież”) zamiast cichego używania przestarzałego bundle'a.
- **Czyszczenie przy wylogowaniu i usuwaniu konta:** po wylogowaniu/usunięciu konta upewnienie się, że nie wyświetlane są dane poprzedniego użytkownika (wyczyszczenie lub izolacja cache zgodnie z wymaganiami prywatności).

Poza zakresem:
- Ręczne rozwiązywanie konfliktów na poziomie pola (używamy domyślnej semantyki Firestore `last-write-wins` dla synchronizacji offline).
- Działanie funkcji wymagających zewnętrznego API w trybie offline (Trello, geokodowanie Nominatim, pogoda Open-Meteo, logowanie Google).
- Zmiany kolekcji, schematu dokumentów, `firestore.rules` ani indeksów.
- Migracja danych.

## Decisions

1. **Strategia PWA i Service Worker:** rekomendowany lekki, ręcznie kontrolowany SW (`sw.js` + krok generacji precache w buildzie) lub `vite-plugin-pwa` bez ciężkich runtime-owych zależności. *Status: potwierdzone (wdrożone i zweryfikowane przed archiwizacją).*
2. **Konfiguracja cache Firestore:** `persistentLocalCache` z `persistentMultipleTabManager()` oraz fallbackiem do `memoryLocalCache()` przy braku wsparcia IndexedDB (np. tryb prywatny Safari / błędy `failed-precondition`). *Status: potwierdzone (wdrożone i zweryfikowane przed archiwizacją).*
3. **Zachowanie danych przy wylogowaniu:** przy wylogowaniu na wspólnym urządzeniu czyścimy dane użytkownika w modelu i wywołujemy `clearIndexedDbPersistence` (lub reset cache po ponownym załadowaniu), aby kolejny użytkownik nie widział cudzych danych offline. *Status: potwierdzone (wdrożone i zweryfikowane przed archiwizacją).*
4. **Wskaźnik offline w UI:** nienachalny pasek statusu oparty na `navigator.onLine` i zdarzeniach `online`/`offline` oraz stanie `fromCache`/`hasPendingWrites` z snapshotów Firestore. *Status: potwierdzone (wdrożone i zweryfikowane przed archiwizacją).*
5. **Aktualizacja Service Workera:** tryb `prompt` (banner „Odśwież”), aby nie przerywać pszczelarzowi wpisywania notatki w trakcie przeglądu. *Status: potwierdzone (wdrożone i zweryfikowane przed archiwizacją).*
6. **Brak zmian modelu i reguł Firestore:** tryb offline działa na istniejących kolekcjach i `firestore.rules`. *Status: fakt (potwierdzone architekturą repo).*

## Capabilities

### New Capabilities

- `offline-pwa-mode`: instalowalny manifest PWA, Service Worker dla app shell, trwały cache Firestore z kolejkowaniem zapisów offline, wskaźnik stanu połączenia i bezpieczna aktualizacja wersji.

### Modified Capabilities

- Brak. Rozszerza zachowanie aplikacji bez modyfikacji istniejących specyfikacji (współgra z `cross-view-data-sync`, `lighthouse-v3-mobile-performance` i `privacy-and-consent`).

## Impact

- Pliki: `public/manifest.webmanifest`, ikony PWA, `frontend/index.html`, `vite.config.mjs` (lub skrypt w `scripts/`), `src/firebaseFirestore.js`, `frontend/src/js/subscriptions.mjs`, `frontend/src/Main.elm` / `Views/Header.elm`, `frontend/src/I18n/*`, `firebase.json` (nagłówek `Cache-Control: no-cache` dla `/sw.js` i manifestu).
- Ryzyka: nieświeży app shell w cache (mitygowane przez `no-cache` na `/sw.js` i banner aktualizacji), konflikty zapisów przy równoległej edycji z dwóch urządzeń (`last-write-wins`), wpływ `persistentLocalCache` na testy E2E z emulatorami (należy wyłączyć lub izolować między testami).
