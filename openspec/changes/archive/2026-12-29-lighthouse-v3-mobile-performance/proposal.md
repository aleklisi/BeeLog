# Proposal: Lighthouse v3 Mobile Performance Fixes

## Why

Raport Lighthouse 13.5.0 dla mobile (`lighthouse performence mobiel v3.pdf`) dla `https://beelog-4ec14.web.app/panel/ustawienia` nadal pokazuje poważne problemy wydajnościowe mimo wdrożenia `lighthouse-audit-fixes` i `lighthouse-v2-audit-fixes`:

- **Performance 66** — FCP 2,4 s, LCP 9,0 s, TBT 290 ms, CLS 0,032, Speed Index 2,4 s.
- **Krytyczny łańcuch żądań**: `/panel/ustawienia` (104 ms) → `auth/iframe.js` (1 345 ms, 93,8 KiB) → `relyingparty/getProjectConfig` (1 734 ms); render-blocking CSS 142 ms i JS wejściowy 156 ms. LCP breakdown: TTFB 90 ms + element render delay 2 650 ms.
- **Best Practices 77** — 18 ciasteczek third-party i problemy DevTools od `apis.google.com/js/api.js`, `accounts.google.com/gsi/client` (104,9 KiB, 57 ms CPU) mimo wcześniejszej warunkowej inicjalizacji; `auth/iframe.js` ma też krótki cache TTL (30 min, 81–94 KiB).
- **Agentic Browsing 3/4** — `/.well-known/ai-catalog.json` ma niepoprawny schemat (`entries.0.url` nie jest absolutnym URI oraz typ `text/html` spoza standardowych typów ARD) i jest przestarzałą ścieżką ARD.
- **Praca głównego wątku 3,0 s** (9 długich zadań), 331 KiB nieużywanego JS (`firebase-*.js` 126 KiB, `@firebase/firestore` 66 KiB, `re2js` 37 KiB, `Main.elm` 131 KiB), a GTM `/gtag/js` (163,6 KiB, 144 ms) startuje od razu przy zapisanej zgodzie analitycznej.
- **Niepotrzebne zapytania Firestore na `/panel/ustawienia`** — 434 KiB ruchu `Listen/channel`: `AuthStateUpdated` zawsze resetuje widok do `TodoView` i uruchamia jednocześnie `jsLoadApiaries`, `jsLoadApiariesDetails`, `jsLoadUserSettings`, `jsLoadQueenRearing` i `jsLoadOwnerPublicProfile`, mimo że użytkownik jest w Ustawieniach.

Cel zmiany: doprowadzić `/panel/ustawienia` dla zalogowanego użytkownika do progów Lighthouse mobile **Performance ≥ 90, LCP ≤ 2,5 s, TBT ≤ 200 ms, Best Practices = 100, Agentic Browsing = 4/4**, usuwając z krytycznej ścieżki GSI, auth iframe, GTM, zbędne listenery Firestore i nieużywane moduły Firebase.

## What Changes

