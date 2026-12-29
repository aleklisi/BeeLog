# Tasks: Tryb offline i instalowalne PWA (`offline-pwa-mode`)

## 1. Manifest PWA i ikony

- [x] 1.1 Dodać `public/manifest.webmanifest` (nazwa, `short_name`, `start_url`, `display: standalone`, `theme_color`, `background_color`, ikony 192×192, 512×512 i maskable).
- [x] 1.2 Wygenerować/dodać ikony aplikacji w `public/icons/` i podlinkować manifest oraz `theme-color` w `frontend/index.html`.
- [x] 1.3 Dodać nagłówki `Cache-Control: no-cache` dla `/sw.js` i `/manifest.webmanifest` w `firebase.json`.

## 2. Service Worker i aktualizacja wersji

- [x] 2.1 Dodać mechanizm generowania `/sw.js` w buildzie (`scripts/` lub `vite.config.mjs`) z listą precache dla app shell i pominięciem zewnętrznych API.
- [x] 2.2 Zaimplementować rejestrację SW w `requestIdleCallback` (po pierwszym renderze) oraz wysyłanie zdarzenia o czekającej nowej wersji (`swUpdateAvailable`) i obsługę `SKIP_WAITING`.
- [x] 2.3 Dodać banner „Dostępna nowa wersja — Odśwież” w UI (PL/EN, `dark:`, `Ui.Components`).

## 3. Trwały cache Firestore

- [x] 3.1 Przełączyć `src/firebaseFirestore.js` na `initializeFirestore` z `persistentLocalCache({ tabManager: persistentMultipleTabManager() })` i fallbackiem do `memoryLocalCache()`.
- [x] 3.2 Upewnić się, że `subscribeChildList` (w tym `forceRefresh`) działa poprawnie w trybie offline (odczyt z cache zamiast blokującego błędu).
- [x] 3.3 Obsłużyć czyszczenie/izolację danych offline przy wylogowaniu i usuwaniu konta.

## 4. Wskaźnik offline i synchronizacji w Elm

- [x] 4.1 Dodać porty `jsOnlineStatus` / `jsPendingWrites` i obsługę `navigator.onLine` + zdarzeń `online`/`offline`.
- [x] 4.2 Dodać stan `isOffline`, `hasPendingWrites`, `swUpdateAvailable` do modelu i tłumaczenia PL/EN.
- [x] 4.3 Dodać dostępny banner/chip statusu offline i oczekujących zapisów w `Views/Header.elm`.
- [x] 4.4 Zaktualizować opis niezbędnej pamięci przeglądarki w `Views/PrivacyPolicy.elm`.

## 5. Testy i weryfikacja

- [x] 5.1 Dodać testy JS (`make test_js`) dla fallbacku `memoryLocalCache` i manifestu/SW.
- [x] 5.2 Dodać testy Elm (`make elm_test`) dla stanów offline i aktualizacji SW.
- [x] 5.3 Dodać testy E2E Playwright (`make e2e_test`) z `setOffline(true)` → odczyt cache, dodanie notatki, powrót online.
- [x] 5.4 Zweryfikować `make all_test` i `make build-dev` (brak regresji w ścieżce krytycznej Lighthouse).
