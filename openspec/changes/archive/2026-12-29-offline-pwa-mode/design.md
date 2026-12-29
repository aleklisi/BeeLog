# Design: Tryb offline i instalowalne PWA (`offline-pwa-mode`)

## Architectural Overview

Zmiana składa się z czterech niezależnych warstw:

1. **Web App Manifest + ikony** w `public/` (`manifest.webmanifest`, ikony 192×192 i 512×512 + `maskable`), podlinkowane z `frontend/index.html`.
2. **Service Worker (app shell)** serwowany jako `/sw.js` z nagłówkiem `Cache-Control: no-cache` w `firebase.json`.
   - Precache'uje wyłącznie `index.html`, manifest, ikony oraz hashowane pliki `/assets/*.{js,css}` wygenerowane przez `vite build`.
   - Strategia:
     - Nawigacje SPA (`request.mode === 'navigate'`): network-first, fallback do zcache'owanego `index.html`.
     - `/assets/**` (immutable): cache-first.
     - Zewnętrzne originy (`googleapis.com`, `firebaseio.com`, `accounts.google.com`, `nominatim.openstreetmap.org`, `tile.openstreetmap.org`, `api.trello.com`, `googletagmanager.com`): brak przechwytywania (pass-through).
   - Nowa wersja SW czeka w stanie `waiting`; aplikacja wysyła `SKIP_WAITING` dopiero po kliknięciu „Odśwież” w bannerze.
3. **Trwały cache Firestore** w `src/firebaseFirestore.js`:
   ```js
   import {
     initializeFirestore,
     persistentLocalCache,
     persistentMultipleTabManager,
     memoryLocalCache
   } from "firebase/firestore";
   ```
   - W trybie E2E/emulatora zachowujemy bezpieczną konfigurację bez współdzielenia IndexedDB między kontekstami testowymi.
   - Przy błędzie inicjalizacji IndexedDB (np. brak miejsca, tryb prywatny) następuje fallback do `memoryLocalCache()` i zapisanie komunikatu ostrzegawczego w konsoli (nie blokuje startu aplikacji).
   - Zapisy w terenie (`addDoc`, `setDoc`, `updateDoc`) trafiają do kolejki Firestore i automatycznie synchronizują się po powrocie sieci.
4. **Stan połączenia i synchronizacji w Elm**:
   - Port JS wysyła zdarzenia `online` / `offline` (`navigator.onLine`) oraz status pending writes z listenerów (`hasPendingWrites`).
   - Elm przechowuje w `shell` (lub dedykowanym stanie globalnym) pola `isOffline : Bool`, `hasPendingWrites : Bool`, `swUpdateAvailable : Bool`.
   - `Views/Header.elm` wyświetla kompaktowy, dostępny banner/chip statusu (zgodny z `Ui.Components` i `dark:`).

## Interaction with Existing Code

- **Brak zmian w `firestore.rules` i `firestore.indexes.json`.**
- **Brak kolizji z `lighthouse-v3-mobile-performance`:** SW rejestruje się po pierwszym renderze w `requestIdleCallback` (z fallbackiem `setTimeout`), więc nie opóźnia FCP/LCP.
- **Wylogowanie / usuwanie konta:** przed końcowym przejściem do ekranu logowania czyścimy stan modelu i opcjonalnie `clearIndexedDbPersistence` (z obsługą błędu, gdy aktywne są inne karty).
- **Współpraca z `cross-view-data-sync`:** przy `forceRefresh = true` w `subscribeChildList` w trybie offline należy pozwolić na odczyt z cache zamiast rzucać twardy błąd sieciowy.

## Security & Privacy

- Service Worker **nie** cache'uje odpowiedzi HTTP z danymi użytkownika z Firestore ani tokenów Firebase Auth.
- `firebase.json`: dodać regułę `Cache-Control: no-cache` dla `/sw.js` i `/manifest.webmanifest`.
- Zgodnie z `privacy-and-consent`, niezbędna pamięć przeglądarki (IndexedDB/SW do działania offline) mieści się w kategorii „niezbędne do działania aplikacji”, ale warto doprecyzować opis w `Views/PrivacyPolicy.elm`.
- CSP w `firebase.json`: nie wymaga rozszerzania dla samego SW (`default-src 'self'`).

## Testing Strategy

- **Testy jednostkowe JS (`make test_js`):** weryfikacja generowania manifestu/listy precache oraz fallbacku `memoryLocalCache` przy błędzie IndexedDB.
- **Testy jednostkowe Elm (`make elm_test`):** przejścia stanu `isOffline`, `hasPendingWrites`, `swUpdateAvailable` oraz renderowanie banera PL/EN.
- **Testy E2E Playwright (`make e2e_test`):** symulacja `context.setOffline(true)`: widoczny banner offline, możliwość nawigacji po wcześniej załadowanych widokach, dodanie notatki w offline i synchronizacja po `setOffline(false)`.
- **Walidacja ręczna / Lighthouse:** instalowalność PWA, brak nieświeżego cache po deployu.