- **Bramka rozstrzygnięcia uwierzytelnienia (auth gate)**: do czasu poznania stanu Firebase Auth (`authStateReady` / pierwszy `onAuthStateChanged`) prywatne trasy renderują lekki placeholder bez `#google-signin-button`; `gsi/client` ładuje się dopiero po potwierdzeniu wylogowania i wyrenderowaniu ekranu logowania. Publiczne trasy działają bez oczekiwania na auth.
- **Firebase Auth bez resolvera popup/redirect**: inicjalizacja `initializeAuth` z używaną persistence, bez `browserPopupRedirectResolver`, eliminuje `auth/iframe.js`, `apis.google.com/js/api.js` i `relyingparty/getProjectConfig`. Logowanie Google przez `signInWithCredential` i emulatorowe `signInWithEmailAndPassword` pozostają sprawne.
- **Ładowanie danych zależne od trasy**: po zalogowaniu zachowujemy prywatną trasę z URL (np. `/panel/ustawienia` pozostaje `SettingsView`, zamiast być nadpisywane na `TodoView`); ładujemy tylko dane wymagane przez bieżący widok i aktywną zakładkę. Na `/panel/ustawienia` to ustawienia użytkownika i profil publiczny właściciela (poza istniejącym sprawdzeniem dostępu); apiaries/queen rearing dopiero przy wejściu na widoki, które ich potrzebują. Wejście z `/` lub `/login` zachowuje dotychczasowy domyślny widok To-Do.
- **Analytics odroczone do idle**: przy zgodzie analitycznej `syncAnalyticsConsent` inicjalizuje Firebase Analytics/GTM dopiero po pierwszym renderze w `requestIdleCallback` (z fallbackiem `setTimeout`), buforując wcześniejsze zdarzenia i właściwości użytkownika oraz respektując zmianę zgody przed inicjalizacją.
- **Modularyzacja i lazy-loading Firebase**: osobne chunki dla Firebase core/auth/firestore/analytics; wejściowy chunk nie zawiera Firestore ani Analytics; Firestore ładuje się dopiero przy pierwszym zapytaniu wymaganym przez trasę, Analytics dopiero przy odroczonej inicjalizacji; usunięcie nieużywanych eksportów (np. `signInWithPopup`) z grafu startowego.
- **Kolejne manifesty ARD**: generowanie `/.well-known/ard.json` z absolutnym URL zależnym od środowiska (`beelog-4ec14.web.app` dla dev, `bee-log-prod.web.app` dla prod), poprawnym identyfikatorem `urn:air:...`, 2–5 `representativeQueries` i poprawnym typem `application/*`; `/.well-known/ai-catalog.json` i `/ai-catalog.json` pozostają jako zgodne aliasy.
- **Preconnecty**: usunięcie z `<head>` podpowiedzi oznaczonych w raporcie v3 jako nieużywane (`firestore.googleapis.com`) i pozostawienie wyłącznie originów faktycznie używanych na krytycznej ścieżce startu.

Poza zakresem:
- `robots.txt` i SEO 63 na `/panel/ustawienia` (zamierzone `Disallow: /panel/`).
- bfcache (świadomie pominięte — decyzja 7).
- Zmiany modelu danych, `firestore.rules`, CSP/Trusted Types, logika biznesowa widoków.
- Ograniczenia zewnętrzne (cache TTL usług Google, ciasteczka GSI) — eliminowane pośrednio przez nieładowanie tych skryptów na `/panel/ustawienia`; GTM po zgodzie może ładować się po idle, ale nie na ścieżce krytycznej.

## Capabilities

### New Capabilities

- `lighthouse-v3-mobile-performance`: bramka auth i warunkowe GSI, inicjalizacja Firebase Auth bez auth iframe, ładowanie danych i zachowanie trasy zależne od URL, odroczona analityka z kolejką zdarzeń, modułowe lazy-loading Firebase, poprawny standardowy manifest ARD oraz progi akceptacji Lighthouse mobile.

### Modified Capabilities

- Brak. Nowa specyfikacja zaostrza i uzupełnia wymagania `lighthouse-audit-fixes` oraz `lighthouse-v2-audit-fixes` bez ich sprzecznego modyfikowania (m.in. nadal obowiązuje warunkowe GSI, brak nieużywanych preconnectów, code-splitting modułów portów i walidacja `ai-catalog.json`).

## Impact

- **Wejście i bundling**: `frontend/index.html`, `frontend/src/index.js`, `vite.config.mjs`, `src/firebase.js` (rozdzielenie na moduły Firebase), `package.json` (jeśli potrzebny skrypt generujący manifest).
- **Auth i analityka**: `frontend/src/js/auth.mjs`, `frontend/src/js/subscriptions.mjs` (jeśli wymaga dostosowania cyklu życia), `frontend/src/Ports.elm`.
- **Elm — auth gate, routing i dane**: `frontend/src/Main.elm`, `frontend/src/Views/Login.elm` (placeholder), `frontend/src/Update/Data.elm`, `frontend/src/Update/Auth.elm`, `frontend/src/Update/Public.elm`, `frontend/src/Navigation.elm`, `frontend/src/Types/Core.elm` (flaga `authResolved`).
- **Manifesty i preconnect**: `public/` / generowanie dystrybucyjne `ard.json` i aliasów, `frontend/index.html`.
- **Testy**: testy Elm (`Auth`/routing/dane), testy JS (kolejka analityki, generowanie ARD, bramka auth), E2E (brak GSI/auth iframe/GTM na ścieżce krytycznej, zachowanie `/panel/ustawienia`, ładowanie danych per trasa, aliasy ARD).
- **Bez zmian**: `firestore.rules`, schemat Firestore, logika biznesowa modułów, `robots.txt`.

## Decisions

1. **Bramka rozstrzygnięcia auth (Q1 — opcja A, potwierdzone przez użytkownika)**: Do czasu poznania stanu Firebase Auth renderujemy wyłącznie lekki placeholder bez `#google-signin-button`; czekamy na `authStateReady` / pierwszy `onAuthStateChanged`. GSI ładujemy dopiero po potwierdzeniu wylogowania i pojawieniu się UI logowania. To eliminuje GSI i auth iframe z zalogowanego startu `/panel/ustawienia` oraz naprawia ciasteczka Best Practices i race warunkowego GSI z v2.
2. **Ładowanie danych zależne od trasy (Q2 — opcja A, potwierdzone przez użytkownika)**: Ładujemy tylko dane wymagane przez bieżącą trasę i jej aktywną zakładkę; po zalogowaniu zachowujemy docelową prywatną trasę z URL. Dla `/panel/ustawienia`: ustawienia użytkownika + profil publiczny właściciela; apiaries, szczegóły pasieczysk i queen rearing dopiero przy wejściu na widoki, które ich potrzebują. Wejście z `/` lub `/login` zachowuje dotychczasowy domyślny widok To-Do.
3. **Odroczenie analityki do idle (Q3 — opcja A, potwierdzone przez użytkownika)**: Gdy zgoda analityczna jest zapisana jako `true`, Firebase Analytics/GTM inicjalizujemy dopiero po pierwszym renderze w `requestIdleCallback` (fallback `setTimeout`), z kolejką wcześniejszych zdarzeń i właściwości użytkownika flushing po inicjalizacji; zgoda i prywatność bez zmian. Przed pierwszym renderem/idle nie ma żądań `gtag/js`; po idle analityka może się załadować.
4. **Kryteria akceptacji mobile (Q4 — opcja A, potwierdzone przez użytkownika)**: Po wdrożeniu, dla zalogowanego `/panel/ustawienia` w Lighthouse mobile 13.5.0 wymagamy: Performance ≥ 90, LCP ≤ 2,5 s, TBT ≤ 200 ms, Best Practices = 100, Agentic Browsing = 4/4 oraz braku `gsi/client`, `auth/iframe.js` i `gtag/js` na ścieżce krytycznej przed pierwszym renderem/idle (zgodnie z decyzją 3 `gtag/js` może zostać załadowany dopiero po odroczonej inicjalizacji w idle). Weryfikacja przez powtórzony audyt Lighthouse na dev po wdrożeniu; SEO pozostaje poza progiem (zamierzony `Disallow: /panel/`).
5. **Pełna migracja manifestu do standardu ARD (Q5 — opcja A, potwierdzone przez użytkownika)**: Serwujemy `/.well-known/ard.json` z absolutnym URL per środowisko, poprawnym typem media i standardowym odkrywaniem; `/.well-known/ai-catalog.json` i `/ai-catalog.json` zostają jako zgodne aliasy dla kompatybilności. Pozwala to osiągnąć Agentic 4/4 bez ostrzeżeń o legacy.
6. **Pełna optymalizacja bundla Firebase (Q6 — opcja A, potwierdzone przez użytkownika)**: Rozdzielamy moduły Firebase (core/auth/firestore/analytics), używamy `initializeAuth` bez nieużywanego resolvera popup/redirect (eliminacja `auth/iframe.js`), dynamicznie ładujemy Firestore i Analytics po rozstrzygnięciu auth / pierwszym renderze i usuwamy zbędny kod z chunków startowych. Większy refaktor z testami regresji logowania i E2E, wymagany do osiągnięcia progów z decyzji 4.
7. **bfcache i ograniczenia zewnętrzne (Q7 — opcja C, potwierdzone przez użytkownika)**: Świadomie pomijamy audyt „Page didn't prevent back/forward cache restoration” w tej zmianie. Ograniczenia zależne od Google (cache TTL, ciasteczka GSI) znika z krytycznej ścieżki przez wyeliminowanie tych żądań; GTM po zgodzie ładuje się dopiero po idle. Nie blokują one wdrożenia, o ile spełnione są progi z decyzji 4.
